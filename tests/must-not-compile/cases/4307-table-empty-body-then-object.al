// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// A table with an empty body and a codeunit after it in the file: the first two AL0104 at the table's closing brace, the third at the codeunit keyword.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 52979 "MNC SO4307 T"
{
}

codeunit 52980 "MNC SO4307 U"
{
}
