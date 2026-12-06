// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// A page with a property of the name integer (Editable = integer) right after its var section (al-runner issue 10375): a type keyword reads as a name here, so the compiler reads the property as a variable declaration and gives AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', then AL0104 ':' expected and AL0107 at its ';', as for any name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 52750 "MNC LP4601 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 52751 "MNC LP4601 P"
{
    PageType = List;
    SourceTable = "MNC LP4601 T";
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

    Editable = integer;
}
