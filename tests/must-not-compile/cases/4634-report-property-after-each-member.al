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
// Each of these reports ends with a late property (al-runner issue 10375). Report 1, with a property after its request page: AL0104 '}' expected and AL0198 at the property's name. Report 2, with a property after a trigger: AL0104 '}' expected and AL0198 at the property's name. Report 3, with a property after a procedure: AL0104 '}' expected and AL0198 at the property's name. Report 4, with a var section, then a procedure, then a property: AL0104 '}' expected and AL0198 at the property's name. Report 5, with a procedure, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 54834 "MNC LP4634 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54835 "MNC LP4634 R1"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4634 T") { }
    }

    requestpage
    {
        layout { }
    }

    Description = 'Late';
}

report 54836 "MNC LP4634 R2"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4634 T") { }
    }

    trigger OnPreReport()
    begin
    end;

    Description = 'Late';
}

report 54837 "MNC LP4634 R3"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4634 T") { }
    }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

report 54838 "MNC LP4634 R4"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4634 T") { }
    }

    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

report 54839 "MNC LP4634 R5"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4634 T") { }
    }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    var
        X: Integer;

    Description = 'Late';
}
