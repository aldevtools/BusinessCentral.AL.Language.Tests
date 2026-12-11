// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose procedure comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4802.
table 56447 "MNC SO4222 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56448 "MNC SO4222 P"
{
    PageType = List;
    SourceTable = "MNC SO4222 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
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

pageextension 56449 "MNC SO4222 PE" extends "MNC SO4222 P"
{
    procedure P()
    begin
    end;
    layout
    {
        addlast(Content)
        {
            field(Extra; Rec.Id) { ApplicationArea = All; }
        }
    }
}
