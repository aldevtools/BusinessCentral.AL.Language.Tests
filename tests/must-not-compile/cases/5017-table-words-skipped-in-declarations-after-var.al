// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A table whose fieldgroups section comes right after its var section, holding declarations and the words the compilers cannot read as names (al-runner issue 10466): AL0519 at fieldgroups, AL0104 ':' expected and AL0107 at the ; after each name, and the three at the ( after Z. After a declaration with an error, area, end, extends, false, fieldgroups, key, of and true are skipped with no diagnostic of their own, before a name and before the next ; alike; the first } ends the object, with AL0198 at the next one.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 58934 "MNC SO5017 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    fieldgroups
    {
        A;
        area N0;
        end N1;
        extends N2;
        false N3;
        fieldgroups N4;
        key N5;
        of N6;
        true N7;
        Z ( area end extends false fieldgroups key of true Q;
    }
}
