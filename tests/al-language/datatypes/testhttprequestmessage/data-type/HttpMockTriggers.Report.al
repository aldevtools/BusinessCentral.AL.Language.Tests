// local object: the test needs a report whose OnPreReport sets the language
report 72034 "HTTP Mock Status Triggers"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Resp: TestHttpResponseMessage;
                Got: Text;
            begin
                ClearLastError();
                if TrySetStatus(Resp, 418) then
                    Got := 'accepted'
                else
                    Got := GetLastErrorText() + '|' + GetLastErrorCode();
                // The error carries the result to the caller.
                Error('%1 %2', Format(GlobalLanguage(), 0, 9), Got);
            end;
        }
    }

    trigger OnPreReport()
    begin
        GlobalLanguage(1031);
    end;

    [TryFunction]
    local procedure TrySetStatus(var Resp: TestHttpResponseMessage; Status: Integer)
    begin
        Resp.HttpStatusCode := Status;
    end;
}
