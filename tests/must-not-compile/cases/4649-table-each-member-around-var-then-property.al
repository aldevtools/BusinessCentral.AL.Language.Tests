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
// Each of these tables ends with a property (al-runner issue 10375). Table 1, with its keys section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table 2, with its fieldgroups section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table 3, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table 4, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Table 5, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Table 6, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 65036 "MNC LP4649 T1"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    keys { key(PK; Id) { Clustered = true; } }

    var
        X: Integer;

    Description = 'Late';
}

table 65037 "MNC LP4649 T2"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    keys { key(PK; Id) { Clustered = true; } }

    fieldgroups { fieldgroup(DropDown; Id, Name) { } }

    var
        X: Integer;

    Description = 'Late';
}

table 65038 "MNC LP4649 T3"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    trigger OnInsert()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

table 65039 "MNC LP4649 T4"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    var
        X: Integer;

    trigger OnInsert()
    begin
    end;

    Description = 'Late';
}

table 65040 "MNC LP4649 T5"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

table 65041 "MNC LP4649 T6"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    protected var
        X: Integer;

    Description = 'Late';
}
