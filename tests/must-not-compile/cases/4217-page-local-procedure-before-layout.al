// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose local procedure comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4797.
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
