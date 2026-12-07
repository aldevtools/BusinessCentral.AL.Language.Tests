// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose analysisviews section comes first: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4784; BC 27: case 4256.
table 56408 "MNC SO4204 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56409 "MNC SO4204 P"
{
    PageType = List;
    SourceTable = "MNC SO4204 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    analysisviews
    {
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
