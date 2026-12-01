// @expect AL0192 | The return value must be used for the method 'FieldCount'
// KeyRef.FieldCount() called as a statement, its result not used, on a local KeyRef variable with an empty argument list
// (al-runner issue 9585). The reporter's repro also compiles `N := KR.FieldCount();` on AL 16, 17 and 18.
codeunit 53877 "MNC KeyRef FieldCount Unused"
{
    procedure P()
    var
        KR: KeyRef;
    begin
        KR.FieldCount();
    end;
}
