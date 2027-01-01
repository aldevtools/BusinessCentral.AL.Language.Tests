// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// An enum without its object id.
enum "MNC No Id Enum"
{
    value(0; Zero) { }
}
