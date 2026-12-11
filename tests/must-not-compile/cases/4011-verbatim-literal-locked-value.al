// @expect AL0406 | The type for Locked is not valid. Expected Boolean, but found Text.
// Verbatim text literal (al-runner issue 10185): a Label property that takes a Boolean does not take @'true'. The Label text, Comment
// and Caption values take a verbatim literal: tests/al-language/text/verbatim-literals/.
codeunit 50000 "MNC VL Locked"
{
    procedure P(): Text
    var
        L: Label 'x', Locked = @'true';
    begin
        exit(L);
    end;
}
