// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table with a property between its fields and keys sections: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54750 "MNC LP4354 T"
{
    fields { field(1; Id; Integer) { } }

    Caption = 'Late';

    keys { key(PK; Id) { Clustered = true; } }
}
