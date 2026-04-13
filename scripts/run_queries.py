"""
run_queries.py — Execute all SQL queries against the SQLite database
=====================================================================
Runs each .sql file in the sql/ directory (except schema.sql),
prints the results, and exports them as CSV to outputs/query_results/.

Usage:
    python scripts/run_queries.py
"""

import os
import sqlite3
import pandas as pd
from pathlib import Path

# ─── Configuration ───────────────────────────────────────────────
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "ecommerce.db"
SQL_DIR = PROJECT_ROOT / "sql"
OUTPUT_DIR = PROJECT_ROOT / "outputs" / "query_results"


def run_all_queries():
    """Execute all SQL query files and export results."""
    print("=" * 60)
    print("  Olist E-Commerce — SQL Query Runner")
    print("=" * 60)

    # Verify database exists
    if not DB_PATH.exists():
        print(f"ERROR: Database not found at {DB_PATH}")
        print("Run 'python scripts/load_to_sqlite.py' first.")
        return

    # Create output directory
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    # Connect to database
    conn = sqlite3.connect(str(DB_PATH))

    # Get all SQL files (sorted, excluding schema)
    sql_files = sorted([
        f for f in SQL_DIR.glob("*.sql")
        if f.name != "schema.sql"
    ])

    print(f"\nFound {len(sql_files)} query files to execute.\n")

    for sql_file in sql_files:
        print("-" * 60)
        print(f"📄 {sql_file.name}")
        print("-" * 60)

        # Read SQL
        with open(sql_file, "r", encoding="utf-8") as f:
            sql_content = f.read()

        # Print the business question (extract from header comment)
        for line in sql_content.split("\n"):
            if line.strip().startswith("-- Business Question:"):
                question = line.replace("-- Business Question:", "").strip()
                print(f"❓ {question}")
                break

        try:
            # Execute query
            df = pd.read_sql_query(sql_content, conn)

            # Display results
            print(f"📊 Results ({len(df)} rows):\n")
            with pd.option_context("display.max_rows", 20, "display.max_columns", 10, "display.width", 120):
                print(df.to_string(index=False))

            # Export to CSV
            output_name = sql_file.stem + ".csv"
            output_path = OUTPUT_DIR / output_name
            df.to_csv(output_path, index=False)
            print(f"\n💾 Saved to: outputs/query_results/{output_name}")

        except Exception as e:
            print(f"❌ Error executing query: {e}")

        print()

    conn.close()
    print("=" * 60)
    print(f"  ✅ All queries executed. Results in: outputs/query_results/")
    print("=" * 60)


if __name__ == "__main__":
    run_all_queries()
