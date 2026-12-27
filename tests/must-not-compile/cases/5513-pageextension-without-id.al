// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// A page extension without its object id.
page 57722 "MNC Id Base Page"
{
    PageType = Card;
}
pageextension "MNC No Id Page Ext" extends "MNC Id Base Page"
{
}
