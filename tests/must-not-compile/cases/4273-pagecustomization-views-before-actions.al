// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a pagecustomization object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page customization whose views section comes before its actions section: AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4849.
table 56550 "MNC SO4273 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56551 "MNC SO4273 P"
{
    PageType = List;
    SourceTable = "MNC SO4273 T";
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

pagecustomization "MNC SO4273 C" customizes "MNC SO4273 P"
{
    views
    {
        addlast
        {
            view(Small1)
            {
                Caption = 'Small1';
                Filters = where(Id = filter(< 10));
            }
        }
    }
    actions
    {
        modify(Go2) { Visible = false; }
    }
}
