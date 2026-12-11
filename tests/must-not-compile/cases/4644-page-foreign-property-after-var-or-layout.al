// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Properties alc does not read as properties (al-runner issue 10375). Page 1 has TableNo and DataPerCompany, properties of a codeunit and a table, right after its var section: each is read as a variable declaration and gives AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', and neither gives AL0124. Page 2 has TableNo after its layout section: AL0104 '}' expected and AL0198 at the property's name only, no AL0124.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0107 text ends at 'identifier expected', so the case holds the start the three share.
table 59789 "MNC LP4644 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59790 "MNC LP4644 P1"
{
    PageType = List;
    SourceTable = "MNC LP4644 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }

    var
        X: Integer;

    TableNo = 18;
    DataPerCompany = false;
}

page 59791 "MNC LP4644 P2"
{
    PageType = List;
    SourceTable = "MNC LP4644 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }

    TableNo = 18;
}
