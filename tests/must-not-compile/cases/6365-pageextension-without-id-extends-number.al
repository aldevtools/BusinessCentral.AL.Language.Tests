// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// The number of the target is not the id of the page extension.
page 55702 "MNC TN Page 6365"
{
    layout { area(Content) { } }
}

pageextension "MNC TN Page Ext 6365" extends 55702
{
}
