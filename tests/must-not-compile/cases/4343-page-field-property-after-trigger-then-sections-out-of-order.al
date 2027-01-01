// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page field with a property after its trigger, and views before actions after the layout section: AL0104 '}' expected and AL0198 at the property's name; the sections after it are not read, so no AL0926.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 54726 "MNC LP4343 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54727 "MNC LP4343 P"
{
    PageType = List;
    SourceTable = "MNC LP4343 T";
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
    views
    {
        view(First) { Caption = 'First'; }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}
