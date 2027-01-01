// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// A page with a property of a text value, then a property of a name value right after its var section (al-runner issue 10375): the compiler reads it as a variable declaration, AL0104 ':' expected, AL0107 and AL0104 ';' expected at the first '=', then the three at the second '=' and AL0104 ':' expected and AL0107 at its ';'.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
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
