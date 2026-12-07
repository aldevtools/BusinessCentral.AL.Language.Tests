// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// A table with a property right after its var section: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 54999 "MNC LP4413 T"
{
    fields { field(1; Id; Integer) { } }

    var
        X: Integer;

    Caption = 'Late';
}
