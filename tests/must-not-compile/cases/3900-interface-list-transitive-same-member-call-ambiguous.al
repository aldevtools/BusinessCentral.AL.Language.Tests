// @expect AL0196 | The call is ambiguous between the method 'First(
// Interface that extends a list of interfaces (al-runner issue 9865): the two bases each get a member `First()` from a base of their own. The declaration compiles with no diagnostic; a call of `First()` through the derived interface is ambiguous (AL0196). Calls through the two bases are fine (IxMultiExtendsOverloads.al).
interface "MNC ITopA"
{
    procedure First(): Text;
}

interface "MNC ITopD"
{
    procedure First(): Text;
}

interface "MNC IB" extends "MNC ITopA"
{
}

interface "MNC IC" extends "MNC ITopD"
{
}

interface "MNC IX" extends "MNC IB", "MNC IC"
{
}

codeunit 50000 "MNC Caller"
{
    procedure Call(X: Interface "MNC IX"): Text
    begin
        exit(X.First());
    end;
}
