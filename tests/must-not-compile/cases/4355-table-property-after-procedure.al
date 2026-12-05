// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table with a property after a procedure: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54751 "MNC LP4355 T"
{
    fields { field(1; Id; Integer) { } }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Caption = 'Late';
}
