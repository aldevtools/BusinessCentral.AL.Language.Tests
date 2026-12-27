// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property first in its requestpage layout (al-runner issue 10375): the layout body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
report 53065 "MNC LP4468 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Num; Integer) { }
    }
    requestpage
    {
        layout
        {
            Caption = 'Late';
            area(Content) { field(Limit; LimitVar) { ApplicationArea = All; } }
        }
    }

    var
        LimitVar: Integer;
}
