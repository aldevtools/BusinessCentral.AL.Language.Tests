// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension with two actions sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4838.
table 56522 "MNC SO4262 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56523 "MNC SO4262 P"
{
    PageType = List;
    SourceTable = "MNC SO4262 T";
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

pageextension 56524 "MNC SO4262 PE" extends "MNC SO4262 P"
{
    actions
    {
        addlast(Processing)
        {
            action(Go10) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(Go20) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}
