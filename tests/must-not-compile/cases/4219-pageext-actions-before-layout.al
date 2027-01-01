// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose actions section comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4799.
table 56438 "MNC SO4219 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56439 "MNC SO4219 P"
{
    PageType = List;
    SourceTable = "MNC SO4219 T";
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

pageextension 56440 "MNC SO4219 PE" extends "MNC SO4219 P"
{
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
    layout
    {
        addlast(Content)
        {
            field(Extra; Rec.Id) { ApplicationArea = All; }
        }
    }
}
