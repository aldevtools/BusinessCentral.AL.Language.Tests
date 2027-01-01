// @expect AL0867 | The method 'Take' is already declared in the interface 'MNC IFirst'
// Interface that extends a list (al-runner issue 10632), in one app: the member is declared again with the parameter's object named by its
// number.
table 50100 "MNC Row"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
}

interface "MNC IFirst"
{
    procedure Take(P: Record "MNC Row");
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC ISecond"
{
    procedure Take(P: Record 50100);
}
