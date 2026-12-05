// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, a var section, actions and a property: AL0926 at actions only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54798 "MNC LP4385 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54799 "MNC LP4385 P"
{
    PageType = List;
    SourceTable = "MNC LP4385 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }

    var
        X: Integer;

    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
    Caption = 'Late';
}
