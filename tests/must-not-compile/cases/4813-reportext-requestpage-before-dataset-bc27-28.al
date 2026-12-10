// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4233 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at dataset: the compiler ends the object there.
table 50360 "MNC SO4813 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 50361 "MNC SO4813 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;
    Extensible = true;

    dataset
    {
        dataitem(Row; "MNC SO4813 T")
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
    var
        Flag: Boolean;
}

reportextension 50362 "MNC SO4813 RE" extends "MNC SO4813 R"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Flag2; Flag2) { ApplicationArea = All; }
            }
        }
    }
    dataset
    {
        add(Row)
        {
            column(Id2; Id) { }
        }
    }
    var
        Flag2: Boolean;
}
