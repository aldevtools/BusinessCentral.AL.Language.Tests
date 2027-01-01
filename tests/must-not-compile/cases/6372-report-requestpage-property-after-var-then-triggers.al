// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0162 | 'OnFoo' is not a valid trigger
// @expect AL0162 | 'OnRun' is not a valid trigger
// A property right after the var section of a report's request page is read as a variable declaration. The compiler reads
// on, so the triggers after it are judged: one of the request page and one of the report.
report 55711 "MNC TN Report 6372"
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
