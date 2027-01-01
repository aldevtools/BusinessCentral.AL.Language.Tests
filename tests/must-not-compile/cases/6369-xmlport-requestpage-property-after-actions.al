// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of an xmlport's request page after its actions section.
xmlport 55707 "MNC TN XmlPort 6369"
{
    schema { textelement(root) { } }
    requestpage
    {
        actions { }
        Caption = 'x';
    }
}
