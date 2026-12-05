// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with actions, layout, a property, a procedure and another property: AL0926 at layout only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54949 "MNC LP4387 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54950 "MNC LP4387 P"
{
    PageType = List;
    SourceTable = "MNC LP4387 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
    Caption = 'Late';

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Editable = false;
}
