// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property after the area in its requestpage layout (al-runner issue 10375): the layout body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
report 53064 "MNC LP4467 R"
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
            area(Content) { field(Limit; LimitVar) { ApplicationArea = All; } }
            Caption = 'Late';
        }
    }

    var
        LimitVar: Integer;
}
