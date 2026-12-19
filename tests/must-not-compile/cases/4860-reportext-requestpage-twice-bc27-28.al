// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4284 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at requestpage: the compiler ends the object there.
table 50702 "MNC SO4860 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 50703 "MNC SO4860 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Extensible = true;
    DefaultRenderingLayout = Std;

    dataset
    {
        dataitem(Row; "MNC SO4860 T")
        {
            column(Id; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Flag; Flag) { ApplicationArea = All; }
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    rendering
    {
        layout(Std)
        {
            Type = RDLC;
            LayoutFile = 'Std.rdl';
        }
    }
    labels
    {
        Title = 'Title';
    }
    var
        Flag: Boolean;
}

reportextension 50704 "MNC SO4860 RE" extends "MNC SO4860 R"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Flag1; ExtFlag) { ApplicationArea = All; }
            }
        }
    }
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Flag2; ExtFlag) { ApplicationArea = All; }
            }
        }
    }
    var
        ExtFlag: Boolean;
}
