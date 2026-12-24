*** Settings ***
Documentation    Sorting, cart and checkout form in the browser.

Resource         ../../resources/api/shop_api.resource
Resource         ../../resources/pages/login_page.resource
Resource         ../../resources/pages/products_page.resource
Resource         ../../resources/pages/cart_page.resource

Suite Setup      Connect To Shop API
Test Setup       Open Shop As New User
Test Teardown    Close Browser

Test Tags        ui    cart


*** Variables ***
${BACKPACK}    1
${MUG}         5


*** Test Cases ***
Products Can Be Sorted From High To Low Price
    [Tags]    products
    Sort Products By    price_desc
    ${prices}=    Get Shown Prices
    List Should Be Sorted    ${prices}    descending=${True}

Cart Shows The Right Total
    [Tags]    smoke
    Add Product From Page    ${MUG}    expected_count=1
    Add Product From Page    ${MUG}    expected_count=2
    Add Product From Page    ${BACKPACK}    expected_count=3
    Go To Cart
    Cart Total Should Be    €69.97

Removing A Product Updates The Total
    Add Product From Page    ${MUG}    expected_count=1
    Add Product From Page    ${BACKPACK}    expected_count=2
    Go To Cart
    Cart Total Should Be    €59.98
    Remove Product From Cart Page    ${BACKPACK}
    Cart Total Should Be    €9.99

Checkout Needs An Address
    [Tags]    negative
    Add Product From Page    ${MUG}    expected_count=1
    Go To Cart
    Cart Total Should Be    €9.99
    Check Out    Test Buyer    ${EMPTY}
    Checkout Error Should Be    address is required


*** Keywords ***
Open Shop As New User
    [Documentation]    The user is created through the API because that is faster than the browser.
    ${username}=    Register New User
    Open Shop
    Submit Login Form    ${username}
    Products Page Should Be Open
