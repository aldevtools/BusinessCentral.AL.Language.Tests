// @until 28
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4972 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the compiler reads dataset as a variable name and the rest of the body as more declarations: AL0104 and AL0107 at each token it cannot read, then AL0198 at the token after the first closing brace it meets, which ends the object. BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the two share.
table 58841 "MNC SO4973 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58842 "MNC SO4973 R"
{
    dataset
    {
        dataitem(D; "MNC SO4973 T")
        {
            column(Id; Id) { }
        }
    }
}

reportextension 58843 "MNC SO4973 X" extends "MNC SO4973 R"
{
    protected var
        X: Integer;

    dataset
    {
        add(D)
        {
            column(Flag; Flag) { }
        }
    }
}
