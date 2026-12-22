// @until 27
// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// 5016 on BC 27 (AL 16.4), with an analysisview in the analysisviews section: it does not know the section and reads it as a property: AL0124 at analysisviews and AL0104 '=' expected at its {; the property's value runs to the first ;, the next } ends the object, and AL0198 is at the token after it, the section's own }.
table 58928 "MNC SO5014 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58929 "MNC SO5014 P"
{
    PageType = List;
    SourceTable = "MNC SO5014 T";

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
