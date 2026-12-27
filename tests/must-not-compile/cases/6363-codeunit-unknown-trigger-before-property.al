// @expect AL0162 | 'OnFoo' is not a valid trigger
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// An unknown trigger before the member that ends the codeunit is judged, the one after it is not.
codeunit 55700 "MNC TN Codeunit 6363"
{
    trigger OnFoo()
    begin
    end;

    Access = Public;

    trigger OnBar()
    begin
    end;
}
