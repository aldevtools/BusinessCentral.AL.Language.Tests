// @expect AL0926 | The 'layout' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose actions section comes before its layout section: AL0926 at layout.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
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
