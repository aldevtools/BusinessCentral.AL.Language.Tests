// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4240 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at elements: the compiler ends the object there.
table 50377 "MNC SO4820 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

query 50378 "MNC SO4820 Q"
{
    QueryType = Normal;
    elements
    {
        dataitem(Row; "MNC SO4820 T")
        {
            column(Id; Id) { }
        }
    }
    elements
    {
        dataitem(Row2; "MNC SO4820 T")
        {
            column(Id2; Id) { }
        }
    }
}
