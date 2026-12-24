*** Settings ***
Documentation    Login, registration and access control.

Resource         ../../resources/api/shop_api.resource

Suite Setup      Connect To Shop API

Test Tags        api    auth


*** Test Cases ***
New User Can Register And Log In
    [Tags]    smoke
    ${username}=    Register New User
    ${headers}=    Log In    ${username}
    GET On Session    shop    /api/cart    headers=${headers}    expected_status=200

Username Can Only Be Registered Once
    ${username}=    Register New User
    VAR    &{user}=    username=${username}    password=${DEFAULT_PASSWORD}
    ${response}=    POST On Session    shop    /api/users    json=${user}    expected_status=409
    Error Message Should Be    ${response}    Username is already taken

Bad Logins Are Rejected
    [Documentation]    Data-driven: one row per case. Every row runs, even if an earlier one fails.
    [Tags]    negative
    [Template]    Login Should Fail
    # username    password    status    message
    demo    wrong-pass    401    Wrong username or password
    nobody    Demo123!    401    Wrong username or password
    locked    Demo123!    403    This account is locked
    ${EMPTY}    Demo123!    400    username is required
    demo    ${EMPTY}    400    password is required

Private Pages Of The API Need A Login
    [Tags]    negative    security
    [Template]    Request Without Login Should Fail
    GET    /api/cart
    POST    /api/cart/items
    DELETE    /api/cart/items/1
    POST    /api/orders
    GET    /api/orders/1


*** Keywords ***
Login Should Fail
    [Arguments]    ${username}    ${password}    ${status}    ${message}
    VAR    &{credentials}=    username=${username}    password=${password}
    ${response}=    POST On Session    shop    /api/login    json=${credentials}    expected_status=${status}
    Error Message Should Be    ${response}    ${message}

Request Without Login Should Fail
    [Arguments]    ${method}    ${path}
    ${response}=    Run Keyword    ${method} On Session    shop    ${path}    expected_status=401
    Error Message Should Be    ${response}    Login required
