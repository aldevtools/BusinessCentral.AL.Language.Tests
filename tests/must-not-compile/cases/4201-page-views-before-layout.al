// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose views section comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4781.
table 56402 "MNC SO4201 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56403 "MNC SO4201 P"
{
    PageType = List;
    SourceTable = "MNC SO4201 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    views
    {
        view(Big)
        {
            Caption = 'Big';
            Filters = where(Id = filter(> 10));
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
