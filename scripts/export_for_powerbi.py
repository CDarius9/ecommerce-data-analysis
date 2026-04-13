"""
Export clean CSVs optimized for Power BI import.
Removes problematic Period columns and simplifies date formats.
"""
import pandas as pd
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"
PBI_DIR = PROJECT_ROOT / "data" / "powerbi"
PBI_DIR.mkdir(parents=True, exist_ok=True)

print("Creating Power BI-optimized CSVs...")

# Customers - no changes needed
df = pd.read_csv(PROCESSED_DIR / "customers.csv")
df.to_csv(PBI_DIR / "customers.csv", index=False)
print(f"  customers.csv: {len(df):,} rows")

# Orders - remove Period column, keep dates as simple strings
df = pd.read_csv(PROCESSED_DIR / "orders.csv")
# Drop the problematic Period column
cols_to_drop = [c for c in df.columns if 'purchase_month' in c]
df = df.drop(columns=cols_to_drop, errors='ignore')
df.to_csv(PBI_DIR / "orders.csv", index=False)
print(f"  orders.csv: {len(df):,} rows, dropped: {cols_to_drop}")

# Order items
df = pd.read_csv(PROCESSED_DIR / "order_items.csv")
df.to_csv(PBI_DIR / "order_items.csv", index=False)
print(f"  order_items.csv: {len(df):,} rows")

# Payments
df = pd.read_csv(PROCESSED_DIR / "payments.csv")
df.to_csv(PBI_DIR / "payments.csv", index=False)
print(f"  payments.csv: {len(df):,} rows")

# Reviews - remove long text to reduce file size
df = pd.read_csv(PROCESSED_DIR / "reviews.csv")
df['review_comment_title'] = df['review_comment_title'].str[:100]
df['review_comment_message'] = df['review_comment_message'].str[:200]
df.to_csv(PBI_DIR / "reviews.csv", index=False)
print(f"  reviews.csv: {len(df):,} rows")

# Products
df = pd.read_csv(PROCESSED_DIR / "products.csv")
df.to_csv(PBI_DIR / "products.csv", index=False)
print(f"  products.csv: {len(df):,} rows")

# Sellers
df = pd.read_csv(PROCESSED_DIR / "sellers.csv")
df.to_csv(PBI_DIR / "sellers.csv", index=False)
print(f"  sellers.csv: {len(df):,} rows")

print(f"\nAll files saved to: {PBI_DIR}")
print("Import these into Power BI instead!")
