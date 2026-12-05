// @until 27
// @expect AL0666 | 'Analysis Views in pages' is not available in runtime version '16.1'. The supported runtime versions are: '17.0' or greater.
// @expect AL0926 | The 'layout' section is not valid here. In a pagecustomization object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// 4274 on BC 27 (runtime 16.1): the analysisviews section, still in order, also gives AL0666 at its keyword; AL0926 at layout as on BC 28 and later.
table 53005 "MNC SO4318 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 53006 "MNC SO4318 P"
{
    PageType = List;
    SourceTable = "MNC SO4318 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Code2; Rec.Code2) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { trigger OnAction() begin end; }
            action(Go2) { trigger OnAction() begin end; }
        }
    }
    views
    {
        view(Big)
        {
            Caption = 'Big';
            Filters = where(Id = filter(> 10));
        }
    }
}

pagecustomization "MNC SO4318 C" customizes "MNC SO4318 P"
{
    analysisviews
    {
    }
    layout
    {
        modify(Code2) { Visible = false; }
    }
}
