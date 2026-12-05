// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose local procedure comes before its layout section: AL0926 at layout.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56434 "MNC SO4217 T"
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

page 56435 "MNC SO4217 P"
{
    PageType = Card;
    SourceTable = "MNC SO4217 T";
    local procedure Q()
    begin
    end;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}
