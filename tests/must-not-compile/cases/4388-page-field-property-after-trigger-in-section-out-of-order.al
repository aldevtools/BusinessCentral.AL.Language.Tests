// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with actions before layout, a field of the layout with a property after its trigger: AL0926 at layout only; the field's property is not flagged.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4907.
table 54951 "MNC LP4388 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54952 "MNC LP4388 P"
{
    PageType = List;
    SourceTable = "MNC LP4388 T";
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
            repeater(Rows)
            {
                field(Id; Rec.Id)
                {
                    trigger OnValidate()
                    begin
                    end;

                    ApplicationArea = All;
                }
            }
        }
    }
}
