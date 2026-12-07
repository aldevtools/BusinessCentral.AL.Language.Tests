// @until 28
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4244 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the three AL0104 of a missing fields section at the trigger, as on BC 29, then AL0104 and AL0198 at fields: the compiler ends the object there.
table 50382 "MNC SO4824 T"
{
    trigger OnInsert()
    begin
    end;
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
