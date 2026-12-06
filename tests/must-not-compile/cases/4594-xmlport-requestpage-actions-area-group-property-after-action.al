// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport with a property after the action in its requestpage actions area group (al-runner issue 10375): a property after a member ends the object for the compiler, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
xmlport 52738 "MNC LP4594 X"
{
    schema
    {
        textelement(Root) { }
    }
    requestpage
    {
        actions
        {
            area(Processing)
            {
                group(More)
                {
                    action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
                    Caption = 'Late';
                }
            }
        }
    }
}
