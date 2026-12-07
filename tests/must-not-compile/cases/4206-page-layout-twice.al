// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with a second layout section after actions: AL0926 at the second layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4786.
table 56412 "MNC SO4206 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56413 "MNC SO4206 P"
{
    PageType = List;
    SourceTable = "MNC SO4206 T";
    ApplicationArea = All;
    UsageCategory = Lists;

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
    layout
    {
        area(Content)
        {
            repeater(Rows2)
            {
                field(Id2; Rec.Id) { }
            }
        }
    }
}
