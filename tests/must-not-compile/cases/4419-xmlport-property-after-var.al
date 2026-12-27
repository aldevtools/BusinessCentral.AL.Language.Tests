// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// An xmlport with a property right after its var section: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 55012 "MNC LP4419 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 55013 "MNC LP4419 X"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4419 T") { fieldelement(Id; Row.Id) { } }
        }
    }

    var
        X: Integer;

    Caption = 'Late';
}
