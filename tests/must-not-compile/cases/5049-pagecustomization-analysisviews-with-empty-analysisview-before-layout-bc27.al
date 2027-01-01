// @until 27
// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page customization whose analysisviews section holds an analysisview with an empty body, before its layout section, on BC 27 (AL 16.4; al-runner issue 10466): it does not know the section and reads it as a property: AL0124 at analysisviews and AL0104 '=' expected at its {; the property's value runs to the first }, the analysisview's own, AL0104 ';' expected there, that } ends the object, and AL0198 is at the token after it, the section's own }.
table 59216 "MNC SO5049 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59217 "MNC SO5049 P"
{
    PageType = List;
    SourceTable = "MNC SO5049 T";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
        }
    }
}

pagecustomization "MNC SO5049 C" customizes "MNC SO5049 P"
{
    analysisviews
    {
        analysisview(V)
        {
        }
    }
    layout
    {
        modify(Id) { Visible = false; }
    }
}
