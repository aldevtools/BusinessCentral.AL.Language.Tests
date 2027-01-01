// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose global var section comes before layout and actions: AL0926 at both.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4788.
table 56416 "MNC SO4208 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56417 "MNC SO4208 P"
{
    PageType = List;
    SourceTable = "MNC SO4208 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    var
        X: Integer;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }
}
