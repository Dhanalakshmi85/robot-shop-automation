# Test plan: RoboShop

## Goal
Show that a customer can log in, find products, fill a cart and place an order, and that wrong input is refused with a clear message.

## Requirements
| ID | Requirement |
| --- | --- |
| R1 | A user can register, log in and log out. Wrong or locked logins are refused. |
| R2 | Products can be listed, searched and sorted by price. |
| R3 | A user can add, change and remove cart items. Quantity per request is 1 to 10. The total is always price × quantity. |
| R4 | An order needs a name, an address, a filled cart and enough stock. It lowers the stock and empties the cart. |
| R5 | Private data needs a login, and users never see each other's orders. |

## In scope
Functional tests of the REST API and web pages, one end-to-end purchase, basic access control, and response format (contract).

## Out of scope
Performance, full security testing, accessibility, mobile devices, and real payments. The shop has no payment step.

## Approach
| Level | Tests | Why this many |
| --- | --- | --- |
| API | 17 | Fast and stable, so most rules are checked here |
| Browser | 7 | Only what a user must see and click |
| End to end | 1 | The most important journey, checked in browser, API and database |

Test design techniques: equivalence partitioning, boundary value analysis, negative testing and data-driven testing.

## Risks, most important first
| Risk | Impact | Covered by |
| --- | --- | --- |
| Wrong total: customer pays the wrong amount | High | TC-10, TC-22, TC-23, TC-25 |
| A user reads another user's order | High | TC-17 |
| More is sold than is in stock | High | TC-16 |
| Wrong sort order | Medium | TC-06, TC-21 |

## Environment
Local machine or GitHub Actions, Python 3.13, headless Chrome, SQLite database created again on every start.

## Entry criteria
The shop starts and `/api/health` answers.

## Exit criteria
All tests ran, all smoke tests pass, and no open defect has high severity.
