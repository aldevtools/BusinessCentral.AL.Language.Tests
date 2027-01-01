// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0162 | 'OnFoo' is not a valid trigger
// @expect AL0162 | 'OnRun' is not a valid trigger
// A property right after the var section of a report extension's request page is read as a variable declaration. The
// triggers after it are judged.
report 55712 "MNC TN Report 6373"
{
}

reportextension 55713 "MNC TN Report Ext 6373" extends "MNC TN Report 6373"
{
    requestpage
    {
        var
            Number: Integer;

        Caption = 'x';

        trigger OnFoo()
        begin
        end;
    }

    trigger OnRun()
    begin
    end;
}
