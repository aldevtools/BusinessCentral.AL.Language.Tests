// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table with a property after the key in its keys (al-runner issue 10375): the keys body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55130 "MNC LP4490 T2"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys
    {
        key(PK; Id) { Clustered = true; }
        Caption = 'Late';
    }
}
