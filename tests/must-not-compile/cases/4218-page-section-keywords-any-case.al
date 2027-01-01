// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// As 4200 with the keywords written Actions and LAYOUT: the order is checked whatever the case, and the text names 'layout'.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4798.
table 56436 "MNC SO4218 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 56437 "MNC SO4218 P"
{
    PageType = Card;
    SourceTable = "MNC SO4218 T";
    Actions
    {
        area(Processing)
        {
        }
    }
    LAYOUT
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}
