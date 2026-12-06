// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Properties alc does not read as properties (al-runner issue 10375). Table 1 has Editable, PageType, SourceTable, TableNo and ApplicationArea, properties of a page or a codeunit, right after its var section: each is read as a variable declaration; Editable and TableNo give AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', PageType, SourceTable and ApplicationArea, names, give the same three, then AL0104 ':' expected and AL0107 at its ';', and none gives AL0124. Table 2 has Editable after a procedure: AL0104 '}' expected and AL0198 at the property's name only, no AL0124.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 59784 "MNC LP4642 T1"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    var
        X: Integer;

    Editable = false;
    PageType = List;
    SourceTable = Customer;
    TableNo = 18;
    ApplicationArea = All;
}

table 59785 "MNC LP4642 T2"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }

    procedure Answer(): Integer
    begin
        exit(1);
    end;

    Editable = false;
}
