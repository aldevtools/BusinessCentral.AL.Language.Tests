// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// Found through corpus PR 2186, whose CI reported AL0104 at a table field named No.; al-runner already refuses this position.
// A name that is not letters, digits and underscores must be in double quotes: a local variable named No. (a period), unquoted. One object, one fault.
codeunit 55451 "MNC C5451"
{
    procedure P()
    var
        No.: Integer;
    begin
    end;
}
