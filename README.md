# RoboShop test automation

Browser, API and database tests for an online shop, built with **Robot Framework**, **Python** and **Selenium**.

29 automated tests · page objects · data-driven tests · custom Python keywords · JSON contract checks · parallel runs · GitHub Actions

![Robot Framework report: 25 of 25 tests passed](docs/images/report.png)

## About this project

This is my practice project for learning QA test automation. The demo shop and the first 25 tests were created with AI assistance. I am adding more tests step by step, with AI guidance, starting with login and logout in [my_first_test.robot](tests/ui/my_first_test.robot).

## What it shows

| Skill | Where |
| --- | --- |
| Test planning by risk | [docs/TEST_PLAN.md](docs/TEST_PLAN.md) |
| Test design and traceability | [docs/TEST_CASES.md](docs/TEST_CASES.md) |
| Bug reporting | [docs/BUG_REPORTS.md](docs/BUG_REPORTS.md) |
| REST API testing | [tests/api](tests/api) |
| Browser testing with page objects | [tests/ui](tests/ui), [resources/pages](resources/pages) |
| One purchase checked in browser, API and database | [tests/e2e/purchase.robot](tests/e2e/purchase.robot) |
| Custom Python keywords | [libraries/ShopLibrary.py](libraries/ShopLibrary.py) |
| CI pipeline | [.github/workflows/tests.yml](.github/workflows/tests.yml) |

The shop itself is a small demo app in [app](app), made for this project. It runs on your computer, so the tests do not depend on another website.

## Run it

You need Python 3.10 or newer and Google Chrome. Selenium finds the Chrome driver for you.

**Windows**
```
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python run_tests.py
```

**Mac or Linux**
```
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python run_tests.py
```

Then open `results/report.html`.

Add an option at the end of the last command:

| Option | What it does |
| --- | --- |
| `--headed` | Shows the browser while it works |
| `--include smoke` | Runs only the most important tests |
| `--include api` | Runs only the API tests |
| `--parallel` | Runs the test files at the same time |
| `--bugs` | Switches on two deliberate defects. 5 tests must fail. |

To use the shop yourself, run `.venv\Scripts\python -m app` and open http://127.0.0.1:5050. Log in with `demo` and `Demo123!`.

## How it is built

```
tests/        what is checked, in plain words
resources/    how it is done: API keywords and page objects
libraries/    Python keywords for what the libraries cannot do
data/schemas/ the agreed format of API responses
variables/    settings, all changeable with environment variables
app/          the shop under test
```

Design decisions:

- **Most tests use the API.** They are faster and more stable. The browser is used only for what a user sees.
- **Every test makes its own user.** Tests do not disturb each other, so they can run in parallel and in any order.
- **No fixed sleeps.** Tests wait for a condition, such as the cart number changing.
- **`data-testid` locators.** Changing the design does not break the tests.

![The RoboShop products page](docs/images/shop.png)
