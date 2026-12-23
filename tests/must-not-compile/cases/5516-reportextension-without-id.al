// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// A report extension without its object id.
report 57723 "MNC Id Base Report"
{
    dataset { dataitem(Number; Integer) { } }
}
reportextension "MNC No Id Report Ext" extends "MNC Id Base Report"
{
}
