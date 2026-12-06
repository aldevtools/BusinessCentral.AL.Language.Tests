// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// A page with a property of a list of names, then a property of a text value right after its var section (al-runner issue 10375): the compiler reads it as a variable declaration, AL0104 ':' expected, AL0107 and AL0104 ';' expected at the first '=', AL0104 ':' expected and AL0107 at its ';', then the three again at the second property's '=': the compiler reads on.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55181 "MNC LP4523 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 55182 "MNC LP4523 P"
{
    PageType = List;
    SourceTable = "MNC LP4523 T";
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

    DataCaptionFields = Id, Name;
    Caption = 'Late';
}
