// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page extension with a property after the action in its layout addlast cuegroup actions (al-runner issue 10375): as in a page's cuegroup (4512), the actions body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
page 52907 "MNC LP4615 Base"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; NameVar) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
    views
    {
        view(First) { Caption = 'First'; }
    }

    var
        NameVar: Text[50];
}

pageextension 52908 "MNC LP4615 PE" extends "MNC LP4615 Base"
{
    layout
    {
        addlast(Content)
        {
            cuegroup(Cues)
            {
                field(Name2; NameVar2) { ApplicationArea = All; }
                actions
                {
                    action(Go2) { ApplicationArea = All; trigger OnAction() begin end; }
                    Caption = 'Late';
                }
            }
        }
    }

    var
        NameVar2: Text[50];
}
