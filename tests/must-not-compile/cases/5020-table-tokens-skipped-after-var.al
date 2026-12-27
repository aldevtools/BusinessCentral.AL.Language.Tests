// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table whose fieldgroups section comes right after its var section, holding Z ( and then these tokens, which the compilers skip after an error before the next name Q, (al-runner issue 10466): ( ) { = . :: .. := += -= *= /= + - * / <> < <= > >=, an integer, a decimal, a text, a date, a time, a datetime, a biginteger, a comma, a colon and a semicolon. AL0519 at fieldgroups, the three at the first (, nothing for the skipped tokens, AL0104 ':' expected and AL0107 at the ; after Q, and AL0198 at the object's own }.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 58945 "MNC SO5020 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        Z ( ( ) { = . :: .. := += -= *= /= + - * / <> < <= > >= 1 1.5 's' 0D 0T 0DT 10L , : ; Q;
    }
}
