// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of an xmlport's request page after a procedure.
xmlport 55710 "MNC TN XmlPort 6381"
{
    schema { textelement(root) { } }
    requestpage
    {
        procedure M()
        begin
        end;

        Caption = 'x';
    }
}
