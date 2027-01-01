// @until 27
// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// 4260 on BC 27 (AL 16.4): it does not know the analysisviews section and reads it as a property: AL0124 at analysisviews and AL0104 at its { and its }, then AL0198 at the actions after it.
table 52989 "MNC SO4312 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 52990 "MNC SO4312 P"
{
    PageType = List;
    SourceTable = "MNC SO4312 T";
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
