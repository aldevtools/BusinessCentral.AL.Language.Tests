// @from 29
// @expect AL0926 | The 'views' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose analysisviews section comes before its views section: AL0926 at views.
// BC 29's compiler (AL 18.0) gives this; BC 28: case 4843; BC 27: case 4316.
table 56537 "MNC SO4267 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 56538 "MNC SO4267 P"
{
    PageType = List;
    SourceTable = "MNC SO4267 T";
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

pageextension 56539 "MNC SO4267 PE" extends "MNC SO4267 P"
{
    analysisviews
    {
    }
    views
    {
        addlast
        {
            view(Small2)
            {
                Caption = 'Small2';
                Filters = where(Id = filter(< 10));
            }
        }
    }
}
