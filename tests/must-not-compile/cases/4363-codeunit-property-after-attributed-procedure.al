// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A codeunit with a property after a procedure that has an attribute: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
codeunit 54763 "MNC LP4363 C"
{
    [Scope('OnPrem')]
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Subtype = Normal;
}
