// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property after its layout section, then a var section and a procedure: AL0104 '}' expected and AL0198 at the property's name only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54718 "MNC LP4339 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54719 "MNC LP4339 P"
{
    PageType = List;
    SourceTable = "MNC LP4339 T";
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

    var
        X: Integer;

    procedure Answer(): Integer
    begin
        exit(X);
    end;
}
