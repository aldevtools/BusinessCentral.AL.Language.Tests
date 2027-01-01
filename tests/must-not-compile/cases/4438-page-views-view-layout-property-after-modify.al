// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property after the modify in its views view layout (al-runner issue 10375): the layout body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 53014 "MNC LP4438 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 53015 "MNC LP4438 P"
{
    PageType = List;
    SourceTable = "MNC LP4438 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } field(Name; Rec.Name) { } }
        }
    }
    views
    {
        view(First)
        {
            Caption = 'First';
            layout
            {
                modify(Name) { Visible = false; }
                Caption = 'Late';
            }
        }
    }
}
