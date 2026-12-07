// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report extension with a property after its dataset section: AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 54743 "MNC LP4351 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54744 "MNC LP4351 R"
{
    ProcessingOnly = true;
    Extensible = true;

    dataset
    {
        dataitem(Row; "MNC LP4351 T") { }
    }
}

reportextension 54745 "MNC LP4351 RE" extends "MNC LP4351 R"
{
    dataset
    {
        add(Row) { }
    }

    Caption = 'Late';
}
