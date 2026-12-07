// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// A page with a property of a list of names with not in the middle (DataCaptionFields = Id, not, Name) right after its var section (al-runner issue 10375): a word of a type reads as a name here, in any place of a list, so the compiler reads the property as a variable declaration and gives AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', then AL0104 ':' expected and AL0107 at its ';', as for any name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 52913 "MNC LP4618 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 52914 "MNC LP4618 P"
{
    PageType = List;
    SourceTable = "MNC LP4618 T";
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

    DataCaptionFields = Id, not, Name;
}
