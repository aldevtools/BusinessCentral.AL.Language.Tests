// @until 27
// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// 4266 on BC 27 (AL 16.4): it does not know the analysisviews section and reads it as a property: AL0124 at analysisviews and AL0104 at its { and its }, then AL0198 at the actions after it.
table 52997 "MNC SO4315 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 52998 "MNC SO4315 P"
{
    PageType = List;
    SourceTable = "MNC SO4315 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Code2; Rec.Code2) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { trigger OnAction() begin end; }
            action(Go2) { trigger OnAction() begin end; }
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

pageextension 52999 "MNC SO4315 PE" extends "MNC SO4315 P"
{
    analysisviews
    {
    }
    actions
    {
        addlast(Processing)
        {
            action(Go20) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}
