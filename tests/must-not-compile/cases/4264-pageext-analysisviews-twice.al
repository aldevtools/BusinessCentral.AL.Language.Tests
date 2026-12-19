// @from 29
// @expect AL0926 | The 'analysisviews' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension with two analysisviews sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4840; BC 27: case 4313.
table 56528 "MNC SO4264 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56529 "MNC SO4264 P"
{
    PageType = List;
    SourceTable = "MNC SO4264 T";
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

pageextension 56530 "MNC SO4264 PE" extends "MNC SO4264 P"
{
    analysisviews
    {
    }
    analysisviews
    {
    }
}
