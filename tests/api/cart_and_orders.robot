*** Settings ***
Documentation    Cart changes (POST, PUT, DELETE) and orders.

Resource         ../../resources/api/shop_api.resource

Suite Setup      Connect To Shop API
Test Setup       Start As New Logged In User

Test Tags        api    cart


*** Variables ***
${MOUSE}         ${2}
${MUG}           ${5}
${RARE_ROBOT}    ${6}


*** Test Cases ***
Cart Total Counts Every Item
    [Tags]    smoke
    Add Product To Cart    ${MOUSE}    ${2}
    Add Product To Cart    ${MUG}
    ${cart}=    Get Cart
    Should Be Equal As Integers    ${cart}[count]    3
    Should Be Equal As Numbers    ${cart}[total]    48.99

Quantity Can Be Changed
    Add Product To Cart    ${MUG}
    VAR    &{change}=    quantity=${4}
    PUT On Session    shop    /api/cart/items/${MUG}    json=${change}    headers=${HEADERS}    expected_status=200
    ${cart}=    Get Cart
    Should Be Equal As Integers    ${cart}[items][0][quantity]    4

Product Can Be Removed
    Add Product To Cart    ${MUG}
    DELETE On Session    shop    /api/cart/items/${MUG}    headers=${HEADERS}    expected_status=200
    ${cart}=    Get Cart
    Should Be Empty    ${cart}[items]

Invalid Quantities Are Rejected
    [Documentation]    Boundary values: 1 and 10 are allowed, so test just outside them.
    [Tags]    negative    boundary
    [Template]    Quantity Should Be Rejected
    ${0}
    ${11}
    ${-1}
    ${1.5}
    two

Order Is Created And Cart Is Emptied
    [Tags]    smoke    orders    contract
    Add Product To Cart    ${MOUSE}
    ${response}=    Place Order
    JSON Should Match Schema    ${response.json()}    order
    Should Be Equal As Numbers    ${response.json()}[total]    19.50
    ${cart}=    Get Cart
    Should Be Empty    ${cart}[items]

Empty Cart Cannot Be Ordered
    [Tags]    negative    orders
    ${response}=    Place Order    expected_status=400
    Error Message Should Be    ${response}    Cart is empty

Order Larger Than Stock Is Refused
    [Tags]    negative    orders
    Add Product To Cart    ${RARE_ROBOT}    ${10}
    ${response}=    Place Order    expected_status=409
    Error Message Should Be    ${response}    Not enough stock for Limited Edition Robot
    ${stock}=    Get Stock From Database    ${RARE_ROBOT}
    Should Be Equal As Integers    ${stock}    3

User Cannot Read Another User's Order
    [Tags]    negative    orders    security
    Add Product To Cart    ${MUG}
    ${response}=    Place Order
    VAR    ${order_id}=    ${response.json()}[id]
    Start As New Logged In User
    GET On Session    shop    /api/orders/${order_id}    headers=${HEADERS}    expected_status=404


*** Keywords ***
Quantity Should Be Rejected
    [Arguments]    ${quantity}
    ${response}=    Add Product To Cart    ${MUG}    ${quantity}    expected_status=400
    Error Message Should Be    ${response}    quantity must be a whole number from 1 to 10
