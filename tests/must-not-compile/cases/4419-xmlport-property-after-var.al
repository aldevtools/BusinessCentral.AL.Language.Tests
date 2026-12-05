// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// An xmlport with a property right after its var section: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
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
