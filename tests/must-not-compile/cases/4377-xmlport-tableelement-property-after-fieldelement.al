// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport table element with a property after its field element: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54781 "MNC LP4377 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 54782 "MNC LP4377 X"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4377 T")
            {
                fieldelement(Id; Row.Id) { }
                MinOccurs = Zero;
            }
        }
    }
}
