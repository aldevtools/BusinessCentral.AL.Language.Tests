// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property first in its layout (al-runner issue 10375): the layout body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55018 "MNC LP4422 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 55019 "MNC LP4422 P"
{
    PageType = List;
    SourceTable = "MNC LP4422 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        Caption = 'Late';
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }
}
