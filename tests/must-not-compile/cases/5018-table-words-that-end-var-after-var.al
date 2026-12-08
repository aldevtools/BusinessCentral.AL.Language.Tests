// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Nine tables whose fieldgroups section comes right after their var section, each holding a declaration and then one word that ends the var section (al-runner issue 10466): actions, begin, chartpart, cuegroup, fieldattribute, fieldelement, tableelement, textattribute and textelement. In each AL0519 at fieldgroups, AL0104 ':' expected and AL0107 at the ; of the declaration, then AL0104 and AL0198 at the word, and the object ends.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 58935 "MNC SO5018 T0"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        actions
    }
}

table 58936 "MNC SO5018 T1"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        begin
    }
}

table 58937 "MNC SO5018 T2"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        chartpart
    }
}

table 58938 "MNC SO5018 T3"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        cuegroup
    }
}

table 58939 "MNC SO5018 T4"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        fieldattribute
    }
}

table 58940 "MNC SO5018 T5"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        fieldelement
    }
}

table 58941 "MNC SO5018 T6"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        tableelement
    }
}

table 58942 "MNC SO5018 T7"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        textattribute
    }
}

table 58943 "MNC SO5018 T8"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        textelement
    }
}
