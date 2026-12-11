// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4299 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at schema: the compiler ends the object there.
table 51019 "MNC SO4875 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

xmlport 51020 "MNC SO4875 X"
{
    schema
    {
        textelement(Root1)
        {
            tableelement(Row1; "MNC SO4875 T")
            {
                fieldelement(Id1; Row1.Id) { }
            }
        }
    }
    schema
    {
        textelement(Root2)
        {
            tableelement(Row2; "MNC SO4875 T")
            {
                fieldelement(Id2; Row2.Id) { }
            }
        }
    }
}
