// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, a protected var section, then actions: AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4796.
table 56432 "MNC SO4216 T"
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

page 56433 "MNC SO4216 P"
{
    PageType = Card;
    SourceTable = "MNC SO4216 T";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
    protected var
        Y: Integer;
    actions
    {
        area(Processing)
        {
        }
    }
}
