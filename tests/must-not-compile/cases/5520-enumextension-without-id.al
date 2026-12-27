// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// An enum extension without its object id.
enum 57724 "MNC Id Base Enum"
{
    Extensible = true;
    value(0; Zero) { }
}
enumextension "MNC No Id Enum Ext" extends "MNC Id Base Enum"
{
    value(1; One) { }
}
