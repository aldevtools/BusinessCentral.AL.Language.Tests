// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a request page after its actions section.
report 55694 "MNC TN Report 6357"
{
    requestpage
    {
        actions { }
        Caption = 'x';
    }
}
