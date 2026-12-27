// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0162 | 'OnRun' is not a valid trigger
// A property whose value is a name, right after the var section of a request page. The value is read as a declaration too.
report 55714 "MNC TN Report 6375"
{
    requestpage
    {
        var
            Number: Integer;

        PageType = Card;
    }

    trigger OnRun()
    begin
    end;
}
