// @expect AL0122 | Cannot implicitly convert type 'Text' to 'Boolean'
// Verbatim text literal (al-runner issue 10185): a verbatim literal does not convert to Boolean, like the plain 'ab'.
codeunit 50000 "MNC VL Bool"
{
    procedure P(): Boolean
    var
        B: Boolean;
    begin
        B := @'ab';
        exit(B);
    end;
}
