// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pagecustomization object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page customization whose analysisviews section comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4850; BC 27: case 4318.
table 56552 "MNC SO4274 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56553 "MNC SO4274 P"
{
    PageType = List;
    SourceTable = "MNC SO4274 T";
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

pagecustomization "MNC SO4274 C" customizes "MNC SO4274 P"
{
    analysisviews
    {
    }
    layout
    {
        modify(Code2) { Visible = false; }
    }
}
