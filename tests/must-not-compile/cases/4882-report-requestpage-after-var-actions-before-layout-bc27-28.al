// @until 28
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4306 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): after var, the compiler reads requestpage as a variable name: AL0104 twice and AL0107 at its {, then AL0104 and AL0198 at the actions inside it.
table 51035 "MNC SO4882 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 51036 "MNC SO4882 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row1; "MNC SO4882 T")
        {
            column(Id1; Id) { }
        }
    }
    var
        Flag: Boolean;

    requestpage
    {
        actions
        {
            area(Processing)
            {
                action(Run1) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        layout
        {
            area(Content)
            {
                group(Options1)
                {
                    field(Flag1; Flag) { ApplicationArea = All; }
                }
            }
        }
    }
}
