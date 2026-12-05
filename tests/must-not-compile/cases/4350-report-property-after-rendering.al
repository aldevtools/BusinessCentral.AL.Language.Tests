// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property after its rendering section: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54741 "MNC LP4350 T"
{
    fields { field(1; Id; Integer) { } }
}

report 54742 "MNC LP4350 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4350 T") { }
    }
    requestpage
    {
        layout { }
        actions { }
    }
    rendering
    {
    }

    Caption = 'Late';
}
