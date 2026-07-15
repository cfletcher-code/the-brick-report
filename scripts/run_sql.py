"""Run one or more .sql files against the project DuckDB database.

Usage: python scripts/run_sql.py sql/01_staging.sql [sql/02_marts.sql ...]
"""
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    con = duckdb.connect(str(ROOT / "lego.duckdb"))
    for arg in sys.argv[1:]:
        sql = (ROOT / arg).read_text(encoding="utf-8")
        print(f"== {arg}")
        con.execute(sql)
    # small report of what exists now
    for row in con.sql(
        "SELECT table_schema, table_name FROM information_schema.tables "
        "ORDER BY table_schema, table_name").fetchall():
        n = con.sql(f'SELECT count(*) FROM "{row[0]}"."{row[1]}"').fetchone()[0]
        print(f"  {row[0]}.{row[1]}: {n:,} rows")
    return 0


if __name__ == "__main__":
    sys.exit(main())
