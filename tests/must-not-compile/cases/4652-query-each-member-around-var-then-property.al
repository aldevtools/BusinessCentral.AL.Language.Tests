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
// Each of these queries ends with a property (al-runner issue 10375). Query 1, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Query 2, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Query 3, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Query 4, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55320 "MNC LP4652 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 55321 "MNC LP4652 Q1"
{
    elements
    {
        dataitem(Row; "MNC LP4652 T") { column(Id; Id) { } }
    }

    trigger OnBeforeOpen()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

query 55322 "MNC LP4652 Q2"
{
    elements
    {
        dataitem(Row; "MNC LP4652 T") { column(Id; Id) { } }
    }

    var
        X: Integer;

    trigger OnBeforeOpen()
    begin
    end;

    Description = 'Late';
}

query 55323 "MNC LP4652 Q3"
{
    elements
    {
        dataitem(Row; "MNC LP4652 T") { column(Id; Id) { } }
    }

    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

query 55324 "MNC LP4652 Q4"
{
    elements
    {
        dataitem(Row; "MNC LP4652 T") { column(Id; Id) { } }
    }

    protected var
        X: Integer;

    Description = 'Late';
}
