// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4944 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the compiler ends the var section at actions, which it cannot read as a declaration: AL0104 and AL0198 there, and the object ends.
table 58771 "MNC SO4945 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58772 "MNC SO4945 P"
{
    PageType = List;
    SourceTable = "MNC SO4945 T";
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
}

pageextension 58773 "MNC SO4945 X" extends "MNC SO4945 P"
{
    var
        X: Integer;

    actions
    {
        addlast(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }
}
