// @from 29
// @expect AL0926 | The 'views' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout and actions, then a var section, then views: AL0926 at views.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4791.
table 56422 "MNC SO4211 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56423 "MNC SO4211 P"
{
    PageType = List;
    SourceTable = "MNC SO4211 T";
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
    var
        X: Integer;
    views
    {
        view(Big)
        {
            Caption = 'Big';
            Filters = where(Id = filter(> 10));
        }
    }
}
