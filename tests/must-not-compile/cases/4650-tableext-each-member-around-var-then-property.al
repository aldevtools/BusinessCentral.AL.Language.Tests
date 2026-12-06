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
// Each of these table extensions ends with a property (al-runner issue 10375). Table extension 1, with its fields section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table extension 2, with its keys section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table extension 3, with its fieldgroups section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table extension 4, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table extension 5, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Table extension 6, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table extension 7, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 65042 "MNC LP4650 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 65043 "MNC LP4650 TE1" extends "MNC LP4650 T"
{
    fields { field(50001; Extra1; Integer) { } }

    var
        X: Integer;

    Description = 'Late';
}

tableextension 65044 "MNC LP4650 TE2" extends "MNC LP4650 T"
{
    fields { field(50001; Extra1; Integer) { } }

    keys { key(Extra1Key; Extra1) { } }

    var
        X: Integer;

    Description = 'Late';
}

tableextension 65045 "MNC LP4650 TE3" extends "MNC LP4650 T"
{
    fieldgroups { addlast(DropDown; Name) { } }

    var
        X: Integer;

    Description = 'Late';
}

tableextension 65046 "MNC LP4650 TE4" extends "MNC LP4650 T"
{
    trigger OnAfterInsert()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

tableextension 65047 "MNC LP4650 TE5" extends "MNC LP4650 T"
{
    var
        X: Integer;

    trigger OnAfterInsert()
    begin
    end;

    Description = 'Late';
}

tableextension 65048 "MNC LP4650 TE6" extends "MNC LP4650 T"
{
    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

tableextension 65049 "MNC LP4650 TE7" extends "MNC LP4650 T"
{
    protected var
        X: Integer;

    Description = 'Late';
}
