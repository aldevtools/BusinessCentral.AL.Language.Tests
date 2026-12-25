// local object: the test needs a language set by another codeunit and by its OnRun
codeunit 72030 "HTTP Mock Status Language"
{
    trigger OnRun()
    begin
        GlobalLanguage(1031);
    end;

    procedure SetLanguage(NewLanguage: Integer)
    begin
        GlobalLanguage(NewLanguage);
    end;
}
