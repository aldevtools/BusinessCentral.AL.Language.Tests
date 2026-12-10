// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report extension with a property first in its requestpage actions addfirst (al-runner issue 10375): as under the request page's layout (4575), the addfirst body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
report 52893 "MNC LP4607 Base R"
{
    ProcessingOnly = true;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    dataset
    {
        dataitem(Num; Integer)
        {
            column(Number; Number) { }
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
                    field(Limit; LimitVar) { ApplicationArea = All; }
                }
            }
        }
        actions
        {
            area(Processing)
            {
                action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
    }

    var
        LimitVar: Integer;
}

reportextension 52894 "MNC LP4607 RE" extends "MNC LP4607 Base R"
{
    requestpage
    {
        actions
        {
            addfirst(Processing)
            {
                Caption = 'Late';
                action(Go2) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
    }
}
