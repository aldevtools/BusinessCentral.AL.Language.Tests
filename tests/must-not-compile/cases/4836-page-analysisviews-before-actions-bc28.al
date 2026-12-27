// @from 28
// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4260 on BC 28 (AL 17.0 on BC 28): AL0104 and AL0198 at actions: the compiler ends the object there.
table 50401 "MNC SO4836 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 50402 "MNC SO4836 P"
{
    PageType = List;
    SourceTable = "MNC SO4836 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    analysisviews
    {
    }
    actions
    {
        area(Processing)
        {
            action(Go2) { trigger OnAction() begin end; }
        }
    }
}
