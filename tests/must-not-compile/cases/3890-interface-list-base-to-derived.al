// @expect AL0122 | Cannot implicitly convert type 'Interface "MNC IFirst"' to 'Interface "MNC IBoth"'
// Interface that extends a list of interfaces (al-runner issue 9865): a base interface variable assigned to the derived interface (no implicit downcast).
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

codeunit 50000 "MNC T"
{
    procedure P()
    var
        F: Interface "MNC IFirst";
        B: Interface "MNC IBoth";
    begin
        B := F;
    end;
}
