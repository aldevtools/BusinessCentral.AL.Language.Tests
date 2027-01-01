// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of a report extension's request page after its actions section.
report 55707 "MNC TN Report 6368"
{
}

reportextension 55708 "MNC TN Report Ext 6368" extends "MNC TN Report 6368"
{
    requestpage
    {
        actions { }
        Caption = 'x';
    }
}
