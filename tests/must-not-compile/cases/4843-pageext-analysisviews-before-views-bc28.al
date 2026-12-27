// @from 28
// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4267 on BC 28 (AL 17.0 on BC 28): AL0104 and AL0198 at views: the compiler ends the object there.
table 50666 "MNC SO4843 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 50667 "MNC SO4843 P"
{
    PageType = List;
    SourceTable = "MNC SO4843 T";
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

pageextension 50668 "MNC SO4843 PE" extends "MNC SO4843 P"
{
    analysisviews
    {
    }
    views
    {
        addlast
        {
            view(Small2)
            {
                Caption = 'Small2';
                Filters = where(Id = filter(< 10));
            }
        }
    }
}
