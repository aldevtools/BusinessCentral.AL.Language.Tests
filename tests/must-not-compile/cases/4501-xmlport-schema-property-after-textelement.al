// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport with a property after the textelement in its schema (al-runner issue 10375): the schema body takes no property, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
xmlport 55148 "MNC LP4501 X"
{
    schema
    {
        textelement(Root) { tableelement(Num; Integer) { fieldelement(Number; Num.Number) { } } }
        Caption = 'Late';
    }
}
