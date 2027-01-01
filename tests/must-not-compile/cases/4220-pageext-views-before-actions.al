// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose views section comes before its actions section: AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4800.
table 56441 "MNC SO4220 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56442 "MNC SO4220 P"
{
    PageType = List;
    SourceTable = "MNC SO4220 T";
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

pageextension 56443 "MNC SO4220 PE" extends "MNC SO4220 P"
{
    layout
    {
        addlast(Content)
        {
            field(Extra; Rec.Id) { ApplicationArea = All; }
        }
    }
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
    actions
    {
        addlast(Processing)
        {
            action(Go2)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
        }
    }
}
