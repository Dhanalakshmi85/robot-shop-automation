*** Settings ***
Documentation    Keywords that talk to the shop's REST API.

Library          RequestsLibrary
Resource         ../common.resource


*** Keywords ***
Connect To Shop API
    [Documentation]    Opens the HTTP session. Use as Suite Setup.
    Create Session    shop    ${BASE_URL}    max_retries=0

Register New User
    [Documentation]    Creates a user that only this test uses and returns the username.
    ${username}=    Unique Username
    VAR    &{user}=    username=${username}    password=${DEFAULT_PASSWORD}
    POST On Session    shop    /api/users    json=${user}    expected_status=201
    RETURN    ${username}

Log In
    [Documentation]    Logs in and returns the headers that prove who the user is.
    [Arguments]    ${username}    ${password}=${DEFAULT_PASSWORD}
    VAR    &{credentials}=    username=${username}    password=${password}
    ${response}=    POST On Session    shop    /api/login    json=${credentials}    expected_status=200
    VAR    &{headers}=    Authorization=Bearer ${response.json()}[token]
    RETURN    ${headers}

Start As New Logged In User
    [Documentation]    Gives the test its own user. Use as Test Setup.
    ${username}=    Register New User
    ${headers}=    Log In    ${username}
    VAR    ${HEADERS}=    ${headers}    scope=TEST

Add Product To Cart
    [Arguments]    ${product_id}    ${quantity}=${1}    ${expected_status}=201
    VAR    &{item}=    product_id=${product_id}    quantity=${quantity}
    ${response}=    POST On Session    shop    /api/cart/items    json=${item}
    ...    headers=${HEADERS}    expected_status=${expected_status}
    RETURN    ${response}

Get Cart
    ${response}=    GET On Session    shop    /api/cart    headers=${HEADERS}    expected_status=200
    RETURN    ${response.json()}

Place Order
    [Arguments]    ${name}=Test Buyer    ${address}=Test Street 1    ${expected_status}=201
    VAR    &{details}=    name=${name}    address=${address}
    ${response}=    POST On Session    shop    /api/orders    json=${details}
    ...    headers=${HEADERS}    expected_status=${expected_status}
    RETURN    ${response}

Error Message Should Be
    [Arguments]    ${response}    ${expected}
    Should Be Equal    ${response.json()}[error]    ${expected}
