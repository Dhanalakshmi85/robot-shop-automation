"""Settings for the tests. Every value can be changed with an environment variable."""
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

BASE_URL = os.getenv("BASE_URL", "http://127.0.0.1:5050")
DB_PATH = os.getenv("SHOP_DB", str(ROOT / "app" / "shop.db"))
SCHEMA_DIR = str(ROOT / "data" / "schemas")

BROWSER = os.getenv("BROWSER", "chrome")
HEADLESS = os.getenv("HEADLESS", "1") == "1"
TIMEOUT = os.getenv("TIMEOUT", "10s")

DEFAULT_PASSWORD = "Robot123!"
