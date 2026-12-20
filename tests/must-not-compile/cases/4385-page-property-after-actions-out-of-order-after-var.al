// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, a var section, actions and a property: AL0926 at actions only.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4904.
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
