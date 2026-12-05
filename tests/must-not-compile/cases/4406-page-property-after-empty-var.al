// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// A page with a property right after a var keyword that declares nothing: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54986 "MNC LP4406 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54987 "MNC LP4406 P"
{
    PageType = List;
    SourceTable = "MNC LP4406 T";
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

    Caption = 'Late';
}
