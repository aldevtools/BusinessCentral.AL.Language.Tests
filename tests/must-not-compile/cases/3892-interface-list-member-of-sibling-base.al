// @expect AL0132 | 'Interface "MNC IFirst"' does not contain a definition for 'Second'
// Interface that extends a list of interfaces (al-runner issue 9865): a member of the second base called on a variable of the first base.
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
    begin
        F.Second();
    end;
}
