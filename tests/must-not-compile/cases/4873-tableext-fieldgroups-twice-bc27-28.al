// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4297 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at fieldgroups: the compiler ends the object there.
table 51015 "MNC SO4873 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 51016 "MNC SO4873 TE" extends "MNC SO4873 T"
{
    fieldgroups
    {
        addlast(DropDown; Code2) { }
    }
    fieldgroups
    {
        addlast(DropDown; Code2) { }
    }
}
