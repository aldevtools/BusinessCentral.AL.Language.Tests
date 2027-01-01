// @expect AL0867 | The method 'Take' is already declared in the interface 'MNC IFirst'
// @expect AL0867 | The method 'Open' is already declared in the interface 'MNC IFirst'
// Interface that extends a list (al-runner issue 10632), in one app: the members are declared again with the parameter's object named by its
// number, or the same page.
table 50100 "MNC Row"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
}

page 50100 "MNC Card"
{
}

interface "MNC IFirst"
{
    procedure Take(P: Record "MNC Row");
    procedure Open(P: Page "MNC Card");
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC ISecond"
{
    procedure Take(P: Record 50100);
    procedure Open(P: Page "MNC Card");
}
