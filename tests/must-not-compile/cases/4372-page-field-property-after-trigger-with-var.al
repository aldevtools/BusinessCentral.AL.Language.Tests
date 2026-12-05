// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page field with a property after a trigger that declares a local variable: AL0104 '}' expected and AL0198 at the property's name, not the errors of a property after a var section.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54773 "MNC LP4372 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54774 "MNC LP4372 P"
{
    PageType = List;
    SourceTable = "MNC LP4372 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id)
            {
                ApplicationArea = All;
                trigger OnValidate()
                var
                    X: Integer;
                begin
                end;

                Caption = 'Late';
            }
        }
    }
}
