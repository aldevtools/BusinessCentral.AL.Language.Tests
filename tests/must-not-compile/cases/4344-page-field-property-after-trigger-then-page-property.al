// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page field with a property after its trigger, and a page property after the layout section: AL0104 '}' expected and AL0198 at the property's name, at the field's property only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54728 "MNC LP4344 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54729 "MNC LP4344 P"
{
    PageType = List;
    SourceTable = "MNC LP4344 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id)
                {
                    trigger OnValidate()
                    begin
                    end;

                    ApplicationArea = All;
                }
            }
        }
    }
    Caption = 'Late';
}
