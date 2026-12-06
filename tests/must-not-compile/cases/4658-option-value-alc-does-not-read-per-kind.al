// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Properties set to a value that is none of their values where alc does not read them as properties, in the object kinds but the page (al-runner issue 10375; 4656 holds the page). Codeunit C1 (TestType), table T1 (ObsoleteState), table extension TX1 (AllowInCustomizations), page extension PX1 (ObsoleteState), report R1 (ObsoleteState), xmlport X1 (Encoding) and query Q1 (ReadState) set it to Sideways right after their var section: it is read as a variable declaration and gives AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', then AL0104 ':' expected and AL0107 at its ';', and no AL0169. Codeunit C2 (after a procedure), table T2 (after fields), TX2 (after fields), PX2 (after layout), page customization PC1 (after layout), R2 (after dataset), X2 (after schema), Q2 (after elements), enum E1 (after a value) and interface I1 (after a procedure) set it after a member: AL0104 '}' expected and AL0198 at the property's name only, no AL0169, and none for the skipped key of T2 or value of E1 either. Each of these values set before any member, and the key's and the value's in their own body, gives AL0169 (twelve).
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 59798 "MNC LP4658 T0"
{
    fields
    {
        field(1; F; Integer) { }
    }
}

page 59799 "MNC LP4658 P0"
{
}
codeunit 59800 "MNC LP4658 C1"
{
    var
        X: Integer;

    TestType = Sideways;
}

codeunit 59801 "MNC LP4658 C2"
{
    procedure P()
    begin
    end;

    TestType = Sideways;
}

table 59802 "MNC LP4658 T1"
{
    fields
    {
        field(1; F; Integer) { }
    }

    var
        X: Integer;

    ObsoleteState = Sideways;
}

table 59803 "MNC LP4658 T2"
{
    fields
    {
        field(1; F; Integer) { }
    }

    ObsoleteState = Sideways;

    keys
    {
        key(K; F)
        {
            ObsoleteState = Sideways;
        }
    }
}

tableextension 59804 "MNC LP4658 TX1" extends "MNC LP4658 T0"
{
    var
        X: Integer;

    AllowInCustomizations = Sideways;
}

tableextension 59805 "MNC LP4658 TX2" extends "MNC LP4658 T0"
{
    fields
    {
        field(2; G; Integer) { }
    }

    AllowInCustomizations = Sideways;
}

pageextension 59806 "MNC LP4658 PX1" extends "MNC LP4658 P0"
{
    var
        X: Integer;

    ObsoleteState = Sideways;
}

pageextension 59807 "MNC LP4658 PX2" extends "MNC LP4658 P0"
{
    layout
    {
    }

    ObsoleteState = Sideways;
}

pagecustomization "MNC LP4658 PC1" customizes "MNC LP4658 P0"
{
    layout
    {
    }

    ObsoleteState = Sideways;
}

report 59808 "MNC LP4658 R1"
{
    var
        X: Integer;

    ObsoleteState = Sideways;
}

report 59809 "MNC LP4658 R2"
{
    dataset
    {
        dataitem(D; "MNC LP4658 T0") { }
    }

    ObsoleteState = Sideways;
}

xmlport 59810 "MNC LP4658 X1"
{
    schema
    {
        textelement(Root) { }
    }

    var
        X: Integer;

    Encoding = Sideways;
}

xmlport 59811 "MNC LP4658 X2"
{
    schema
    {
        textelement(Root) { }
    }

    Encoding = Sideways;
}

query 59812 "MNC LP4658 Q1"
{
    elements
    {
        dataitem(D; "MNC LP4658 T0")
        {
            column(F; F) { }
        }
    }

    var
        X: Integer;

    ReadState = Sideways;
}

query 59813 "MNC LP4658 Q2"
{
    elements
    {
        dataitem(D; "MNC LP4658 T0")
        {
            column(F; F) { }
        }
    }

    ReadState = Sideways;
}

enum 59814 "MNC LP4658 E1"
{
    value(0; A) { }

    ObsoleteState = Sideways;

    value(1; B)
    {
        ObsoleteState = Sideways;
    }
}

interface "MNC LP4658 I1"
{
    procedure P();

    ObsoleteState = Sideways;
}