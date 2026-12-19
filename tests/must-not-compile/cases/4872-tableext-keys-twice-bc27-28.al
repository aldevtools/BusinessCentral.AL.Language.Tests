// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4296 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at keys: the compiler ends the object there.
table 51013 "MNC SO4872 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 51014 "MNC SO4872 TE" extends "MNC SO4872 T"
{
    fields
    {
        field(50001; Extra1; Integer) { }
    }
    keys
    {
        key(ByCode2; Code2) { }
    }
    keys
    {
        key(ByCode3; Code2) { }
    }
}
