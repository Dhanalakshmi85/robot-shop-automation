*** Settings ***
Documentation    Product list, search and sorting.

Resource         ../../resources/api/shop_api.resource

Suite Setup      Connect To Shop API

Test Tags        api    products


*** Test Cases ***
Product List Has The Agreed Format
    [Documentation]    Contract check: the response must match a JSON schema.
    [Tags]    smoke    contract
    ${response}=    GET On Session    shop    /api/products    expected_status=200
    JSON Should Match Schema    ${response.json()}    product_list

Products Can Be Sorted By Price
    [Template]    Prices Should Be Sorted
    price_asc    descending=${False}
    price_desc    descending=${True}

Search Finds Only Matching Products
    ${products}=    Get Products    search=mouse
    Length Should Be    ${products}    1
    Should Be Equal    ${products}[0][name]    Wireless Mouse

Search Without A Match Returns An Empty List
    [Tags]    negative
    ${products}=    Get Products    search=bicycle
    Should Be Empty    ${products}

Unknown Product Returns 404
    [Tags]    negative
    ${response}=    GET On Session    shop    /api/products/9999    expected_status=404
    Error Message Should Be    ${response}    Product not found


*** Keywords ***
Get Products
    [Arguments]    &{params}
    ${response}=    GET On Session    shop    /api/products    params=${params}    expected_status=200
    RETURN    ${response.json()}

Prices Should Be Sorted
    [Arguments]    ${sort}    ${descending}
    ${products}=    Get Products    sort=${sort}
    ${prices}=    Evaluate    [product["price"] for product in $products]
    List Should Be Sorted    ${prices}    descending=${descending}
