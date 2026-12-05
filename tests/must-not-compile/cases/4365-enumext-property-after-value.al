// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An enum extension with a property after a value: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
enum 54765 "MNC LP4365 E"
{
    Extensible = true;
    value(0; None) { }
}

enumextension 54766 "MNC LP4365 EE" extends "MNC LP4365 E"
{
    value(50000; Extra) { }

    Caption = 'Late';
}
