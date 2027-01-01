// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4281 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at requestpage: the compiler ends the object there.
table 50695 "MNC SO4857 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 50696 "MNC SO4857 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = Lay1;

    rendering
    {
        layout(Lay1)
        {
            Type = RDLC;
            LayoutFile = 'Lay1.rdl';
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options2)
                {
                    field(Flag2; Flag) { ApplicationArea = All; }
                }
            }
        }
    }
    var
        Flag: Boolean;
}
