// @expect AL0162 | 'OnFoo' is not a valid trigger
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a report extension's request page after a var section and a trigger. The trigger before the property is
// still judged.
report 55709 "MNC TN Report 6370"
{
}

reportextension 55710 "MNC TN Report Ext 6370" extends "MNC TN Report 6370"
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
