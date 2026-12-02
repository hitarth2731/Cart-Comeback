# Dev Log

## 2026-12-02

- Completed Phase 1 (Ask): project brief, decision log, README.
- Downloaded 2019-Oct.csv and 2019-Nov.csv (REES46 multi-category store) into data/raw/.
- Created PostgreSQL database `cart_comeback` with `raw` and `clean` schemas.

## 2026-12-02 (afternoon)

- Built `src/load_raw_events.py`: dynamic, idempotent loader using Postgres COPY with a load log.
- Loaded 109,950,743 events (Oct 42.4M + Nov 67.5M) in ~7.3 minutes.
- Verified the load: table counts reconcile with raw.load_log; date ranges cover exactly
  1 Oct – 30 Nov 2019; event types are view / cart / purchase only.
- Confirmed: no remove_from_cart event in this dataset.
- Wrote docs/data_dictionary.md. Phase 2 (Prepare) complete.
