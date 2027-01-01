// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4228 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at dataset: the compiler ends the object there.
table 50350 "MNC SO4808 T"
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

report 50351 "MNC SO4808 R"
{
    ProcessingOnly = true;
    Extensible = true;
    procedure P()
    begin
    end;
    dataset
    {
        dataitem(Row; "MNC SO4808 T")
        {
            column(Id; Id) { }
        }
    }
}
