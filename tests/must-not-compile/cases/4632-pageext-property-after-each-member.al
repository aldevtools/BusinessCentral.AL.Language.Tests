// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// Each of these page extensions ends with a late property (al-runner issue 10375). Page extension 1, with a property after its actions section: AL0104 '}' expected and AL0198 at the property's name. Page extension 2, with a property after its views section: AL0104 '}' expected and AL0198 at the property's name. Page extension 3, with a property after a trigger: AL0104 '}' expected and AL0198 at the property's name. Page extension 4, with a property after a procedure: AL0104 '}' expected and AL0198 at the property's name. Page extension 5, with a var section, then a procedure, then a property: AL0104 '}' expected and AL0198 at the property's name. Page extension 6, with a procedure, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 54824 "MNC LP4632 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54825 "MNC LP4632 P"
{
    PageType = List;
    SourceTable = "MNC LP4632 T";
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

pageextension 54826 "MNC LP4632 PE1" extends "MNC LP4632 P"
{
    actions
    {
        addlast(Processing)
        {
            action(More)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    Description = 'Late';
}

pageextension 54827 "MNC LP4632 PE2" extends "MNC LP4632 P"
{
    views
    {
        addlast
        {
            view(Mine) { }
        }
    }

    Description = 'Late';
}

pageextension 54828 "MNC LP4632 PE3" extends "MNC LP4632 P"
{
    trigger OnOpenPage()
    begin
    end;

    Description = 'Late';
}

pageextension 54829 "MNC LP4632 PE4" extends "MNC LP4632 P"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

pageextension 54830 "MNC LP4632 PE5" extends "MNC LP4632 P"
{
    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

pageextension 54831 "MNC LP4632 PE6" extends "MNC LP4632 P"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    var
        X: Integer;

    Description = 'Late';
}
