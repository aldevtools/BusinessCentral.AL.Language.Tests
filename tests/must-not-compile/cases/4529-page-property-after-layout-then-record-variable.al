// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property after its layout, then a var section with a Record variable (al-runner issue 10375): AL0104 '}' expected and AL0198 at the property's name; Record is not an object keyword, so the compiler skips the rest and gives nothing more.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 59745 "MNC LP4529 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59746 "MNC LP4529 P"
{
    PageType = List;
    SourceTable = "MNC LP4529 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }
    Caption = 'Late';

    var
        Row: Record "MNC LP4529 T";
}

codeunit 59747 "MNC LP4529 C"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;
}
