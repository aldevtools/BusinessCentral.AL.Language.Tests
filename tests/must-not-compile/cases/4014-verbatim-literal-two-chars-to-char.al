// @expect AL0122 | Cannot implicitly convert type 'Text' to 'Char'
// Verbatim text literal (al-runner issue 10185): a verbatim literal of two characters is Text, not Char, like the plain 'ab'.
codeunit 50000 "MNC VL Two Char"
{
    procedure P(): Char
    var
        Ch: Char;
    begin
        Ch := @'ab';
        exit(Ch);
    end;
}
