// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4390 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at requestpage: the compiler ends the object there.
table 51907 "MNC LP4909 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 51908 "MNC LP4909 R"
{
    ProcessingOnly = true;

    rendering
    {
    }
    requestpage
    {
        layout
        {
            area(Content) { }
        }

        SaveValues = true;
    }
    dataset
    {
        dataitem(Row; "MNC LP4909 T") { }
    }
}
