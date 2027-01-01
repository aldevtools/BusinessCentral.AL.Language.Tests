// @from 29
// @expect AL0926 | The 'views' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose analysisviews section comes before its views section: AL0926 at views.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4783; BC 27: case 4255.
table 56406 "MNC SO4203 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56407 "MNC SO4203 P"
{
    PageType = List;
    SourceTable = "MNC SO4203 T";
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
    analysisviews
    {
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
