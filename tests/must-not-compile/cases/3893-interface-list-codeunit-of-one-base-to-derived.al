// @expect AL0122 | Cannot implicitly convert type 'Codeunit "MNC Impl"' to 'Interface "MNC IBoth"'
// Interface that extends a list of interfaces (al-runner issue 9865): a codeunit that implements one base assigned to the derived interface.
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC ISecond"
{
}

codeunit 50000 "MNC Impl" implements "MNC IFirst"
{
    procedure First() begin end;
}

codeunit 50001 "MNC T"
{
    procedure P()
    var
        C: Codeunit "MNC Impl";
        B: Interface "MNC IBoth";
    begin
        B := C;
    end;
}
