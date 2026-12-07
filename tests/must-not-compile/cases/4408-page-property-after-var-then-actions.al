// @from 29
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0926 | The 'actions' section is not valid here. In a page object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page with layout, a var section, a property and actions: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', then AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4915.
table 54990 "MNC LP4408 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54991 "MNC LP4408 P"
{
    PageType = List;
    SourceTable = "MNC LP4408 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }

    var
        X: Integer;

    Caption = 'Late';
    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}
