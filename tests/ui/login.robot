*** Settings ***
Documentation    Login and logout in the browser.

Resource         ../../resources/api/shop_api.resource
Resource         ../../resources/pages/login_page.resource
Resource         ../../resources/pages/products_page.resource

Suite Setup      Connect To Shop API
Test Setup       Open Shop
Test Teardown    Close Browser

Test Tags        ui    auth


*** Test Cases ***
User Can Log In And Log Out
    [Tags]    smoke
    ${username}=    Register New User
    Submit Login Form    ${username}
    Products Page Should Be Open
    Log Out
    Login Page Should Be Open

Bad Logins Show A Clear Message
    [Tags]    negative
    [Template]    Login Should Show Error
    demo    wrong-pass    Wrong username or password
    locked    Demo123!    This account is locked
    ${EMPTY}    Demo123!    username is required

Products Page Needs A Login
    [Tags]    negative    security
    Go To    ${BASE_URL}/products
    Login Page Should Be Open


*** Keywords ***
Login Should Show Error
    [Arguments]    ${username}    ${password}    ${message}
    Submit Login Form    ${username}    ${password}
    Login Error Should Be    ${message}
