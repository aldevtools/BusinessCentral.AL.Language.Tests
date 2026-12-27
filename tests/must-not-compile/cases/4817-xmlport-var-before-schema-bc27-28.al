// @until 28
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4237 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): after var, the compiler reads schema as a variable name: AL0104 twice and AL0107 at its {, then AL0104 and AL0198 at the textelement inside it.
table 50371 "MNC SO4817 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

xmlport 50372 "MNC SO4817 X"
{
    var
        X: Integer;
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC SO4817 T")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }
}
