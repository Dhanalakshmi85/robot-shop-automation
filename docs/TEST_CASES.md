# Test cases and traceability

Every requirement in the [test plan](TEST_PLAN.md) has at least one test. Every test below is automated.

| ID | Test | Requirement | Level | Technique | Expected result |
| --- | --- | --- | --- | --- | --- |
| TC-01 | New user can register and log in | R1 | API | Positive | Login gives a token that opens the cart |
| TC-02 | Username can only be registered once | R1 | API | Negative | 409, clear message |
| TC-03 | Bad logins are rejected (5 rows) | R1 | API | Equivalence partitioning, data-driven | 400, 401 or 403 with the right message |
| TC-04 | Private pages of the API need a login (5 rows) | R5 | API | Negative, security | 401 |
| TC-05 | Product list has the agreed format | R2 | API | Contract | Matches the JSON schema |
| TC-06 | Products can be sorted by price (2 rows) | R2 | API | Data-driven | Right order both ways |
| TC-07 | Search finds only matching products | R2 | API | Positive | One product |
| TC-08 | Search without a match returns an empty list | R2 | API | Negative | Empty list, no error |
| TC-09 | Unknown product returns 404 | R2 | API | Negative | 404 |
| TC-10 | Cart total counts every item | R3 | API | Positive | 2 × 19.50 + 9.99 = 48.99 |
| TC-11 | Quantity can be changed | R3 | API | Positive | Quantity is 4 |
| TC-12 | Product can be removed | R3 | API | Positive | Cart is empty |
| TC-13 | Invalid quantities are rejected (5 rows) | R3 | API | Boundary value analysis | 400 for 0, 11, -1, 1.5 and "two" |
| TC-14 | Order is created and cart is emptied | R4 | API | Positive, contract | 201, right total, empty cart |
| TC-15 | Empty cart cannot be ordered | R4 | API | Negative | 400 |
| TC-16 | Order larger than stock is refused | R4 | API | Negative | 409, stock unchanged |
| TC-17 | User cannot read another user's order | R5 | API | Security | 404 |
| TC-18 | User can log in and log out | R1 | Browser | Positive | Products page, then login page |
| TC-19 | Bad logins show a clear message (3 rows) | R1 | Browser | Data-driven, negative | Message on the page |
| TC-20 | Products page needs a login | R5 | Browser | Security | Login page opens |
| TC-21 | Products can be sorted from high to low price | R2 | Browser | Positive | Highest price first |
| TC-22 | Cart shows the right total | R3 | Browser | Positive | €69.97 |
| TC-23 | Removing a product updates the total | R3 | Browser | Positive | €59.98, then €9.99 |
| TC-24 | Checkout needs an address | R4 | Browser | Negative | "address is required" |
| TC-25 | Purchase in the browser is saved correctly | R1 to R4 | End to end | Positive | Same order in browser, API and database |

## Known gaps
- The upper valid quantity (10) is only used in TC-16, not checked on its own.
- An order without a name is not tested.
- Only Chrome runs automatically. `BROWSER=firefox` is supported but not part of the pipeline.
