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
// Each of these page extensions ends with a property (al-runner issue 10375). Page extension 1, with its layout section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Page extension 2, with its actions section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Page extension 3, with its views section, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Page extension 4, with a trigger, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Page extension 5, with a var section, then a trigger, then a property: AL0104 '}' expected and AL0198 at the property's name. Page extension 6, with two var sections and a property right after the second: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Page extension 7, with a protected var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 65009 "MNC LP4646 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 65010 "MNC LP4646 P"
{
    PageType = List;
    SourceTable = "MNC LP4646 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }

    views
    {
        view(All) { }
    }
}

pageextension 65011 "MNC LP4646 PE1" extends "MNC LP4646 P"
{
    layout
    {
        addlast(Content)
        {
            field(Name; Rec.Name) { }
        }
    }

    var
        X: Integer;

    Description = 'Late';
}

pageextension 65012 "MNC LP4646 PE2" extends "MNC LP4646 P"
{
    actions
    {
        addlast(Processing)
        {
            action(More)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        X: Integer;

    Description = 'Late';
}

pageextension 65013 "MNC LP4646 PE3" extends "MNC LP4646 P"
{
    views
    {
        addlast
        {
            view(Mine) { }
        }
    }

    var
        X: Integer;

    Description = 'Late';
}

pageextension 65014 "MNC LP4646 PE4" extends "MNC LP4646 P"
{
    trigger OnOpenPage()
    begin
    end;

    var
        X: Integer;

    Description = 'Late';
}

pageextension 65015 "MNC LP4646 PE5" extends "MNC LP4646 P"
{
    var
        X: Integer;

    trigger OnOpenPage()
    begin
    end;

    Description = 'Late';
}

pageextension 65016 "MNC LP4646 PE6" extends "MNC LP4646 P"
{
    var
        X: Integer;

    var
        Y: Integer;

    Description = 'Late';
}

pageextension 65017 "MNC LP4646 PE7" extends "MNC LP4646 P"
{
    protected var
        X: Integer;

    Description = 'Late';
}
