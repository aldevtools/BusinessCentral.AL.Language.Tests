// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page extension with a property after the modify in its views addlast view layout (al-runner issue 10375): the layout body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
page 52304 "MNC LP4554 Base"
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

pageextension 52305 "MNC LP4554 PE" extends "MNC LP4554 Base"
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
                    modify(Name) { Visible = false; }
                    Caption = 'Late';
                }
            }
        }
    }
}
