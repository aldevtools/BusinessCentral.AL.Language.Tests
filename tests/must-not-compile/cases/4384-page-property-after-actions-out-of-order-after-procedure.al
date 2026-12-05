// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, a procedure, actions and a property: AL0926 at actions only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54796 "MNC LP4384 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54797 "MNC LP4384 P"
{
    PageType = List;
    SourceTable = "MNC LP4384 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
    Caption = 'Late';
}
