CREATE TABLE IF NOT EXISTS raw.events (
    event_time TEXT,
    event_type TEXT,
    product_id TEXT,
    category_id TEXT,
    category_code TEXT,
    brand TEXT,
    price TEXT,
    user_id TEXT,
    user_session TEXT,
    source_file TEXT -- which CSV each row came from (data lineage)
);
-- One row per loaded file, written by src/load_raw_events.py
CREATE TABLE IF NOT EXISTS raw.load_log (
    source_file TEXT PRIMARY KEY,
    rows_loaded BIGINT NOT NULL,
    load_seconds NUMERIC,
    loaded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);