// @expect AL0519 | 'Key' is not valid value in this context
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// A trigger of an interface next to a global variable named by a keyword in another object: no AL0612.
interface "MNC TN Interface 6377"
{
    trigger Foo()
    begin
    end;
}

codeunit 55708 "MNC TN Codeunit 6377"
{
    var
        Other: Integer;
        Key: Integer;
}
