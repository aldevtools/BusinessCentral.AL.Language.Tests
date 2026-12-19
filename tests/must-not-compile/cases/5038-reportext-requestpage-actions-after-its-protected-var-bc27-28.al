// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 5037 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the compiler ends the var section at actions, which it cannot read as a declaration: AL0104 and AL0198 there, and the object ends.
table 59189 "MNC SO5038 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59190 "MNC SO5038 R"
{
    dataset { dataitem(D; "MNC SO5038 T") { } }
}

reportextension 59191 "MNC SO5038 RX" extends "MNC SO5038 R"
{
    requestpage
    {
        protected var
            X: Integer;

        actions
        {
            area(Processing)
            {
                action(Go) { }
            }
        }
    }
}
