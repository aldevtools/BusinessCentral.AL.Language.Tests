// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table whose keys section comes first, then a property. The claim: the AL0104 '}' expected and AL0198 pair at the property's name survives the recovery from the missing fields section, whose three AL0104 come first, at keys.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54752 "MNC LP4356 T"
{
    keys { key(PK; Id) { Clustered = true; } }

    Caption = 'Late';
    fields { field(1; Id; Integer) { } }
}
