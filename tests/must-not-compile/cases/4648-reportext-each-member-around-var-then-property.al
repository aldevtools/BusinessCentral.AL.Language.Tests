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
// Each of these report extensions ends with a property (al-runner issue 10375). Report extension 1, with its dataset section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report extension 2, with its requestpage section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report extension 3, with its rendering section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report extension 4, with its labels section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report extension 5, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report extension 6, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Report extension 7, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Report extension 8, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 65026 "MNC LP4648 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 65027 "MNC LP4648 R"
{
    ProcessingOnly = true;
    Extensible = true;

    dataset
    {
        dataitem(Row; "MNC LP4648 T") { }
    }
}

reportextension 65028 "MNC LP4648 RE1" extends "MNC LP4648 R"
{
    dataset
    {
        add(Row)
        {
            column(Name; Name) { }
        }
    }

    var
        X: Integer;

    Description = 'Late';
}

reportextension 65029 "MNC LP4648 RE2" extends "MNC LP4648 R"
{
    requestpage
    {
        layout { }
    }

    var
        X: Integer;

    Description = 'Late';
}

reportextension 65030 "MNC LP4648 RE3" extends "MNC LP4648 R"
{
    rendering
    {
    }

    var
        X: Integer;

    Description = 'Late';
}

reportextension 65031 "MNC LP4648 RE4" extends "MNC LP4648 R"
{
    labels
    {
    }

    var
        X: Integer;

    Description = 'Late';
}

reportextension 65032 "MNC LP4648 RE5" extends "MNC LP4648 R"
{
    trigger OnPreReport()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

reportextension 65033 "MNC LP4648 RE6" extends "MNC LP4648 R"
{
    var
        X: Integer;

    trigger OnPreReport()
    begin
    end;

    Description = 'Late';
}

reportextension 65034 "MNC LP4648 RE7" extends "MNC LP4648 R"
{
    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

reportextension 65035 "MNC LP4648 RE8" extends "MNC LP4648 R"
{
    protected var
        X: Integer;

    Description = 'Late';
}
