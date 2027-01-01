// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// An xmlport without its object id.
xmlport "MNC No Id Xmlport"
{
    schema { textelement(Root) { } }
}
