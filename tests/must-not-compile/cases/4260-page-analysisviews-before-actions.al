// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page whose analysisviews section comes before its actions section: AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4836; BC 27: case 4312.
table 56517 "MNC SO4260 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56518 "MNC SO4260 P"
{
    PageType = List;
    SourceTable = "MNC SO4260 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    analysisviews
    {
    }
    actions
    {
        area(Processing)
        {
            action(Go2) { trigger OnAction() begin end; }
        }
    }
}
