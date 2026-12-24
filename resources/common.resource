*** Settings ***
Documentation    Settings and libraries shared by all tests.

Library          Collections
Library          String
Variables        ../variables/config.py
Library          ../libraries/ShopLibrary.py    ${DB_PATH}    ${SCHEMA_DIR}
