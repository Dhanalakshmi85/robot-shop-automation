*** Settings ***
Documentation    Opens and closes the browser. All page objects use this file.

Library          SeleniumLibrary    timeout=${TIMEOUT}    screenshot_root_directory=EMBED
Resource         common.resource


*** Keywords ***
Open Shop
    [Documentation]    Opens the login page in a fresh browser. Use as Test Setup.
    ${options}=    Get Browser Options
    Open Browser    ${BASE_URL}    ${BROWSER}    options=${options}
    Set Window Size    1280    900

Get Browser Options
    IF    not ${HEADLESS}    RETURN    ${NONE}
    IF    'chrome' in $BROWSER or 'edge' in $BROWSER
        RETURN    add_argument("--headless=new")
    END
    RETURN    add_argument("-headless")

Element Text Should Become
    [Documentation]    Waits until the element shows exactly this text.
    [Arguments]    ${locator}    ${text}
    Wait Until Keyword Succeeds    ${TIMEOUT}    200ms    Element Text Should Be    ${locator}    ${text}
