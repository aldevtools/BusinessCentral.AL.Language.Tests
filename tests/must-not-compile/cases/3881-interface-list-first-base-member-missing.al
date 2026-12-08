// @expect AL0582 | 'MNC Impl' does not implement the interface member 'MNC IBoth.First'.
// Interface that extends a list of interfaces (al-runner issue 9865): the same, lacking a member of the first base.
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
    procedure Both();
}

codeunit 50000 "MNC Impl" implements "MNC IBoth"
{
    procedure Second() begin end;
    procedure Both() begin end;
}
