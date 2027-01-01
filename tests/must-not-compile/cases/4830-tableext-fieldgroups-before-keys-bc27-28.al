// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4252 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at keys: the compiler ends the object there.
table 50389 "MNC SO4830 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 50390 "MNC SO4830 TE" extends "MNC SO4830 T"
{
    fields
    {
        field(54231; Extra; Integer) { }
    }
    fieldgroups
    {
        addlast(DropDown; Extra) { }
    }
    keys
    {
        key(ByExtra; Extra) { }
    }
}
