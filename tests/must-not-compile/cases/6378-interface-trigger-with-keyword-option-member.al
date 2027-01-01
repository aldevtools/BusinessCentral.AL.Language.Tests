// @expect AL0105 | Syntax error, identifier expected; 'key' is a keyword
// A trigger of an interface next to an option member named by a keyword in another object: no AL0612.
interface "MNC TN Interface 6378"
{
    trigger Foo()
    begin
    end;
}

codeunit 55709 "MNC TN Codeunit 6378"
{
    var
        O: Option Zero,Key;
}
