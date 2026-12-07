// @from 29
// @expect AL0926 | The 'analysisviews' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with two analysisviews sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4835; BC 27: case 4311.
table 56515 "MNC SO4259 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56516 "MNC SO4259 P"
{
    PageType = List;
    SourceTable = "MNC SO4259 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    analysisviews
    {
    }
    analysisviews
    {
    }
}
