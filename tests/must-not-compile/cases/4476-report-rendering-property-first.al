// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report with a property first in its rendering (al-runner issue 10375): the rendering body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
report 53073 "MNC LP4476 R"
{
    DefaultRenderingLayout = Lay;

    dataset
    {
        dataitem(Num; Integer) { column(Number; Number) { } }
    }
    rendering
    {
        Caption = 'Late';
        layout(Lay) { Type = Excel; LayoutFile = 'Lay.xlsx'; }
    }
}
