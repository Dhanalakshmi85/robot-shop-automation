*** Settings ***
Documentation    Page object for the login page.

Resource         ../browser.resource


*** Variables ***
${LOGIN_USERNAME}    css:[data-testid="username"]
${LOGIN_PASSWORD}    css:[data-testid="password"]
${LOGIN_BUTTON}      css:[data-testid="login"]
${LOGIN_ERROR}       css:[data-testid="error"]


*** Keywords ***
Submit Login Form
    [Arguments]    ${username}    ${password}=${DEFAULT_PASSWORD}
    Wait Until Element Is Visible    ${LOGIN_USERNAME}
    Input Text    ${LOGIN_USERNAME}    ${username}
    Input Password    ${LOGIN_PASSWORD}    ${password}
    Click Button    ${LOGIN_BUTTON}

Login Error Should Be
    [Arguments]    ${message}
    Element Text Should Become    ${LOGIN_ERROR}    ${message}

Login Page Should Be Open
    Wait Until Element Is Visible    ${LOGIN_BUTTON}
