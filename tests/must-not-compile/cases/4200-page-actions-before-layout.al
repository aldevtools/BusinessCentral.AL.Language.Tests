// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose actions section comes before its layout section (al-runner issue 10370): AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4780.
table 56400 "MNC SO4200 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56401 "MNC SO4200 P"
{
    PageType = List;
    SourceTable = "MNC SO4200 T";
    ApplicationArea = All;
    UsageCategory = Lists;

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
}
