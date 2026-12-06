// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Properties alc does not read as properties (al-runner issue 10375). Codeunit 1 has Caption, Editable and Permissions = ReadOnlyMode right after its var section, properties a codeunit does not have or a permission that is no table data: each is read as a variable declaration, Caption and Editable give AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', Permissions gives the same three, then AL0104 ':' expected and AL0107 at its ';', and no AL0124 or 'tabledata' expected. Codeunit 2 has Caption after a procedure: AL0104 '}' expected and AL0198 at the property's name only, no AL0124. Codeunit 3 has Permissions = ReadOnlyMode after a procedure: AL0104 '}' expected and AL0198 at the property's name only, no 'tabledata' expected.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
codeunit 59781 "MNC LP4641 C1"
{
    var
        X: Integer;

    Caption = 'Late';
    Editable = false;
    Permissions = ReadOnlyMode;
}

codeunit 59782 "MNC LP4641 C2"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Caption = 'Late';
}

codeunit 59783 "MNC LP4641 C3"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Permissions = ReadOnlyMode;
}
