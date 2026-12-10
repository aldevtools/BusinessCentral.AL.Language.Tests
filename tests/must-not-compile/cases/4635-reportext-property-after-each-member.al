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
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// Each of these report extensions ends with a late property (al-runner issue 10375). Report extension 1, with a property after its request page: AL0104 '}' expected and AL0198 at the property's name. Report extension 2, with a property after its rendering section: AL0104 '}' expected and AL0198 at the property's name. Report extension 3, with a property after its labels section: AL0104 '}' expected and AL0198 at the property's name. Report extension 4, with a property after a trigger: AL0104 '}' expected and AL0198 at the property's name. Report extension 5, with a property after a procedure: AL0104 '}' expected and AL0198 at the property's name. Report extension 6, with a var section, then a procedure, then a property: AL0104 '}' expected and AL0198 at the property's name. Report extension 7, with a procedure, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 59748 "MNC LP4635 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59749 "MNC LP4635 R"
{
    ProcessingOnly = true;
    Extensible = true;

    dataset
    {
        dataitem(Row; "MNC LP4635 T") { }
    }
}

reportextension 59750 "MNC LP4635 RE1" extends "MNC LP4635 R"
{
    requestpage
    {
        layout { }
    }

    Description = 'Late';
}

reportextension 59751 "MNC LP4635 RE2" extends "MNC LP4635 R"
{
    rendering
    {
    }

    Description = 'Late';
}

reportextension 59752 "MNC LP4635 RE3" extends "MNC LP4635 R"
{
    labels
    {
    }

    Description = 'Late';
}

reportextension 59753 "MNC LP4635 RE4" extends "MNC LP4635 R"
{
    trigger OnPreReport()
    begin
    end;

    Description = 'Late';
}

reportextension 59754 "MNC LP4635 RE5" extends "MNC LP4635 R"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

reportextension 59755 "MNC LP4635 RE6" extends "MNC LP4635 R"
{
    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

reportextension 59756 "MNC LP4635 RE7" extends "MNC LP4635 R"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    var
        X: Integer;

    Description = 'Late';
}
