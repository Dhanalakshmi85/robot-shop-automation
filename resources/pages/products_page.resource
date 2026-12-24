*** Settings ***
Documentation    Page object for the products page.

Resource         ../browser.resource


*** Variables ***
${PRODUCT_LIST}      css:[data-testid="product-list"]
${PRODUCT_PRICES}    css:[data-testid="product-price"]
${SORT_MENU}         css:[data-testid="sort"]
${CART_COUNT}        css:[data-testid="cart-count"]
${CART_LINK}         css:[data-testid="cart-link"]
${LOGOUT_BUTTON}     css:[data-testid="logout"]


*** Keywords ***
Products Page Should Be Open
    Wait Until Element Is Visible    ${PRODUCT_PRICES}

Add Product From Page
    [Documentation]    Clicks "Add to cart" and waits for the cart number to change.
    [Arguments]    ${product_id}    ${expected_count}
    Click Button    css:[data-testid="product-${product_id}"] [data-testid="add"]
    Element Text Should Become    ${CART_COUNT}    ${expected_count}

Sort Products By
    [Documentation]    ``value`` is price_asc or price_desc.
    [Arguments]    ${value}
    Select From List By Value    ${SORT_MENU}    ${value}
    Wait Until Page Contains Element    css:[data-testid="product-list"][data-sorted="${value}"]

Get Shown Prices
    ${elements}=    Get WebElements    ${PRODUCT_PRICES}
    VAR    @{prices}=    @{EMPTY}
    FOR    ${element}    IN    @{elements}
        ${text}=    Get Text    ${element}
        ${price}=    Price To Number    ${text}
        Append To List    ${prices}    ${price}
    END
    RETURN    ${prices}

Go To Cart
    Click Element    ${CART_LINK}

Log Out
    Click Button    ${LOGOUT_BUTTON}
