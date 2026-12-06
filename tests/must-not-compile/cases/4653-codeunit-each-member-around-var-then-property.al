// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// Each of these codeunits ends with a property (al-runner issue 10375). Codeunit 1, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Codeunit 2, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Codeunit 3, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Codeunit 4, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
codeunit 65061 "MNC LP4653 C1"
{
    trigger OnRun()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

codeunit 65062 "MNC LP4653 C2"
{
    var
        X: Integer;

    trigger OnRun()
    begin
    end;

    Description = 'Late';
}

codeunit 65063 "MNC LP4653 C3"
{
    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

codeunit 65064 "MNC LP4653 C4"
{
    protected var
        X: Integer;

    Description = 'Late';
}
