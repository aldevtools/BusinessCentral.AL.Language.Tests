// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property first in its dataset (al-runner issue 10375): the dataset body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
report 53061 "MNC LP4464 R"
{
    ProcessingOnly = true;

    dataset
    {
        Caption = 'Late';
        dataitem(Num; Integer) { column(Number; Number) { } }
    }
}
