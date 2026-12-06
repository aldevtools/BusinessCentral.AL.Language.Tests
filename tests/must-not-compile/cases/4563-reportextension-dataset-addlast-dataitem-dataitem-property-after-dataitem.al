// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report extension with a property after the dataitem in its dataset addlast dataitem dataitem (al-runner issue 10375): a property after a member ends the object for the compiler, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
report 52317 "MNC LP4563 Base R"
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

reportextension 52318 "MNC LP4563 RE" extends "MNC LP4563 Base R"
{
    dataset
    {
        addlast(Num)
        {
            dataitem(Extra; Integer)
            {
                dataitem(Inner; Integer) { }
                MaxIteration = 3;
            }
        }
    }
}
