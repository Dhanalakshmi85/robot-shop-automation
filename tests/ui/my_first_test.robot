*** Settings ***
Resource         ../../resources/common.resource
Resource         ../../resources/pages/login_page.resource
Resource         ../../resources/pages/products_page.resource
Test Setup       Open Shop
Test Teardown    Close Browser

*** Test Cases ***
Login Without Password Shows Error
    [Tags]    mytest
    Submit Login Form    demo    ${EMPTY}
    Login Error Should Be    password is required

Login With Wrong Password Shows Error
    [Tags]    mytest
    Submit Login Form    demo    wrong123
    Login Error Should Be    Wrong username or password

Login With Correct Password Opens Products
    [Tags]    mytest
    Submit Login Form    demo    Demo123!
    Products Page Should Be Open

User Can Log Out
    [Tags]    mytest
    Submit Login Form    demo    Demo123!
    Products Page Should Be Open
    Log Out
    Login Page Should Be Open