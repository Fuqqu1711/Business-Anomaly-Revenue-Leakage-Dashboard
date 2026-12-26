"""Run the portfolio queries locally. Only aggregate results are printed."""
from pathlib import Path
import sqlite3

import csv


HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / "Cleaned.csv"
FIELDS = (
    "Row ID",
    "Order ID",
    "Sub-Category",
    "Discount",
    "Sales",
    "Profit",
    "Leakage_Flag",
)


def records():
    with SOURCE.open(newline="", encoding="cp1252") as source:
        rows = csv.reader(source)
        header = next(rows)
        selected = [header.index(name) for name in FIELDS]
        for row in rows:
            if row and row[selected[0]]:
                yield tuple(row[k] for k in selected)


def main():
    db = sqlite3.connect(":memory:")
    try:
        db.execute("""
            CREATE TABLE sales (
                line_id INTEGER,
                order_id TEXT,
                product_group TEXT,
                discount REAL,
                sales REAL,
                profit REAL,
                flag TEXT
            )
        """)
        db.executemany("INSERT INTO sales VALUES (?, ?, ?, ?, ?, ?, ?)", records())
        db.execute("PRAGMA query_only = ON")
        statement = ""
        for line in (HERE / "metrics.sql").read_text(encoding="utf-8").splitlines(True):
            statement += line
            if sqlite3.complete_statement(statement):
                result = db.execute(statement)
                print(" | ".join(col[0] for col in result.description))
                for values in result:
                    print(" | ".join(str(value) for value in values))
                print()
                statement = ""
        if statement.strip():
            raise ValueError("Incomplete query in metrics.sql")
    finally:
        db.close()


if __name__ == "__main__":
    main()
