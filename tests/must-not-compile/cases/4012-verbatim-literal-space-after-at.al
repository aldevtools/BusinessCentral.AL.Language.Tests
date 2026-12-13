// @expect AL0870 | Expected verbatim string literal.
// @expect AL0224 | Expression expected
// @expect AL0104 | Syntax error, 'end' expected
// @expect AL0111 | Semicolon expected
// Verbatim text literal (al-runner issue 10185): the @ must be followed by the quote at once. A blank between them is a syntax error.
codeunit 50000 "MNC VL Space"
{
    procedure P(): Text
    var
        T: Text;
    begin
        T := @ 'a';
        exit(T);
    end;
}
