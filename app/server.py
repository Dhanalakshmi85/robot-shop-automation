"""RoboShop: a small online shop used as the application under test.

The web pages call the same REST API that the API tests call.
Set SHOP_BUGS=1 to switch on two deliberate defects (see README).
"""
import os
import secrets
import sqlite3
from pathlib import Path

from flask import Flask, g, jsonify, render_template, request
from werkzeug.security import check_password_hash, generate_password_hash

DEFAULT_DB = Path(__file__).parent / "shop.db"

SCHEMA = """
CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT UNIQUE NOT NULL,
                    password_hash TEXT NOT NULL, locked INTEGER NOT NULL DEFAULT 0);
CREATE TABLE tokens (token TEXT PRIMARY KEY, user_id INTEGER NOT NULL);
CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT NOT NULL, icon TEXT NOT NULL,
                       price_cents INTEGER NOT NULL, stock INTEGER NOT NULL);
CREATE TABLE cart_items (user_id INTEGER NOT NULL, product_id INTEGER NOT NULL,
                         quantity INTEGER NOT NULL, PRIMARY KEY (user_id, product_id));
CREATE TABLE orders (id INTEGER PRIMARY KEY, user_id INTEGER NOT NULL, name TEXT NOT NULL,
                     address TEXT NOT NULL, total_cents INTEGER NOT NULL, status TEXT NOT NULL);
CREATE TABLE order_items (order_id INTEGER NOT NULL, product_id INTEGER NOT NULL,
                          quantity INTEGER NOT NULL, price_cents INTEGER NOT NULL);
"""

PRODUCTS = [
    (1, "Laptop Backpack", "🎒", 4999, 1000),
    (2, "Wireless Mouse", "🖱️", 1950, 1000),
    (3, "Mechanical Keyboard", "⌨️", 8900, 1000),
    (4, "Desk Lamp", "💡", 2475, 1000),
    (5, "Coffee Mug", "☕", 999, 1000),
    (6, "Limited Edition Robot", "🤖", 14900, 3),
]


class ApiError(Exception):
    def __init__(self, status, message):
        super().__init__(message)
        self.status = status
        self.message = message


def init_db(path):
    Path(path).unlink(missing_ok=True)
    con = sqlite3.connect(path)
    con.executescript(SCHEMA)
    con.executemany("INSERT INTO products VALUES (?,?,?,?,?)", PRODUCTS)
    con.executemany(
        "INSERT INTO users (username, password_hash, locked) VALUES (?,?,?)",
        [("demo", generate_password_hash("Demo123!"), 0),
         ("locked", generate_password_hash("Demo123!"), 1)],
    )
    con.commit()
    con.close()


def create_app(db_path=None, bugs=None):
    app = Flask(__name__)
    app.json.sort_keys = False
    db_path = str(db_path or os.getenv("SHOP_DB") or DEFAULT_DB)
    bugs = os.getenv("SHOP_BUGS") == "1" if bugs is None else bugs
    init_db(db_path)

    # ---------- helpers ----------
    def db():
        if "db" not in g:
            g.db = sqlite3.connect(db_path, timeout=10)
            g.db.row_factory = sqlite3.Row
        return g.db

    @app.teardown_appcontext
    def close_db(_error):
        con = g.pop("db", None)
        if con is not None:
            con.close()

    @app.errorhandler(ApiError)
    def handle_api_error(error):
        return jsonify(error=error.message), error.status

    def body():
        data = request.get_json(silent=True)
        if not isinstance(data, dict):
            raise ApiError(400, "Request body must be a JSON object")
        return data

    def text(data, *fields):
        values = [data.get(field) for field in fields]
        for field, value in zip(fields, values):
            if not isinstance(value, str) or not value.strip():
                raise ApiError(400, f"{field} is required")
        return values

    def current_user():
        token = request.headers.get("Authorization", "").removeprefix("Bearer ")
        row = db().execute("SELECT user_id FROM tokens WHERE token = ?", (token,)).fetchone()
        if row is None:
            raise ApiError(401, "Login required")
        return row["user_id"]

    def quantity_from(data):
        quantity = data.get("quantity", 1)
        if type(quantity) is not int or not 1 <= quantity <= 10:
            raise ApiError(400, "quantity must be a whole number from 1 to 10")
        return quantity

    def product_json(row):
        return {"id": row["id"], "name": row["name"], "icon": row["icon"],
                "price": row["price_cents"] / 100, "stock": row["stock"]}

    def get_product(product_id):
        row = db().execute("SELECT * FROM products WHERE id = ?", (product_id,)).fetchone()
        if row is None:
            raise ApiError(404, "Product not found")
        return row

    def cart_rows(user_id):
        return db().execute(
            "SELECT p.id, p.name, p.price_cents, c.quantity FROM cart_items c"
            " JOIN products p ON p.id = c.product_id WHERE c.user_id = ? ORDER BY p.id",
            (user_id,)).fetchall()

    def total_cents(rows):
        if bugs:  # deliberate defect 1: quantity is ignored
            return sum(row["price_cents"] for row in rows)
        return sum(row["price_cents"] * row["quantity"] for row in rows)

    def cart_json(user_id):
        rows = cart_rows(user_id)
        return {"items": [{"product_id": r["id"], "name": r["name"], "price": r["price_cents"] / 100,
                           "quantity": r["quantity"]} for r in rows],
                "count": sum(r["quantity"] for r in rows),
                "total": total_cents(rows) / 100}

    # ---------- web pages ----------
    @app.get("/")
    def login_page():
        return render_template("login.html")

    @app.get("/products")
    def products_page():
        return render_template("products.html")

    @app.get("/cart")
    def cart_page():
        return render_template("cart.html")

    # ---------- REST API ----------
    @app.get("/api/health")
    def health():
        return jsonify(status="ok")

    @app.post("/api/users")
    def register():
        username, password = text(body(), "username", "password")
        if len(password) < 8:
            raise ApiError(400, "password must have at least 8 characters")
        try:
            cursor = db().execute("INSERT INTO users (username, password_hash) VALUES (?,?)",
                                  (username, generate_password_hash(password)))
        except sqlite3.IntegrityError:
            raise ApiError(409, "Username is already taken") from None
        db().commit()
        return jsonify(id=cursor.lastrowid, username=username), 201

    @app.post("/api/login")
    def login():
        username, password = text(body(), "username", "password")
        user = db().execute("SELECT * FROM users WHERE username = ?", (username,)).fetchone()
        if user is None or not check_password_hash(user["password_hash"], password):
            raise ApiError(401, "Wrong username or password")
        if user["locked"]:
            raise ApiError(403, "This account is locked")
        token = secrets.token_hex(16)
        db().execute("INSERT INTO tokens VALUES (?,?)", (token, user["id"]))
        db().commit()
        return jsonify(token=token)

    @app.get("/api/products")
    def products():
        orders = {"id": "id", "name": "name", "price_asc": "price_cents", "price_desc": "price_cents DESC"}
        if bugs:  # deliberate defect 2: "high to low" sorts low to high
            orders["price_desc"] = "price_cents"
        sort = request.args.get("sort", "id")
        if sort not in orders:
            raise ApiError(400, "Unknown sort value")
        rows = db().execute(f"SELECT * FROM products WHERE name LIKE ? ORDER BY {orders[sort]}",
                            (f"%{request.args.get('search', '')}%",)).fetchall()
        return jsonify([product_json(row) for row in rows])

    @app.get("/api/products/<int:product_id>")
    def product(product_id):
        return jsonify(product_json(get_product(product_id)))

    @app.get("/api/cart")
    def cart():
        return jsonify(cart_json(current_user()))

    @app.post("/api/cart/items")
    def add_to_cart():
        user_id, data = current_user(), body()
        product_id, quantity = data.get("product_id"), quantity_from(data)
        get_product(product_id if type(product_id) is int else -1)
        db().execute("INSERT INTO cart_items VALUES (?,?,?) ON CONFLICT (user_id, product_id)"
                     " DO UPDATE SET quantity = quantity + excluded.quantity",
                     (user_id, product_id, quantity))
        db().commit()
        return jsonify(cart_json(user_id)), 201

    @app.route("/api/cart/items/<int:product_id>", methods=["PUT", "DELETE"])
    def change_cart_item(product_id):
        user_id = current_user()
        if request.method == "PUT":
            cursor = db().execute("UPDATE cart_items SET quantity = ? WHERE user_id = ? AND product_id = ?",
                                  (quantity_from(body()), user_id, product_id))
        else:
            cursor = db().execute("DELETE FROM cart_items WHERE user_id = ? AND product_id = ?",
                                  (user_id, product_id))
        if cursor.rowcount == 0:
            raise ApiError(404, "Product is not in the cart")
        db().commit()
        return jsonify(cart_json(user_id))

    @app.post("/api/orders")
    def create_order():
        user_id = current_user()
        name, address = text(body(), "name", "address")
        db().execute("BEGIN IMMEDIATE")
        rows = cart_rows(user_id)
        if not rows:
            raise ApiError(400, "Cart is empty")
        for row in rows:
            cursor = db().execute("UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?",
                                  (row["quantity"], row["id"], row["quantity"]))
            if cursor.rowcount == 0:
                db().rollback()
                raise ApiError(409, f"Not enough stock for {row['name']}")
        order_id = db().execute(
            "INSERT INTO orders (user_id, name, address, total_cents, status) VALUES (?,?,?,?,'confirmed')",
            (user_id, name, address, total_cents(rows))).lastrowid
        db().executemany("INSERT INTO order_items VALUES (?,?,?,?)",
                         [(order_id, r["id"], r["quantity"], r["price_cents"]) for r in rows])
        db().execute("DELETE FROM cart_items WHERE user_id = ?", (user_id,))
        db().commit()
        return jsonify(order_json(order_id, user_id)), 201

    def order_json(order_id, user_id):
        order = db().execute("SELECT * FROM orders WHERE id = ? AND user_id = ?",
                             (order_id, user_id)).fetchone()
        if order is None:
            raise ApiError(404, "Order not found")
        items = db().execute("SELECT * FROM order_items WHERE order_id = ?", (order_id,)).fetchall()
        return {"id": order["id"], "status": order["status"], "name": order["name"],
                "address": order["address"], "total": order["total_cents"] / 100,
                "items": [{"product_id": i["product_id"], "quantity": i["quantity"],
                           "price": i["price_cents"] / 100} for i in items]}

    @app.get("/api/orders/<int:order_id>")
    def order(order_id):
        return jsonify(order_json(order_id, current_user()))

    return app
