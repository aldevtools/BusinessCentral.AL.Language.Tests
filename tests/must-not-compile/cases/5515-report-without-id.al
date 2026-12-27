// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// A report without its object id.
report "MNC No Id Report"
{
    dataset { dataitem(Number; Integer) { } }
}
