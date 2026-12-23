// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension with two layout sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4837.
table 56519 "MNC SO4261 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56520 "MNC SO4261 P"
{
    PageType = List;
    SourceTable = "MNC SO4261 T";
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

pageextension 56521 "MNC SO4261 PE" extends "MNC SO4261 P"
{
    layout
    {
        addlast(Content)
        {
            field(Extra1; Rec.Id) { ApplicationArea = All; }
        }
    }
    layout
    {
        addlast(Content)
        {
            field(Extra2; Rec.Id) { ApplicationArea = All; }
        }
    }
}
