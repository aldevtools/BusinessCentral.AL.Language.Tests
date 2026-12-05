// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report's request page with a property after its layout section: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54739 "MNC LP4349 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54740 "MNC LP4349 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4349 T") { }
    }
    requestpage
    {
        layout
        {
            area(Content) { }
        }

        SaveValues = true;
    }
}
