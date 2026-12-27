// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with a procedure, then actions, then layout: AL0926 at both sections.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4792.
table 56424 "MNC SO4212 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56425 "MNC SO4212 P"
{
    PageType = List;
    SourceTable = "MNC SO4212 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    procedure P()
    begin
    end;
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
