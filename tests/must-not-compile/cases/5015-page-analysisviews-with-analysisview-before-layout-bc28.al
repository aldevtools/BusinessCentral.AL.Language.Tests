// @from 28
// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// 5016 on BC 28 (AL 17.0): the analysisviews section is the first section, so layout after it is out of its place: AL0104 and AL0198 at layout, and the object ends, as 4784 gives with the section empty.
table 58930 "MNC SO5015 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58931 "MNC SO5015 P"
{
    PageType = List;
    SourceTable = "MNC SO5015 T";

    analysisviews
    {
        analysisview(V)
        {
            Caption = 'V';
        }
    }
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
        }
    }
}
