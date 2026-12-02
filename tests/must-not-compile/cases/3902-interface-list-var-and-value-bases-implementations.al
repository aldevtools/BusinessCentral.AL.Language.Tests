// @expect AL0440 | The Codeunit 'MNC Impl Both' already defines a method called 'First' with the same parameter types in 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0582 | 'MNC Impl Value Only' does not implement the interface member 'MNC IVar.First'.
// @expect AL0582 | 'MNC Impl Var Only' does not implement the interface member 'MNC IVar.First'.
// Interface that extends a list of interfaces (al-runner issue 9865): two bases declare `First` with a `var` and with a non-`var` Integer parameter. The interfaces compile (AL0868 does not fire). No codeunit can implement both: the one member of a signature does not satisfy the other base (AL0582), and a codeunit cannot declare both (AL0440).
interface "MNC IVarA"
{
    procedure First(var A: Integer): Text;
}

interface "MNC IVarB"
{
    procedure First(A: Integer): Text;
}

interface "MNC IVar" extends "MNC IVarA", "MNC IVarB"
{
}

codeunit 50000 "MNC Impl Var Only" implements "MNC IVar"
{
    procedure First(var A: Integer): Text
    begin
        exit('v');
    end;
}

codeunit 50001 "MNC Impl Value Only" implements "MNC IVar"
{
    procedure First(A: Integer): Text
    begin
        exit('v');
    end;
}

codeunit 50002 "MNC Impl Both" implements "MNC IVar"
{
    procedure First(var A: Integer): Text
    begin
        exit('v');
    end;

    procedure First(A: Integer): Text
    begin
        exit('v');
    end;
}
