// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose views section comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4801.
table 56444 "MNC SO4221 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56445 "MNC SO4221 P"
{
    PageType = List;
    SourceTable = "MNC SO4221 T";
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

pageextension 56446 "MNC SO4221 PE" extends "MNC SO4221 P"
{
    views
    {
        addlast
        {
            view(Small)
            {
                Caption = 'Small';
                Filters = where(Id = filter(< 10));
            }
        }
    }
    layout
    {
        addlast(Content)
        {
            field(Extra; Rec.Id) { ApplicationArea = All; }
        }
    }
}
