// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// Each of these queries ends with a late property (al-runner issue 10375). Query 1, with a property after a trigger: AL0104 '}' expected and AL0198 at the property's name. Query 2, with a property after a procedure: AL0104 '}' expected and AL0198 at the property's name. Query 3, with a var section, then a procedure, then a property: AL0104 '}' expected and AL0198 at the property's name. Query 4, with a procedure, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 59774 "MNC LP4639 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 59775 "MNC LP4639 Q1"
{
    elements
    {
        dataitem(Row; "MNC LP4639 T") { column(Id; Id) { } }
    }

    trigger OnBeforeOpen()
    begin
    end;

    Description = 'Late';
}

query 59776 "MNC LP4639 Q2"
{
    elements
    {
        dataitem(Row; "MNC LP4639 T") { column(Id; Id) { } }
    }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

query 59777 "MNC LP4639 Q3"
{
    elements
    {
        dataitem(Row; "MNC LP4639 T") { column(Id; Id) { } }
    }

    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

query 59778 "MNC LP4639 Q4"
{
    elements
    {
        dataitem(Row; "MNC LP4639 T") { column(Id; Id) { } }
    }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    var
        X: Integer;

    Description = 'Late';
}
