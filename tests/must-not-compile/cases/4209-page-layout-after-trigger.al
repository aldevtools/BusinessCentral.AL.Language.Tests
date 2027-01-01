// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose OnOpenPage trigger comes before its layout and actions sections: AL0926 at both.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4789.
table 56418 "MNC SO4209 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56419 "MNC SO4209 P"
{
    PageType = List;
    SourceTable = "MNC SO4209 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    trigger OnOpenPage()
    begin
    end;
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
