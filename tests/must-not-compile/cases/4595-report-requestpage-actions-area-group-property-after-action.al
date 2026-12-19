// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property after the action in its requestpage actions area group (al-runner issue 10375): a property after a member ends the object for the compiler, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
report 52739 "MNC LP4595 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Num; Integer) { }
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
