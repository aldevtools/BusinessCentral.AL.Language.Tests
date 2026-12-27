// @expect AL0104 | Syntax error, ';' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0124 | The property 'Code' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// Found through corpus PR 2186, whose CI reported AL0104 at a table field named No.; al-runner compiles this case.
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
