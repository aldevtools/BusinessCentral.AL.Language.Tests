// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with two layout sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4833.
table 56511 "MNC SO4257 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56512 "MNC SO4257 P"
{
    PageType = List;
    SourceTable = "MNC SO4257 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows1)
            {
                field(Id1; Rec.Id) { }
            }
        }
    }
    layout
    {
        area(Content)
        {
            repeater(Rows2)
            {
                field(Id2; Rec.Id) { }
            }
        }
    }
}
