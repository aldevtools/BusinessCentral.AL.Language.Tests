// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report data item with a property after its column: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54777 "MNC LP4375 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54778 "MNC LP4375 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4375 T")
        {
            column(Id; Id) { }
            DataItemTableView = sorting(Id);
        }
    }
}
