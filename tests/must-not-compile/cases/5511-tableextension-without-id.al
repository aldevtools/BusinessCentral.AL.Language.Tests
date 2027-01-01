// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// A table extension without its object id.
table 57720 "MNC Id Base Table"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
tableextension "MNC No Id Table Ext" extends "MNC Id Base Table"
{
    fields { field(57721; Extra; Integer) { } }
}
