// local object: the test needs a report that sets CurrReport.Language
report 72029 "HTTP Mock Status Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    var
        SetLanguage: Integer;
        Status: Integer;

    trigger OnPreReport()
    var
        Resp: TestHttpResponseMessage;
        Got: Text;
    begin
        if SetLanguage <> 0 then
            CurrReport.Language := SetLanguage;
        ClearLastError();
        if TrySetStatus(Resp) then
            Got := 'accepted'
        else
            Got := GetLastErrorText() + '|' + GetLastErrorCode();
        // The error carries the result to the caller.
        Error('%1', Got);
    end;

    [TryFunction]
    local procedure TrySetStatus(var Resp: TestHttpResponseMessage)
    begin
        Resp.HttpStatusCode := Status;
    end;

    procedure Prepare(NewLanguage: Integer; NewStatus: Integer)
    begin
        SetLanguage := NewLanguage;
        Status := NewStatus;
    end;
}
