"""Project paths and database settings.

Database settings are read from .env as standard PG* variables
(PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD), which psycopg
picks up automatically when connecting.
"""

from pathlib import Path
from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
load_dotenv(PROJECT_ROOT / ".env")
