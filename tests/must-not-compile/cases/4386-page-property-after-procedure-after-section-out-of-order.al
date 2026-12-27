// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with actions, layout, a procedure and a property: AL0926 at layout only.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4905.
table 54947 "MNC LP4386 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54948 "MNC LP4386 P"
{
    PageType = List;
    SourceTable = "MNC LP4386 T";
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

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Caption = 'Late';
}
