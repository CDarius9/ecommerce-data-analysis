"""
load_to_sqlite.py — Load cleaned CSV data into a SQLite database
=================================================================
This script reads the raw Olist CSV files, performs essential cleaning,
and loads them into a normalized SQLite database following a star schema.

Usage:
    python scripts/load_to_sqlite.py

Prerequisites:
    - Place the Kaggle CSV files in data/raw/
    - pip install -r requirements.txt
"""

import os
import sys
import sqlite3
import pandas as pd
from pathlib import Path

# ─── Configuration ───────────────────────────────────────────────
PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"
DB_PATH = PROJECT_ROOT / "ecommerce.db"
SQL_DIR = PROJECT_ROOT / "sql"

# Expected CSV files from Kaggle download
EXPECTED_FILES = [
    "olist_customers_dataset.csv",
    "olist_orders_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "product_category_name_translation.csv",
]


def verify_raw_files():
    """Check that all expected CSV files exist in data/raw/."""
    missing = [f for f in EXPECTED_FILES if not (RAW_DATA_DIR / f).exists()]
    if missing:
        print("ERROR: Missing CSV files in data/raw/:")
        for f in missing:
            print(f"  - {f}")
        print("\nDownload the dataset from:")
        print("  https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce")
        print(f"\nPlace all CSV files in: {RAW_DATA_DIR}")
        sys.exit(1)
    print(f"✓ All {len(EXPECTED_FILES)} CSV files found in data/raw/")


def load_and_clean_data():
    """Load raw CSVs and perform cleaning transformations."""
    print("\n── Loading raw CSV files ──")

    # Load all datasets
    customers = pd.read_csv(RAW_DATA_DIR / "olist_customers_dataset.csv")
    orders = pd.read_csv(RAW_DATA_DIR / "olist_orders_dataset.csv")
    items = pd.read_csv(RAW_DATA_DIR / "olist_order_items_dataset.csv")
    payments = pd.read_csv(RAW_DATA_DIR / "olist_order_payments_dataset.csv")
    reviews = pd.read_csv(RAW_DATA_DIR / "olist_order_reviews_dataset.csv")
    products = pd.read_csv(RAW_DATA_DIR / "olist_products_dataset.csv")
    sellers = pd.read_csv(RAW_DATA_DIR / "olist_sellers_dataset.csv")
    geolocation = pd.read_csv(RAW_DATA_DIR / "olist_geolocation_dataset.csv")
    translations = pd.read_csv(RAW_DATA_DIR / "product_category_name_translation.csv")

    print(f"  Customers:    {customers.shape[0]:>7,} rows")
    print(f"  Orders:       {orders.shape[0]:>7,} rows")
    print(f"  Order Items:  {items.shape[0]:>7,} rows")
    print(f"  Payments:     {payments.shape[0]:>7,} rows")
    print(f"  Reviews:      {reviews.shape[0]:>7,} rows")
    print(f"  Products:     {products.shape[0]:>7,} rows")
    print(f"  Sellers:      {sellers.shape[0]:>7,} rows")
    print(f"  Geolocation:  {geolocation.shape[0]:>7,} rows")
    print(f"  Translations: {translations.shape[0]:>7,} rows")

    # ── Cleaning ────────────────────────────────────────────────
    print("\n── Cleaning data ──")

    # 1. Merge product category translations (Portuguese → English)
    products = products.merge(translations, on="product_category_name", how="left")
    print("  ✓ Merged product category translations")

    # 2. Parse datetime columns in orders
    datetime_cols = [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ]
    for col in datetime_cols:
        orders[col] = pd.to_datetime(orders[col], errors="coerce")
    print("  ✓ Parsed datetime columns in orders")

    # 3. Parse datetime in reviews
    reviews["review_creation_date"] = pd.to_datetime(reviews["review_creation_date"], errors="coerce")
    reviews["review_answer_timestamp"] = pd.to_datetime(reviews["review_answer_timestamp"], errors="coerce")
    print("  ✓ Parsed datetime columns in reviews")

    # 4. Parse datetime in order items
    items["shipping_limit_date"] = pd.to_datetime(items["shipping_limit_date"], errors="coerce")
    print("  ✓ Parsed datetime columns in order items")

    # 5. Handle missing review text
    reviews["review_comment_title"] = reviews["review_comment_title"].fillna("")
    reviews["review_comment_message"] = reviews["review_comment_message"].fillna("")
    print("  ✓ Filled missing review text with empty strings")

    # 6. Remove duplicate geolocation entries (keep first per zip code)
    geo_before = geolocation.shape[0]
    geolocation = geolocation.drop_duplicates(subset=["geolocation_zip_code_prefix"], keep="first")
    print(f"  ✓ Deduplicated geolocation: {geo_before:,} → {geolocation.shape[0]:,} rows")

    # 7. Standardize city names (lowercase, strip whitespace)
    for df, col in [(customers, "customer_city"), (sellers, "seller_city"), (geolocation, "geolocation_city")]:
        df[col] = df[col].str.strip().str.lower().str.title()
    print("  ✓ Standardized city names")

    # ── Save cleaned CSVs ───────────────────────────────────────
    print("\n── Saving cleaned CSVs to data/processed/ ──")
    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

    customers.to_csv(PROCESSED_DIR / "customers.csv", index=False)
    orders.to_csv(PROCESSED_DIR / "orders.csv", index=False)
    items.to_csv(PROCESSED_DIR / "order_items.csv", index=False)
    payments.to_csv(PROCESSED_DIR / "payments.csv", index=False)
    reviews.to_csv(PROCESSED_DIR / "reviews.csv", index=False)
    products.to_csv(PROCESSED_DIR / "products.csv", index=False)
    sellers.to_csv(PROCESSED_DIR / "sellers.csv", index=False)
    geolocation.to_csv(PROCESSED_DIR / "geolocation.csv", index=False)
    print("  ✓ All cleaned CSVs saved")

    return {
        "customers": customers,
        "orders": orders,
        "items": items,
        "payments": payments,
        "reviews": reviews,
        "products": products,
        "sellers": sellers,
        "geolocation": geolocation,
    }


def create_database(data: dict):
    """Create SQLite database and load cleaned data."""
    print(f"\n── Creating SQLite database: {DB_PATH.name} ──")

    # Remove existing DB if present
    if DB_PATH.exists():
        DB_PATH.unlink()
        print("  ✓ Removed existing database")

    conn = sqlite3.connect(str(DB_PATH))
    cursor = conn.cursor()

    # Execute schema
    schema_path = SQL_DIR / "schema.sql"
    with open(schema_path, "r", encoding="utf-8") as f:
        schema_sql = f.read()
    cursor.executescript(schema_sql)
    print("  ✓ Schema created (tables + indexes)")

    # Load data into tables
    table_mapping = {
        "dim_customers": data["customers"],
        "dim_sellers": data["sellers"],
        "dim_products": data["products"],
        "fact_orders": data["orders"],
        "fact_order_items": data["items"],
        "fact_payments": data["payments"],
        "fact_reviews": data["reviews"],
        "dim_geolocation": data["geolocation"],
    }

    for table_name, df in table_mapping.items():
        # Get columns that exist in the table schema
        cursor.execute(f"PRAGMA table_info({table_name})")
        db_columns = [row[1] for row in cursor.fetchall()]

        # Only insert columns that exist in both DataFrame and table
        common_cols = [c for c in db_columns if c in df.columns]
        df_subset = df[common_cols]

        df_subset.to_sql(table_name, conn, if_exists="append", index=False)
        print(f"  ✓ Loaded {table_name}: {len(df_subset):,} rows")

    conn.commit()

    # Verify row counts
    print("\n── Verification ──")
    for table_name in table_mapping:
        cursor.execute(f"SELECT COUNT(*) FROM {table_name}")
        count = cursor.fetchone()[0]
        print(f"  {table_name}: {count:,} rows")

    conn.close()
    print(f"\n✅ Database created successfully: {DB_PATH}")


def main():
    """Main pipeline: verify → clean → load."""
    print("=" * 60)
    print("  Olist E-Commerce — CSV to SQLite Loader")
    print("=" * 60)

    verify_raw_files()
    data = load_and_clean_data()
    create_database(data)

    print("\n" + "=" * 60)
    print("  Pipeline complete! Next steps:")
    print("  1. Run SQL queries: python scripts/run_queries.py")
    print("  2. Open notebook:   jupyter notebook notebooks/")
    print("=" * 60)


if __name__ == "__main__":
    main()
