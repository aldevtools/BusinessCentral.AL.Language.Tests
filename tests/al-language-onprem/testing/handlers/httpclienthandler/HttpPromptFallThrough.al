// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-httpclient-mock-outbound-calls
// Scope: in-scope (OnPrem app: the [HttpClientHandler] attribute and TestHttpRequestMessage / TestHttpResponseMessage are Scope = OnPrem)
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 98713
// Probe: runner issue 10323. An [HttpClientHandler] that answers true lets the request go on to the real send, and the real send asks the
//   outbound-request approval prompt: without a StrMenuHandler (no answer), with Allow Once and with Block Once. The cells without an
//   [HttpClientHandler] are in HttpOutboundPromptScope.al (codeunits 85663 and 85664) of the AL Language Coverage Tests app. This codeunit
//   was codeunit 85665 in that file; a Cloud app cannot name the attribute (AL0296).
// HELD (LT_HELD_BCLINUX_HTTP_PROMPT): see HttpSendFailurePrompt.al. This codeunit is compiled and runs only in a run whose workflow file
//   defines the symbol. Measured as a standalone app on the BC on Linux image with patch 43 off (BC_DISABLE_PATCHES=43), CI artifacts of
//   27.5, 28.5 and 29.0: the same on all three. No Windows run yet.
#if LT_HELD_BCLINUX_HTTP_PROMPT
codeunit 98713 "LT Http Prompt Fall Through"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Prompts: Integer;
        Choose: Integer;
        SeenInstruction: Text;
        Passed: Text;

    [HttpClientHandler]
    procedure FallThrough(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        exit(true);
    end;

    local procedure Send(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        Sent: Boolean;
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        Sent := Client.Get(Url, Response);
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode) + ' blocked=' + Format(Response.IsBlockedByEnvironment) + ' code=' + GetLastErrorCode());
    end;

    local procedure PutRow(Allow: Boolean)
    var
        Setting: Record "NAV App Setting";
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        Setting."App ID" := Info.Id;
        Setting."Allow HttpClient Requests" := Allow;
        Setting.Insert();
    end;

    local procedure Row(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Setting: Record "NAV App Setting";
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        if Setting.Get(Info.Id) then
            Observer.Observe(Name, Format(Setting."Allow HttpClient Requests"))
        else
            Observer.Observe(Name, 'none');
    end;

    local procedure Reset()
    var
        Setting: Record "NAV App Setting";
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        if Setting.Get(Info.Id) then
            Setting.Delete();
        Prompts := 0;
        Choose := -999;
        SeenInstruction := '';
    end;

    [StrMenuHandler]
    procedure OutboundRequestHandler(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Prompts += 1;
        SeenInstruction := Instruction;
        Passed := Format(Choice);
        if Choose <> -999 then
            Choice := Choose;
    end;

    [Test]
    [HandlerFunctions('FallThrough')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FallThrough_NoPromptHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Observer.Expect('inv', 'prompted=0 status=200 blocked=No code=MissingUIHandler');
        Observer.Expect('n10', 'prompted=0 status=200 blocked=No code=MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FallThrough_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Observer.Expect('inv', 'prompted=1 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Expect('n10', 'prompted=1 status=0 blocked=No code=HttpRequest:Security');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FallThrough_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Observer.Expect('inv', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('n10', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

}
#endif
