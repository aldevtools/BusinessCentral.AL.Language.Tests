// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected.
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0124 | The property 'Code' cannot be used in this context.
// @expect AL0104 | Syntax error, '=' expected
// Class found by the corpus CI of PR 2186 (BC 27.5 and 29.0: AL0104 at the period of a field named No.); al-runner compiled that file.
// A name that is not letters, digits and underscores must be in double quotes: a table key named Primary.Key (a period), unquoted. One object, one fault.
table 55453 "MNC T5453"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys
    {
        key(Primary.Key; Code) { Clustered = true; }
    }
}
