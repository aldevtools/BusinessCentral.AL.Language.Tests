// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pagecustomization object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page customization whose actions section comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4803.
table 56450 "MNC SO4223 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56451 "MNC SO4223 P"
{
    PageType = List;
    SourceTable = "MNC SO4223 T";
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
    views
    {
        view(Big)
        {
            Caption = 'Big';
            Filters = where(Id = filter(> 10));
        }
    }
}

pagecustomization "MNC SO4223 C" customizes "MNC SO4223 P"
{
    actions
    {
        modify(Go) { Visible = false; }
    }
    layout
    {
        modify(Id) { Visible = false; }
    }
}
