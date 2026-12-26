// local object: the test needs a language set by another codeunit, by its OnRun and by a subscriber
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

    procedure ReadAfterEvent(): Text
    var
        Resp: TestHttpResponseMessage;
    begin
        OnSetLanguage();
        ClearLastError();
        if TrySetStatus(Resp, 418) then
            exit('accepted');
        exit(Format(GlobalLanguage(), 0, 9) + ' ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TrySetStatus(var Resp: TestHttpResponseMessage; Status: Integer)
    begin
        Resp.HttpStatusCode := Status;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSetLanguage()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"HTTP Mock Status Language", OnSetLanguage, '', false, false)]
    local procedure SetGerman()
    begin
        GlobalLanguage(1031);
    end;
}
