// local object: the test needs a background task worker that sets a refused status
codeunit 72034 "HTTP Mock Status Task Worker"
{
    trigger OnRun()
    var
        Resp: TestHttpResponseMessage;
        NewLanguage: Integer;
        Status: Integer;
    begin
        if Page.GetBackgroundParameters().ContainsKey('language') then begin
            Evaluate(NewLanguage, Page.GetBackgroundParameters().Get('language'));
            GlobalLanguage(NewLanguage);
        end;
        Status := 418;
        Resp.HttpStatusCode := Status;
    end;
}
