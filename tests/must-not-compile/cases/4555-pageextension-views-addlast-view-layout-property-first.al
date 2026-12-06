// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page extension with a property first in its views addlast view layout (al-runner issue 10375): the layout body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
page 52306 "MNC LP4555 Base"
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

pageextension 52307 "MNC LP4555 PE" extends "MNC LP4555 Base"
{
    views
    {
        addlast
        {
            view(Second)
            {
                SharedLayout = false;
                layout
                {
                    Caption = 'Late';
                    modify(Name) { Visible = false; }
                }
            }
        }
    }
}
