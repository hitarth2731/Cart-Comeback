"""Load raw REES46 clickstream CSVs into raw.events.

Finds every CSV in data/raw/, streams each one into PostgreSQL with COPY,
and tags every row with the file it came from (source_file). Each file is
loaded in a single transaction and recorded in raw.load_log, so files that
are already loaded are skipped and a failed load leaves nothing behind.

Run sql/01_create_raw_tables.sql first.

Usage:
    uv run python src/load_raw_events.py
"""

import time
import psycopg
from psycopg import sql
from config import RAW_DATA_DIR

CHUNK_SIZE = 8 * 1024 * 1024  # stream the file to Postgres 8 MB at a time
COLUMNS = [
    "event_time",
    "event_type",
    "product_id",
    "category_id",
    "category_code",
    "brand",
    "price",
    "user_id",
    "user_session",
]


def already_loaded(conn, file_name):
    row = conn.execute(
        "SELECT 1 FROM raw.load_log WHERE source_file = %s", (file_name,)
    ).fetchone()
    return row is not None


def load_file(conn, path):
    file_name = path.name
    size_mb = path.stat().st_size / 1024**2
    copy_stmt = sql.SQL(
        "COPY raw.events ({}) FROM STDIN WITH (FORMAT csv, HEADER true)"
    ).format(sql.SQL(", ").join(map(sql.Identifier, COLUMNS)))

    print(f"Loading {file_name} ({size_mb:,.0f} MB)...")
    start = time.perf_counter()

    with conn.transaction(), conn.cursor() as cur:
        # Every row copied in this transaction gets this file's name.
        cur.execute(
            sql.SQL(
                "ALTER TABLE raw.events ALTER COLUMN source_file SET DEFAULT {}"
            ).format(sql.Literal(file_name))
        )

        written = 0
        with cur.copy(copy_stmt) as copy, path.open("rb") as f:
            while chunk := f.read(CHUNK_SIZE):
                copy.write(chunk)
                written += len(chunk)
                print(f"  {written / 1024**2:,.0f} / {size_mb:,.0f} MB", end="\r")
        rows = cur.rowcount

        cur.execute("ALTER TABLE raw.events ALTER COLUMN source_file DROP DEFAULT")
        elapsed = time.perf_counter() - start
        cur.execute(
            "INSERT INTO raw.load_log (source_file, rows_loaded, load_seconds) "
            "VALUES (%s, %s, %s)",
            (file_name, rows, round(elapsed, 1)),
        )

    print(f"\n  Done: {rows:,} rows in {elapsed / 60:.1f} min")


def main():
    files = sorted(RAW_DATA_DIR.glob("*.csv"))
    if not files:
        raise SystemExit(f"No CSV files found in {RAW_DATA_DIR}")

    with psycopg.connect(autocommit=True) as conn:
        for path in files:
            if already_loaded(conn, path.name):
                print(f"Skipping {path.name} (already loaded)")
                continue
            load_file(conn, path)


if __name__ == "__main__":
    main()
