// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport with a property first in its requestpage layout (al-runner issue 10375): the layout body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
xmlport 55154 "MNC LP4507 X"
{
    schema
    {
        textelement(Root) { }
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
