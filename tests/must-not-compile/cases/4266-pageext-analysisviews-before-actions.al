// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose analysisviews section comes before its actions section: AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4842; BC 27: case 4315.
table 56534 "MNC SO4266 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56535 "MNC SO4266 P"
{
    PageType = List;
    SourceTable = "MNC SO4266 T";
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

pageextension 56536 "MNC SO4266 PE" extends "MNC SO4266 P"
{
    analysisviews
    {
    }
    actions
    {
        addlast(Processing)
        {
            action(Go20) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}
