// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page customization with a property in its actions addlast (al-runner issue 10375): as under its views (4560), the addlast body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
page 52904 "MNC LP4613 Base"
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

pagecustomization "MNC LP4613 PC" customizes "MNC LP4613 Base"
{
    actions
    {
        addlast(Processing)
        {
            Caption = 'Late';
        }
    }
}
