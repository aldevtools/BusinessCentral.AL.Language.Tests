// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page extension with a property first in its layout addlast cuegroup actions (al-runner issue 10375): as in a page's cuegroup (4513), the actions body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
page 52909 "MNC LP4616 Base"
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

pageextension 52910 "MNC LP4616 PE" extends "MNC LP4616 Base"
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
                    Caption = 'Late';
                    action(Go2) { ApplicationArea = All; trigger OnAction() begin end; }
                }
            }
        }
    }

    var
        NameVar2: Text[50];
}
