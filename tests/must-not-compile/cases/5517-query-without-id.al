// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// A query without its object id.
query "MNC No Id Query"
{
    elements { dataitem(Number; Integer) { column(N; Number) { } } }
}
