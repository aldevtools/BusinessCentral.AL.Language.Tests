// @until 27
// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// 4204 on BC 27 (AL 16.4): it does not know the analysisviews section and reads it as a property: AL0124 at analysisviews and AL0104 at its { and its }, then AL0198 at the layout after it.
table 56509 "MNC SO4256 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 56510 "MNC SO4256 P"
{
    PageType = List;
    SourceTable = "MNC SO4256 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    analysisviews
    {
    }
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
}
