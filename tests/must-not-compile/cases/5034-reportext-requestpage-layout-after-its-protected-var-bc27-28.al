// @until 28
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 5033 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the compiler reads layout as a variable name and the rest of the request page as more declarations: AL0104 and AL0107 at each token it cannot read; the first closing brace it meets ends the request page, the next one the report extension, and AL0198 is at the token after that. BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the two share.
table 59177 "MNC SO5034 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59178 "MNC SO5034 R"
{
    dataset { dataitem(D; "MNC SO5034 T") { } }
}

reportextension 59179 "MNC SO5034 RX" extends "MNC SO5034 R"
{
    requestpage
    {
        protected var
            X: Integer;

        layout
        {
            area(Content)
            {
                field(Flag; Flag) { }
            }
        }
    }
}
