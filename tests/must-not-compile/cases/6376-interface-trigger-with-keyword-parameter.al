// @expect AL0105 | Syntax error, identifier expected; 'key' is a keyword
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// A trigger of an interface next to a parameter named by a keyword in another object. The compiler gives AL0612 for the
// trigger only when it finds no syntax error.
interface "MNC TN Interface 6376"
{
    trigger Foo()
    begin
    end;
}

codeunit 55707 "MNC TN Codeunit 6376"
{
    procedure P(Key: Integer)
    begin
    end;
}
