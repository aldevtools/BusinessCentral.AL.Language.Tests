// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property first in its requestpage actions (al-runner issue 10375): the actions body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
report 53069 "MNC LP4472 R"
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
            Caption = 'Late';
            area(Processing) { action(Go) { ApplicationArea = All; trigger OnAction() begin end; } }
        }
    }
}
