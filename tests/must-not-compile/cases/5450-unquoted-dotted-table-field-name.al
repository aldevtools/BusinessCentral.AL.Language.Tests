// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected.
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// Class found by the corpus CI of PR 2186 (BC 27.5 and 29.0: AL0104 at the period of a field named No.); al-runner compiled that file.
// A name that is not letters, digits and underscores must be in double quotes: a table field named No. (a period), unquoted. One object, one fault.
table 55450 "MNC T5450"
{
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; No.; Integer) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}
