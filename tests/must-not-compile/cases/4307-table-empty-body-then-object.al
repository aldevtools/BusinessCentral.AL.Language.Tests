// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// A table with an empty body and a codeunit after it in the file: the first two AL0104 at the table's closing brace, the third at the codeunit keyword.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 52979 "MNC SO4307 T"
{
}

codeunit 52980 "MNC SO4307 U"
{
}
