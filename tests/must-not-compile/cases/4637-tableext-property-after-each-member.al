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
// Each of these table extensions ends with a late property (al-runner issue 10375). Table extension 1, with a property after its keys section: AL0104 '}' expected and AL0198 at the property's name. Table extension 2, with a property after its fieldgroups section: AL0104 '}' expected and AL0198 at the property's name. Table extension 3, with a property after a trigger: AL0104 '}' expected and AL0198 at the property's name. Table extension 4, with a property after a procedure: AL0104 '}' expected and AL0198 at the property's name. Table extension 5, with a var section, then a procedure, then a property: AL0104 '}' expected and AL0198 at the property's name. Table extension 6, with a procedure, then a var section and a property right after it: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 59761 "MNC LP4637 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 59762 "MNC LP4637 TE1" extends "MNC LP4637 T"
{
    fields { field(50001; Extra1; Integer) { } }

    keys { key(Extra1Key; Extra1) { } }

    Description = 'Late';
}

tableextension 59763 "MNC LP4637 TE2" extends "MNC LP4637 T"
{
    fieldgroups { addlast(DropDown; Name) { } }

    Description = 'Late';
}

tableextension 59764 "MNC LP4637 TE3" extends "MNC LP4637 T"
{
    trigger OnAfterInsert()
    begin
    end;

    Description = 'Late';
}

tableextension 59765 "MNC LP4637 TE4" extends "MNC LP4637 T"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

tableextension 59766 "MNC LP4637 TE5" extends "MNC LP4637 T"
{
    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Description = 'Late';
}

tableextension 59767 "MNC LP4637 TE6" extends "MNC LP4637 T"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;

    var
        X: Integer;

    Description = 'Late';
}
