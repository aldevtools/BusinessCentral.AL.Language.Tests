// @until 28
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 5004 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the compiler reads schema as a variable name and the rest of the body as more declarations: AL0104 and AL0107 at each token it cannot read, up to textelement, which ends the var section: AL0104 and AL0198 there, and the object ends. BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the two share.
table 58910 "MNC SO5005 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 58911 "MNC SO5005 X"
{
    protected var
        X: Integer;

    schema
    {
        textelement(Root)
        {
        }
    }
}
