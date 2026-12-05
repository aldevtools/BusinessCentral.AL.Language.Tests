// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, a protected var section, then actions: AL0926 at actions.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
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
