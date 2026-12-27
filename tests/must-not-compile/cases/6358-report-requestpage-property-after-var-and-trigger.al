// @expect AL0162 | 'OnFoo' is not a valid trigger
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a request page after a var section and a trigger. The trigger before the property is still judged.
report 55695 "MNC TN Report 6358"
{
    requestpage
    {
        var
            Number: Integer;

        trigger OnFoo()
        begin
        end;

        Caption = 'x';
    }
}
