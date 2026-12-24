"""Start the shop, run the tests, stop the shop.

python run_tests.py                     all tests
python run_tests.py --include smoke     only tests tagged "smoke"
python run_tests.py --parallel          run the test files at the same time
python run_tests.py --headed            show the browser
python run_tests.py --bugs              switch on two deliberate defects
Other options go straight to Robot Framework.
"""
import argparse
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PORT = os.getenv("SHOP_PORT", "5050")
BASE_URL = f"http://127.0.0.1:{PORT}"


def is_up():
    try:
        with urllib.request.urlopen(f"{BASE_URL}/api/health", timeout=1):
            return True
    except (urllib.error.URLError, OSError):
        return False


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--parallel", action="store_true")
    parser.add_argument("--headed", action="store_true")
    parser.add_argument("--bugs", action="store_true")
    options, robot_args = parser.parse_known_args()

    if is_up():
        sys.exit(f"Something is already running on {BASE_URL}. Stop it first, or set SHOP_PORT.")

    env = {**os.environ, "SHOP_PORT": PORT, "BASE_URL": BASE_URL, "SHOP_BUGS": "1" if options.bugs else "0"}
    if options.headed:
        env["HEADLESS"] = "0"

    results = ROOT / "results"
    results.mkdir(exist_ok=True)
    runner = ["robot"]
    if options.parallel:
        # Tell pabot exactly how to start Robot Framework, so it works without an activated .venv.
        runner = ["pabot.pabot", "--no-pabotlib", "--processes", "4",
                  "--command", sys.executable, "-m", "robot", "--end-command"]
    command = [sys.executable, "-m", *runner, "--outputdir", str(results), "--name", "RoboShop",
               *robot_args, str(ROOT / "tests")]

    with open(results / "shop.log", "w", encoding="utf-8") as log:
        shop = subprocess.Popen([sys.executable, "-m", "app"], cwd=ROOT, env=env, stdout=log, stderr=log)
        try:
            deadline = time.monotonic() + 20
            while not is_up():
                if shop.poll() is not None or time.monotonic() > deadline:
                    sys.exit("The shop did not start. See results/shop.log")
                time.sleep(0.2)
            return subprocess.call(command, cwd=ROOT, env=env)
        finally:
            shop.terminate()
            shop.wait(timeout=10)


if __name__ == "__main__":
    sys.exit(main())
