"""Start the shop: python -m app"""
import os

from app.server import create_app

if __name__ == "__main__":
    create_app().run(host="127.0.0.1", port=int(os.getenv("SHOP_PORT", "5050")), threaded=True)
