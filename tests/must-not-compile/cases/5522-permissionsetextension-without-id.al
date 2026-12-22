// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// A permission set extension without its object id.
permissionset 57725 "MNC Id Base PS"
{
    Assignable = true;
}
permissionsetextension "MNC No Id PS Ext" extends "MNC Id Base PS"
{
}
