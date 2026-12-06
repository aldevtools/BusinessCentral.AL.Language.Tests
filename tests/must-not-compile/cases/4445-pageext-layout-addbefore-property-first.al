// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page extension with a property first in its layout addbefore (al-runner issue 10375): the addbefore body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
page 53028 "MNC LP4445 Base"
{
    PageType = Card;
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

pageextension 53029 "MNC LP4445 PE" extends "MNC LP4445 Base"
{
    layout
    {
        addbefore(Name)
        {
            Caption = 'Late';
            field(Name2; NameVar2) { ApplicationArea = All; }
        }
    }

    var
        NameVar2: Text[50];
}
