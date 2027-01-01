// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// An enum value with an empty place for its number: one error only.
enum 55704 "MNC TN Enum 6367"
{
    value(; One) { }
}
