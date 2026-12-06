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
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// Each of these reports ends with a property (al-runner issue 10375). Report 1, with its requestpage section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report 2, with its rendering section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report 3, with its labels section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report 4, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report 5, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Report 6, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report 7, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 65018 "MNC LP4647 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 65019 "MNC LP4647 R1"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    requestpage
    {
        layout { }
    }

    var
        X: Integer;

    Description = 'Late';
}

report 65020 "MNC LP4647 R2"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    rendering
    {
    }

    var
        X: Integer;

    Description = 'Late';
}

report 65021 "MNC LP4647 R3"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    labels
    {
    }

    var
        X: Integer;

    Description = 'Late';
}

report 65022 "MNC LP4647 R4"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    trigger OnPreReport()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

report 65023 "MNC LP4647 R5"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    var
        X: Integer;

    trigger OnPreReport()
    begin
    end;

    Description = 'Late';
}

report 65024 "MNC LP4647 R6"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

report 65025 "MNC LP4647 R7"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4647 T") { }
    }

    protected var
        X: Integer;

    Description = 'Late';
}
