// @expect AL0114 | Syntax error, integer literal expected. Provide a numeric value (e.g., 0, 1, 42).
// @expect AL0104 | Syntax error, ';' expected
// An enum value declared by its quoted name alone.
enum 55703 "MNC TN Enum 6366"
{
    value("A B") { }
}
