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
// Case 4978 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the compiler reads rendering as a variable name and the rest of the body as more declarations: AL0104 and AL0107 at each token it cannot read, then AL0198 at the token after the first closing brace it meets, which ends the object. BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the two share.
table 58859 "MNC SO4979 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58860 "MNC SO4979 R"
{
    dataset
    {
        dataitem(D; "MNC SO4979 T")
        {
            column(Id; Id) { }
        }
    }
}

reportextension 58861 "MNC SO4979 X" extends "MNC SO4979 R"
{
    var
        X: Integer;

    rendering
    {
        layout(Lay)
        {
            Type = RDLC;
            LayoutFile = 'x.rdl';
        }
    }
}
