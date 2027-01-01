// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4254 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at fields: the compiler ends the object there.
table 50393 "MNC SO4832 T"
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

tableextension 50394 "MNC SO4832 TE" extends "MNC SO4832 T"
{
    fields
    {
        field(54261; Extra; Integer) { }
    }
    fields
    {
        field(54262; Extra2; Integer) { }
    }
}
