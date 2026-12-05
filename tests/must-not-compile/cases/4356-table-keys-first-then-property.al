// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table whose keys section comes first, then a property: the three AL0104 of a missing fields section at keys, then AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54752 "MNC LP4356 T"
{
    keys { key(PK; Id) { Clustered = true; } }

    Caption = 'Late';
    fields { field(1; Id; Integer) { } }
}
