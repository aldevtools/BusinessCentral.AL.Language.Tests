// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport with a property first in its requestpage layout (al-runner issue 10375): the layout body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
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
