// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with actions before layout, an area of the layout with a property after its field: AL0926 at layout only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54953 "MNC LP4389 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54954 "MNC LP4389 P"
{
    PageType = List;
    SourceTable = "MNC LP4389 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            Caption = 'Late';
        }
    }
}
