// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// Each of these codeunits ends with a late property (al-runner issue 10375). Codeunit 1, with a var section, then a procedure, then a property: AL0104 '}' expected and AL0198 at the property's name. Codeunit 2, with a procedure, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
codeunit 59779 "MNC LP4640 C1"
{
    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

codeunit 59780 "MNC LP4640 C2"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    var
        X: Integer;

    Description = 'Late';
}
