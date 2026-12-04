// @expect AL0122 | Cannot implicitly convert type 'Text' to 'Integer'
// Verbatim text literal (al-runner issue 10185): an empty verbatim literal does not convert to Integer, like the plain ''. A
// one-character verbatim literal does (I := @'a' compiles: tests/al-language/text/verbatim-literals/).
codeunit 50000 "MNC VL Empty Int"
{
    procedure P(): Integer
    var
        I: Integer;
    begin
        I := @'';
        exit(I);
    end;
}
