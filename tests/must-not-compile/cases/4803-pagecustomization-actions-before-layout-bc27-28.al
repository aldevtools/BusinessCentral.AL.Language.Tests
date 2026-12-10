// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4223 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at layout: the compiler ends the object there.
table 50265 "MNC SO4803 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 50266 "MNC SO4803 P"
{
    PageType = List;
    SourceTable = "MNC SO4803 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }
    views
    {
        view(Big)
        {
            Caption = 'Big';
            Filters = where(Id = filter(> 10));
        }
    }
}

pagecustomization "MNC SO4803 C" customizes "MNC SO4803 P"
{
    actions
    {
        modify(Go) { Visible = false; }
    }
    layout
    {
        modify(Id) { Visible = false; }
    }
}
