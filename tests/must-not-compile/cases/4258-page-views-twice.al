// @expect AL0926 | The 'views' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with two views sections: AL0926 at the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56513 "MNC SO4258 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56514 "MNC SO4258 P"
{
    PageType = List;
    SourceTable = "MNC SO4258 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    views
    {
        view(Big1)
        {
            Caption = 'Big1';
            Filters = where(Id = filter(> 10));
        }
    }
    views
    {
        view(Big2)
        {
            Caption = 'Big2';
            Filters = where(Id = filter(> 10));
        }
    }
}
