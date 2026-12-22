// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4303 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at actions: the compiler ends the object there.
table 51028 "MNC SO4879 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 51029 "MNC SO4879 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Extensible = true;
    DefaultRenderingLayout = Std;

    dataset
    {
        dataitem(Row; "MNC SO4879 T")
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

reportextension 51030 "MNC SO4879 RE" extends "MNC SO4879 R"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(Options1)
                {
                    field(Flag1; ExtFlag) { ApplicationArea = All; }
                }
            }
        }
        actions
        {
            addlast(Processing)
            {
                action(Run2) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        actions
        {
            addlast(Processing)
            {
                action(Run3) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
    }
    var
        ExtFlag: Boolean;
}
