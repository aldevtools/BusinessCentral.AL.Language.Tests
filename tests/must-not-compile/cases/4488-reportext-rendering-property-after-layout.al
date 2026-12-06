// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report extension with a property after the layout in its rendering (al-runner issue 10375): the rendering body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
report 55126 "MNC LP4488 Base R"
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
    }

    var
        LimitVar: Integer;
}

reportextension 55127 "MNC LP4488 RE" extends "MNC LP4488 Base R"
{
    rendering
    {
        layout(Lay) { Type = Excel; LayoutFile = 'Lay.xlsx'; }
        Caption = 'Late';
    }
}
