// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of an xmlport's request page after a trigger.
xmlport 55698 "MNC TN XmlPort 6361"
{
    schema { textelement(root) { } }
    requestpage
    {
        trigger OnOpenPage()
        begin
        end;

        Caption = 'x';
    }
}
