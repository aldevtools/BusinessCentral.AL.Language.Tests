// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page extension's modify with a property after its trigger: AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54785 "MNC LP4379 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54786 "MNC LP4379 P"
{
    PageType = List;
    SourceTable = "MNC LP4379 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
}

pageextension 54787 "MNC LP4379 PE" extends "MNC LP4379 P"
{
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            begin
            end;

            Visible = false;
        }
    }
}
