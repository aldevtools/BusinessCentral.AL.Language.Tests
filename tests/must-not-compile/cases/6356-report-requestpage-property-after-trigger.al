// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a request page after a trigger ends the report for the parser. The trigger after it gives no AL0162.
report 55693 "MNC TN Report 6356"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
        end;

        Caption = 'x';

        trigger OnFoo()
        begin
        end;
    }
}
