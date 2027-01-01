// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a request page after a procedure ends the object: the report's own trigger after it is not judged.
report 55715 "MNC TN Report 6379"
{
    requestpage
    {
        procedure M()
        begin
        end;

        Caption = 'x';
    }

    trigger OnRun()
    begin
    end;
}
