// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// A page with a property of a text value, then a property of a name value right after its var section (al-runner issue 10375): the compiler reads it as a variable declaration, AL0104 ':' expected, AL0107 and AL0104 ';' expected at the first '=', then the three at the second '=' and AL0104 ':' expected and AL0107 at its ';'.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 59737 "MNC LP4526 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59738 "MNC LP4526 P"
{
    PageType = List;
    SourceTable = "MNC LP4526 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }

    var
        ReadOnlyMode: Boolean;

    Caption = 'Late';
    Editable = ReadOnlyMode;
}
