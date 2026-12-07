// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report extension with a property after the field in its requestpage layout addbefore (al-runner issue 10375): the addbefore body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
report 52710 "MNC LP4576 Base R"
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

reportextension 52711 "MNC LP4576 RE" extends "MNC LP4576 Base R"
{
    requestpage
    {
        layout
        {
            addbefore(Limit)
            {
                field(Extra; ExtraVar) { ApplicationArea = All; }
                Caption = 'Late';
            }
        }
    }

    var
        ExtraVar: Integer;
}
