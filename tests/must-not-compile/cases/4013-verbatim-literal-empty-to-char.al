// @expect AL0122 | Cannot implicitly convert type 'Text' to 'Char'
// Verbatim text literal (al-runner issue 10185): an empty verbatim literal is Text, not Char. Ch := @'' gives the same diagnostic as
// the plain Ch := ''. A one-character verbatim literal is a Char (C := @'a' compiles: tests/al-language/text/verbatim-literals/).
codeunit 50000 "MNC VL Empty Char"
{
    procedure P(): Char
    var
        Ch: Char;
    begin
        Ch := @'';
        exit(Ch);
    end;
}
