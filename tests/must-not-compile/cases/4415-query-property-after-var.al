// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// A query with a property right after its var section: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55002 "MNC LP4415 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 55003 "MNC LP4415 Q"
{
    elements
    {
        dataitem(Row; "MNC LP4415 T") { column(Id; Id) { } }
    }

    var
        X: Integer;

    Caption = 'Late';
}
