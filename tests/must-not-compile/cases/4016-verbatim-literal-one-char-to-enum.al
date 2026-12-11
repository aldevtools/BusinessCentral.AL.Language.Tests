// @expect AL0122 | Cannot implicitly convert type 'Char' to 'Enum "MNC VL Enum"'
// @expect AL0122 | Cannot implicitly convert type 'Text' to 'Enum "MNC VL Enum"'
// Verbatim text literal (al-runner issue 10185): the compiler names a one-character verbatim literal 'Char' (the same diagnostic as
// the plain E := 'a'), and a two-character one 'Text'.
enum 50001 "MNC VL Enum"
{
    value(0; A) { }
}

codeunit 50000 "MNC VL Enum Assign"
{
    procedure P()
    var
        E: Enum "MNC VL Enum";
    begin
        E := @'a';
        E := @'ab';
    end;
}
