// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a report extension's request page after a trigger.
report 55696 "MNC TN Report 6360"
{
}

reportextension 55697 "MNC TN Report Ext 6360" extends "MNC TN Report 6360"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
        end;

        Caption = 'x';
    }
}
