# Bug reports

These two defects were put into the shop **on purpose**, to show that the tests find them. Run `python run_tests.py --bugs` to see them. Without `--bugs` the shop works correctly.

With both defects on, 5 of 25 tests fail.

## BUG-1: Cart total ignores quantity
| Field | Value |
| --- | --- |
| Severity | High: the customer is charged the wrong amount |
| Priority | High: fix before release |
| Requirement | R3 |
| Found by | TC-10, TC-22, TC-25 |

**Steps**
1. Log in as a new user.
2. Add 2 × Wireless Mouse (€19.50) and 1 × Coffee Mug (€9.99).
3. Read the cart total.

**Expected:** €48.99

**Actual:** €29.49

**Likely cause:** the total adds each price once and does not multiply by quantity.

## BUG-2: "Price: high to low" sorts low to high
| Field | Value |
| --- | --- |
| Severity | Medium: the shop works, but the list misleads |
| Priority | Medium |
| Requirement | R2 |
| Found by | TC-06, TC-21 |

**Steps**
1. Log in and open Products.
2. Choose "Price: high to low".

**Expected:** 149.00, 89.00, 49.99, 24.75, 19.50, 9.99

**Actual:** 9.99, 19.50, 24.75, 49.99, 89.00, 149.00

**Likely cause:** the descending direction is missing in the database query. The API test fails too, so the defect is in the back end, not in the page.
