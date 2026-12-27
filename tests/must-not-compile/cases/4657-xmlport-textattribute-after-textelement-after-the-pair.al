// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport text element with a late property after its table element, then a text element and a text attribute (al-runner issue 10375): AL0104 '}' expected and AL0198 at the property's name only. Alc skips the rest of the object, so the text attribute after the text element gives no AL0335; the same members with the property first give AL0335 at the text attribute (control: case 4918).
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
xmlport 55336 "MNC LP4657 X"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; Integer)
            {
            }
            MinOccurs = Zero;
            textelement(A)
            {
            }
            textattribute(B)
            {
            }
        }
    }
}
