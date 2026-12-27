// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4282 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at dataset: the compiler ends the object there.
table 50697 "MNC SO4858 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 50698 "MNC SO4858 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    labels
    {
        Title1 = 'Title';
    }
    dataset
    {
        dataitem(Row2; "MNC SO4858 T")
        {
            column(Id2; Id) { }
        }
    }
}
