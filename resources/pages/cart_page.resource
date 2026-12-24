*** Settings ***
Documentation    Page object for the cart, checkout and confirmation.

Resource         ../browser.resource


*** Variables ***
${CART_TOTAL}          css:[data-testid="cart-total"]
${CHECKOUT_NAME}       css:[data-testid="name"]
${CHECKOUT_ADDRESS}    css:[data-testid="address"]
${CHECKOUT_ERROR}      css:[data-testid="error"]
${PLACE_ORDER}         css:[data-testid="place-order"]
${CONFIRMATION}        css:[data-testid="confirmation"]
${ORDER_ID}            css:[data-testid="order-id"]
${ORDER_TOTAL}         css:[data-testid="order-total"]


*** Keywords ***
Cart Total Should Be
    [Arguments]    ${total}
    Element Text Should Become    ${CART_TOTAL}    ${total}

Remove Product From Cart Page
    [Arguments]    ${product_id}
    Click Button    css:[data-testid="cart-item-${product_id}"] [data-testid="remove"]
    Wait Until Page Does Not Contain Element    css:[data-testid="cart-item-${product_id}"]

Check Out
    [Arguments]    ${name}    ${address}
    Input Text    ${CHECKOUT_NAME}    ${name}
    Input Text    ${CHECKOUT_ADDRESS}    ${address}
    Click Button    ${PLACE_ORDER}

Checkout Error Should Be
    [Arguments]    ${message}
    Element Text Should Become    ${CHECKOUT_ERROR}    ${message}

Order Should Be Confirmed
    [Documentation]    Checks the amount paid and returns the order number.
    [Arguments]    ${total}
    Wait Until Element Is Visible    ${CONFIRMATION}
    Element Text Should Be    ${ORDER_TOTAL}    ${total}
    ${order_id}=    Get Text    ${ORDER_ID}
    RETURN    ${order_id}
