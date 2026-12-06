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
// Each of these xmlports ends with a property (al-runner issue 10375). Xmlport 1, with its requestpage section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Xmlport 2, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Xmlport 3, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Xmlport 4, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Xmlport 5, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 65050 "MNC LP4651 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 65051 "MNC LP4651 X1"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4651 T") { fieldelement(Id; Row.Id) { } }
        }
    }

    requestpage
    {
        layout { }
    }

    var
        X: Integer;

    Description = 'Late';
}

xmlport 65052 "MNC LP4651 X2"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4651 T") { fieldelement(Id; Row.Id) { } }
        }
    }

    trigger OnPreXmlPort()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

xmlport 65053 "MNC LP4651 X3"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4651 T") { fieldelement(Id; Row.Id) { } }
        }
    }

    var
        X: Integer;

    trigger OnPreXmlPort()
    begin
    end;

    Description = 'Late';
}

xmlport 65054 "MNC LP4651 X4"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4651 T") { fieldelement(Id; Row.Id) { } }
        }
    }

    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

xmlport 65055 "MNC LP4651 X5"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC LP4651 T") { fieldelement(Id; Row.Id) { } }
        }
    }

    protected var
        X: Integer;

    Description = 'Late';
}
