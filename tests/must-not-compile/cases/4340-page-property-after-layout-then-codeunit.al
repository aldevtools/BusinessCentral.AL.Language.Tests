// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property after its layout section, and a codeunit after the page: AL0104 '}' expected and AL0198 at the property's name, and nothing at the codeunit.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54720 "MNC LP4340 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54721 "MNC LP4340 P"
{
    PageType = List;
    SourceTable = "MNC LP4340 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }

    Caption = 'Late Caption';
}

codeunit 55014 "MNC LP4340 After"
{
    procedure Answer(): Integer
    begin
        exit(42);
    end;
}
