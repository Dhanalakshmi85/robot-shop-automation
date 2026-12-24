"""Custom Python keywords for things the ready-made libraries do not cover."""
import json
import sqlite3
import uuid
from pathlib import Path

from jsonschema import Draft202012Validator
from robot.api import logger
from robot.api.deco import keyword, library


@library(scope="GLOBAL")
class ShopLibrary:
    def __init__(self, db_path, schema_dir):
        self.db_path = db_path
        self.schema_dir = Path(schema_dir)

    @keyword
    def unique_username(self, prefix="user"):
        """Return a username no other test uses, so tests can run in parallel."""
        return f"{prefix}_{uuid.uuid4().hex[:10]}"

    @keyword
    def json_should_match_schema(self, data, schema_name):
        """Fail, listing every problem, if ``data`` breaks data/schemas/<schema_name>.json."""
        schema = json.loads((self.schema_dir / f"{schema_name}.json").read_text(encoding="utf-8"))
        problems = [f"{error.json_path}: {error.message}"
                    for error in Draft202012Validator(schema).iter_errors(data)]
        if problems:
            raise AssertionError(f"JSON does not match schema '{schema_name}':\n" + "\n".join(problems))
        logger.info(f"JSON matches schema '{schema_name}'")

    @keyword
    def price_to_number(self, text):
        """Turn a price shown on a page, such as ``€49.99``, into a number."""
        return float(text.replace("€", "").strip())

    @keyword
    def list_should_be_sorted(self, values, descending: bool = False):
        """Fail if ``values`` are not in ascending (or descending) order."""
        expected = sorted(values, reverse=descending)
        if list(values) != expected:
            raise AssertionError(f"Wrong order.\nExpected: {expected}\nActual:   {list(values)}")

    @keyword
    def get_stock_from_database(self, product_id: int) -> int:
        """Read a product's stock straight from the database."""
        return self._fetch_one("SELECT stock FROM products WHERE id = ?", product_id)[0]

    @keyword
    def get_order_from_database(self, order_id: int) -> dict:
        """Return the saved order's status, name and total in cents."""
        row = self._fetch_one("SELECT status, name, total_cents FROM orders WHERE id = ?", order_id)
        return dict(zip(("status", "name", "total_cents"), row))

    def _fetch_one(self, sql, *params):
        connection = sqlite3.connect(self.db_path, timeout=10)
        try:
            row = connection.execute(sql, params).fetchone()
        finally:
            connection.close()
        if row is None:
            raise AssertionError(f"No database row found for {params}")
        return row
