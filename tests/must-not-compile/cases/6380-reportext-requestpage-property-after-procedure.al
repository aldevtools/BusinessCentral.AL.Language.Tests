// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a report extension's request page after a procedure.
report 55716 "MNC TN Report 6380"
{
}

reportextension 55717 "MNC TN Report Ext 6380" extends "MNC TN Report 6380"
{
    requestpage
    {
        procedure M()
        begin
        end;

        Caption = 'x';
    }
}
