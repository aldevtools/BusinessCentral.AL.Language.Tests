// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport table element with AutoCalcField, a property of report and query columns, after its field element (al-runner issue 10375): AL0104 '}' expected and AL0198 at the property's name only, no AL0124.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55329 "MNC LP4654 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 55330 "MNC LP4654 X"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4654 T")
            {
                fieldelement(Id; Row.Id) { }
                AutoCalcField = true;
            }
        }
    }
}
