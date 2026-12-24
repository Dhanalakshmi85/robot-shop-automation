*** Settings ***
Documentation    One purchase checked at every level: browser, API and database.

Resource         ../../resources/api/shop_api.resource
Resource         ../../resources/pages/login_page.resource
Resource         ../../resources/pages/products_page.resource
Resource         ../../resources/pages/cart_page.resource

Suite Setup      Connect To Shop API
Test Setup       Open Shop
Test Teardown    Close Browser

Test Tags        e2e


*** Variables ***
# Only this suite buys the keyboard, so its stock is safe to check during parallel runs.
${KEYBOARD}    3


*** Test Cases ***
Purchase In The Browser Is Saved Correctly
    [Documentation]    Arrange with the API, act in the browser, check in the API and the database.
    [Tags]    smoke
    ${username}=    Register New User
    ${stock_before}=    Get Stock From Database    ${KEYBOARD}
    ${order_id}=    Buy Two Keyboards In The Browser    ${username}
    API Should Return The Order    ${username}    ${order_id}
    Database Should Hold The Order    ${order_id}
    ${stock_after}=    Get Stock From Database    ${KEYBOARD}
    Should Be Equal As Integers    ${stock_after}    ${stock_before - 2}


*** Keywords ***
Buy Two Keyboards In The Browser
    [Arguments]    ${username}
    Submit Login Form    ${username}
    Products Page Should Be Open
    Add Product From Page    ${KEYBOARD}    expected_count=1
    Add Product From Page    ${KEYBOARD}    expected_count=2
    Go To Cart
    Cart Total Should Be    €178.00
    Check Out    Robot Buyer    Test Street 1
    ${order_id}=    Order Should Be Confirmed    total=€178.00
    RETURN    ${order_id}

API Should Return The Order
    [Arguments]    ${username}    ${order_id}
    ${headers}=    Log In    ${username}
    ${response}=    GET On Session    shop    /api/orders/${order_id}    headers=${headers}    expected_status=200
    JSON Should Match Schema    ${response.json()}    order
    Should Be Equal As Numbers    ${response.json()}[total]    178.00

Database Should Hold The Order
    [Arguments]    ${order_id}
    ${order}=    Get Order From Database    ${order_id}
    Should Be Equal    ${order}[name]    Robot Buyer
    Should Be Equal As Integers    ${order}[total_cents]    17800
