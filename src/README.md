# src

Python scripts for loading data into PostgreSQL.

| Script               | What it does                                                                          |
| -------------------- | ------------------------------------------------------------------------------------- |
| `config.py`          | Project paths; loads database settings from `.env`                                    |
| `load_raw_events.py` | Loads every CSV in `data/raw/` into `raw.events`, logging each file in `raw.load_log` |

**Run order:** `sql/01_create_raw_tables.sql` → `uv run python src/load_raw_events.py`
