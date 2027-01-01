// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a pagecustomization object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page customization with two actions sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4845.
table 56542 "MNC SO4269 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56543 "MNC SO4269 P"
{
    PageType = List;
    SourceTable = "MNC SO4269 T";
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

pagecustomization "MNC SO4269 C" customizes "MNC SO4269 P"
{
    actions
    {
        modify(Go) { Visible = false; }
    }
    actions
    {
        modify(Go2) { Visible = false; }
    }
}
