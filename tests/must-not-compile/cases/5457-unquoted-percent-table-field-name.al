// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0183 | Unexpected character '%'
// @expect AL0198 | Expected one of the application object keywords
// Found through corpus PR 2186, whose CI reported AL0104 at a table field named No.; al-runner compiles this case.
// A name that is not letters, digits and underscores must be in double quotes: a table field named Qty% (a percent sign), unquoted. One object, one fault.
table 55457 "MNC T5457"
{
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Qty%; Decimal) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}
