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
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Properties alc does not read as properties (al-runner issue 10375). Report 1 has Editable, PageType, TableNo and DataPerCompany, properties of a page, a codeunit or a table, right after its var section: each is read as a variable declaration; Editable, TableNo and DataPerCompany give AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', PageType, a name, gives the same three, then AL0104 ':' expected and AL0107 at its ';', and none gives AL0124. Report 2 has Editable after its dataset section: AL0104 '}' expected and AL0198 at the property's name only, no AL0124.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 59786 "MNC LP4643 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59787 "MNC LP4643 R1"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4643 T") { }
    }

    var
        X: Integer;

    Editable = false;
    PageType = List;
    TableNo = 18;
    DataPerCompany = false;
}

report 59788 "MNC LP4643 R2"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4643 T") { }
    }

    Editable = false;
}
