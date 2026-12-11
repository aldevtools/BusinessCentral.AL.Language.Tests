// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table extension whose fieldgroups section comes right after its protected var section (al-runner issue 10466): the compilers do not read fieldgroups as a section there. AL0519 at fieldgroups, then the rest of the body read as more declarations: AL0104 and AL0107 at each token they cannot read, and AL0198 at the token after the first closing brace they meet, which ends the object.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 58906 "MNC SO5003 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58907 "MNC SO5003 X" extends "MNC SO5003 T"
{
    protected var
        X: Integer;

    fieldgroups
    {
        addlast(DropDown; Flag) { }
    }
}
