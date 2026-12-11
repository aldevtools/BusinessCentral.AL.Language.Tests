// @expect AL0196 | The call is ambiguous between the method 'First(
// Interface that extends a list of interfaces (al-runner issue 9865): two bases declare `First` with a Code[10] and with a Text parameter. A literal fits both: AL0196. A Code[10] variable picks the Code overload and compiles (IxMultiExtendsOverloads.al).
interface "MNC ICodeA"
{
    procedure First(A: Code[10]): Text;
}

interface "MNC ICodeB"
{
    procedure First(A: Text): Text;
}

interface "MNC ICode" extends "MNC ICodeA", "MNC ICodeB"
{
}

codeunit 50000 "MNC Caller"
{
    procedure Call(X: Interface "MNC ICode"): Text
    begin
        exit(X.First('literal'));
    end;
}
