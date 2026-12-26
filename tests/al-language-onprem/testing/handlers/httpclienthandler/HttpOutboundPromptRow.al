// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-get-method
// Scope: in-scope (OnPrem app: the [HttpClientHandler] attribute and TestHttpRequestMessage / TestHttpResponseMessage are Scope = OnPrem)
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunits 98714, 98715, 98716 and 98717
// Probe: follow-up of "LT Http Prompt Scope" (runner issue 10323): an [HttpClientHandler] that returns true under each
//   TestHttpRequestPolicy, a stored "NAV App Setting" row under each policy, and the prompt next to the test's own StrMenu calls.
// HELD (LT_HELD_BCLINUX_HTTP_PROMPT): see HttpSendFailurePrompt.al. PR CI neither compiles nor runs these codeunits. Measured as a
//   standalone app on the BC on Linux image with patch 43 off (BC_DISABLE_PATCHES=43). The single request and prompt cells were the
//   same on the CI artifacts of 27.5, 28.5 and 29.0; this test code ran on 28.5 in an OnPrem app. No Windows run yet.
#if LT_HELD_BCLINUX_HTTP_PROMPT
codeunit 98714 "LT Http Prompt FromHandler"
{
    Subtype = Test;
    TestPermissions = Disabled;
    TestHttpRequestPolicy = AllowOutboundFromHandler;

    var
        Prompts: Integer;
        Handled: Integer;
        Choose: Integer;
        SeenInstruction: Text;
        Passed: Text;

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
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode) + ' code=' + GetLastErrorCode());
    end;

    // An allowed request to a loopback target: the error it fails with differs between hosts, so it is not observed.
    local procedure SendNoCode(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        Sent: Boolean;
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        Sent := Client.Get(Url, Response);
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode));
    end;

    local procedure SendStatement(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        asserterror begin
            DoStatement(Url);
            Error('no error');
        end;
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoStatement(Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
    begin
        Client.Get(Url, Response);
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
        Handled := 0;
        Choose := -999;
        SeenInstruction := '';
    end;

    [HttpClientHandler]
    procedure FallThrough(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        exit(true);
    end;

    [HttpClientHandler]
    procedure Mock(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        Response.HttpStatusCode := 201;
        exit(false);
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
    procedure HandlerTrue_NoPromptHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=200 code=MissingUIHandler');
        Observer.Expect('rowL', 'none');
        Observer.Expect('I', 'prompted=0 status=200 code=MissingUIHandler');
        Observer.Expect('rowI', 'none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 1;
        SendNoCode(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=1 status=0');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=0 code=HttpRequest:Socket');
        Observer.Expect('rowI', 'Yes');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        SendNoCode(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=1 status=0');
        Observer.Expect('rowL', 'none');
        Observer.Expect('I', 'prompted=1 status=0 code=HttpRequest:Socket');
        Observer.Expect('rowI', 'none');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=1 status=400 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=400 code=');
        Observer.Expect('rowI', 'No');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=1 status=400 code=');
        Observer.Expect('rowL', 'none');
        Observer.Expect('I', 'prompted=1 status=400 code=');
        Observer.Expect('rowI', 'none');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_BlockAlways_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        // BC asks again for I: the asserterror for L rolls back the row its answer stored.
        Choose := 3;
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=1 code=HttpRequest text=The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Expect('I', 'prompted=1 code=HttpRequest text=The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough,OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_BlockOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=1 code=HttpRequest text=The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Expect('I', 'prompted=1 code=HttpRequest text=The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=400 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=400 code=');
        Observer.Expect('rowI', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        SendNoCode(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Observe('textTrueEqualsText', Format(GetLastErrorText(true) = GetLastErrorText()));
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=0');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=0 code=HttpRequest:Socket');
        Observer.Expect('textTrueEqualsText', 'Yes');
        Observer.Expect('rowI', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'No');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'Yes');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure NoHandler_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        // The asserterror for L rolls back the row from PutRow: I runs with no stored row.
        PutRow(false);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''AllowOutboundFromHandler''. Please ensure that an HTTP client handler is configured.');
        Observer.Expect('I', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''AllowOutboundFromHandler''. Please ensure that an HTTP client handler is configured.');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure NoHandler_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        // The asserterror for L rolls back the row from PutRow: I runs with no stored row.
        PutRow(true);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''AllowOutboundFromHandler''. Please ensure that an HTTP client handler is configured.');
        Observer.Expect('I', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''AllowOutboundFromHandler''. Please ensure that an HTTP client handler is configured.');
        Observer.Verify();
    end;
}

codeunit 98715 "LT Http Prompt BlockPolicy"
{
    Subtype = Test;
    TestPermissions = Disabled;
    TestHttpRequestPolicy = BlockOutboundRequests;

    var
        Prompts: Integer;
        Handled: Integer;
        Choose: Integer;
        SeenInstruction: Text;
        Passed: Text;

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
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode) + ' code=' + GetLastErrorCode());
    end;

    // An allowed request to a loopback target: the error it fails with differs between hosts, so it is not observed.
    local procedure SendNoCode(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        Sent: Boolean;
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        Sent := Client.Get(Url, Response);
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode));
    end;

    local procedure SendStatement(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        asserterror begin
            DoStatement(Url);
            Error('no error');
        end;
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoStatement(Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
    begin
        Client.Get(Url, Response);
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
        Handled := 0;
        Choose := -999;
        SeenInstruction := '';
    end;

    [HttpClientHandler]
    procedure FallThrough(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        exit(true);
    end;

    [HttpClientHandler]
    procedure Mock(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        Response.HttpStatusCode := 201;
        exit(false);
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
    procedure HandlerTrue_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 code=NotAllowedHttpClientHandlerFallThrough text=Explicit HTTP client handler fallthrough is not allowed when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''.');
        Observer.Expect('I', 'prompted=0 code=NotAllowedHttpClientHandlerFallThrough text=Explicit HTTP client handler fallthrough is not allowed when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''.');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 code=NotAllowedHttpClientHandlerFallThrough text=Explicit HTTP client handler fallthrough is not allowed when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''.');
        Observer.Expect('I', 'prompted=0 code=NotAllowedHttpClientHandlerFallThrough text=Explicit HTTP client handler fallthrough is not allowed when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''.');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'No');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'Yes');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure NoHandler_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        // The asserterror for L rolls back the row from PutRow: I runs with no stored row.
        PutRow(false);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''. Please ensure that an HTTP client handler is configured.');
        Observer.Expect('I', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''. Please ensure that an HTTP client handler is configured.');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure NoHandler_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        // The asserterror for L rolls back the row from PutRow: I runs with no stored row.
        PutRow(true);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''. Please ensure that an HTTP client handler is configured.');
        Observer.Expect('I', 'prompted=0 code=TestCodeunitUnhandledHttpRequest text=Unhandled outbound HTTP requests are not permitted when the TestHttpRequestPolicy property is set to ''BlockOutboundRequests''. Please ensure that an HTTP client handler is configured.');
        Observer.Verify();
    end;
}

codeunit 98716 "LT Http Prompt AllowAll Row"
{
    Subtype = Test;
    TestPermissions = Disabled;
    TestHttpRequestPolicy = AllowAllOutboundRequests;

    var
        Prompts: Integer;
        Handled: Integer;
        Choose: Integer;
        SeenInstruction: Text;
        Passed: Text;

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
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode) + ' code=' + GetLastErrorCode());
    end;

    // An allowed request to a loopback target: the error it fails with differs between hosts, so it is not observed.
    local procedure SendNoCode(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        Sent: Boolean;
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        Sent := Client.Get(Url, Response);
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode));
    end;

    local procedure SendStatement(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        asserterror begin
            DoStatement(Url);
            Error('no error');
        end;
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoStatement(Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
    begin
        Client.Get(Url, Response);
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
        Handled := 0;
        Choose := -999;
        SeenInstruction := '';
    end;

    [HttpClientHandler]
    procedure FallThrough(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        exit(true);
    end;

    [HttpClientHandler]
    procedure Mock(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        Response.HttpStatusCode := 201;
        exit(false);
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
    procedure HandlerTrue_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=400 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=400 code=');
        Observer.Expect('rowI', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        SendNoCode(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Observe('textTrueEqualsText', Format(GetLastErrorText(true) = GetLastErrorText()));
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=0');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=0 code=HttpRequest:Socket');
        Observer.Expect('textTrueEqualsText', 'Yes');
        Observer.Expect('rowI', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'No');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'Yes');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure NoHandler_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        // The asserterror for L rolls back the inserted row: I is prompted, and no handler takes the menu.
        PutRow(false);
        SendStatement(Observer, 'L', 'https://127.0.0.1:1');
        SendStatement(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Expect('L', 'prompted=0 code=HttpRequest text=The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Expect('I', 'prompted=0 code=MissingUIHandler text=Unhandled UI: StrMenu Allow Always,Allow Once,Block Always,Block Once');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure NoHandler_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Observe('textTrueEqualsText', Format(GetLastErrorText(true) = GetLastErrorText()));
        Observer.Expect('I', 'prompted=0 status=0 code=HttpRequest:Socket');
        Observer.Expect('textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;
}

codeunit 98717 "LT Http Prompt Row Seq"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Prompts: Integer;
        Handled: Integer;
        Choose: Integer;
        SeenInstruction: Text;
        Passed: Text;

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
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode) + ' code=' + GetLastErrorCode());
    end;

    // An allowed request to a loopback target: the error it fails with differs between hosts, so it is not observed.
    local procedure SendNoCode(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        Sent: Boolean;
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        Sent := Client.Get(Url, Response);
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' status=' + Format(Response.HttpStatusCode));
    end;

    local procedure SendStatement(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        asserterror begin
            DoStatement(Url);
            Error('no error');
        end;
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoStatement(Url: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
    begin
        Client.Get(Url, Response);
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
        Handled := 0;
        Choose := -999;
        SeenInstruction := '';
    end;

    [HttpClientHandler]
    procedure FallThrough(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        exit(true);
    end;

    [HttpClientHandler]
    procedure Mock(Request: TestHttpRequestMessage; var Response: TestHttpResponseMessage): Boolean
    begin
        Handled += 1;
        Response.HttpStatusCode := 201;
        exit(false);
    end;

    local procedure Own(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Before: Integer;
        Choice: Integer;
    begin
        Before := Prompts;
        Choice := StrMenu('A,B,C,D', 3, 'own');
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' passed=' + Passed + ' choice=' + Format(Choice));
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
    procedure HandlerTrue_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=400 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=400 code=');
        Observer.Expect('rowI', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FallThrough')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerTrue_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        SendNoCode(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Observer.Observe('textTrueEqualsText', Format(GetLastErrorText(true) = GetLastErrorText()));
        Row(Observer, 'rowI');
        Observer.Expect('L', 'prompted=0 status=0');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=0 code=HttpRequest:Socket');
        Observer.Expect('textTrueEqualsText', 'Yes');
        Observer.Expect('rowI', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'No');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'No');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Mock')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HandlerMocks_RowTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        Send(Observer, 'L', 'https://127.0.0.1:1');
        Row(Observer, 'rowL');
        Send(Observer, 'I', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Observer.Observe('handled', Format(Handled));
        Observer.Expect('L', 'prompted=0 status=201 code=');
        Observer.Expect('rowL', 'Yes');
        Observer.Expect('I', 'prompted=0 status=201 code=');
        Observer.Expect('rowI', 'Yes');
        Observer.Expect('handled', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuBefore_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 1;
        Own(Observer, 'before');
        SendNoCode(Observer, 'loc', 'http://localhost');
        Row(Observer, 'row');
        Observer.Expect('before', 'prompted=1 passed=3 choice=1');
        Observer.Expect('loc', 'prompted=1 status=0');
        Observer.Expect('row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OtherTargets_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 1;
        SendNoCode(Observer, 'a', 'https://localhost:1');
        Row(Observer, 'rowA');
        Send(Observer, 'i', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        SendNoCode(Observer, 'l', 'https://127.0.0.1:1');
        Observer.Expect('a', 'prompted=1 status=0');
        Observer.Expect('rowA', 'Yes');
        Observer.Expect('i', 'prompted=0 status=0 code=HttpRequest:Socket');
        Observer.Expect('rowI', 'Yes');
        Observer.Expect('l', 'prompted=0 status=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuAfter_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 1;
        SendNoCode(Observer, 'a', 'http://localhost');
        Own(Observer, 'after');
        Row(Observer, 'row');
        Observer.Expect('a', 'prompted=1 status=0');
        Observer.Expect('after', 'prompted=1 passed=3 choice=1');
        Observer.Expect('row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuBefore_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        Own(Observer, 'before');
        SendNoCode(Observer, 'loc', 'http://localhost');
        Row(Observer, 'row');
        Observer.Expect('before', 'prompted=1 passed=3 choice=2');
        Observer.Expect('loc', 'prompted=1 status=0');
        Observer.Expect('row', 'none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OtherTargets_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        SendNoCode(Observer, 'a', 'https://localhost:1');
        Row(Observer, 'rowA');
        Send(Observer, 'i', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        SendNoCode(Observer, 'l', 'https://127.0.0.1:1');
        Observer.Expect('a', 'prompted=1 status=0');
        Observer.Expect('rowA', 'none');
        Observer.Expect('i', 'prompted=1 status=0 code=HttpRequest:Socket');
        Observer.Expect('rowI', 'none');
        Observer.Expect('l', 'prompted=1 status=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuAfter_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        SendNoCode(Observer, 'a', 'http://localhost');
        Own(Observer, 'after');
        Row(Observer, 'row');
        Observer.Expect('a', 'prompted=1 status=0');
        Observer.Expect('after', 'prompted=1 passed=3 choice=2');
        Observer.Expect('row', 'none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuBefore_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Own(Observer, 'before');
        Send(Observer, 'loc', 'http://localhost');
        Row(Observer, 'row');
        Observer.Expect('before', 'prompted=1 passed=3 choice=3');
        Observer.Expect('loc', 'prompted=1 status=400 code=');
        Observer.Expect('row', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OtherTargets_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Send(Observer, 'a', 'https://localhost:1');
        Row(Observer, 'rowA');
        Send(Observer, 'i', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Send(Observer, 'l', 'https://127.0.0.1:1');
        Observer.Expect('a', 'prompted=1 status=400 code=');
        Observer.Expect('rowA', 'No');
        Observer.Expect('i', 'prompted=0 status=400 code=');
        Observer.Expect('rowI', 'No');
        Observer.Expect('l', 'prompted=0 status=400 code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuAfter_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Send(Observer, 'a', 'http://localhost');
        Own(Observer, 'after');
        Row(Observer, 'row');
        Observer.Expect('a', 'prompted=1 status=400 code=');
        Observer.Expect('after', 'prompted=1 passed=3 choice=3');
        Observer.Expect('row', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuBefore_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        Own(Observer, 'before');
        Send(Observer, 'loc', 'http://localhost');
        Row(Observer, 'row');
        Observer.Expect('before', 'prompted=1 passed=3 choice=4');
        Observer.Expect('loc', 'prompted=1 status=400 code=');
        Observer.Expect('row', 'none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OtherTargets_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        Send(Observer, 'a', 'https://localhost:1');
        Row(Observer, 'rowA');
        Send(Observer, 'i', 'https://lt-sq.invalid');
        Row(Observer, 'rowI');
        Send(Observer, 'l', 'https://127.0.0.1:1');
        Observer.Expect('a', 'prompted=1 status=400 code=');
        Observer.Expect('rowA', 'none');
        Observer.Expect('i', 'prompted=1 status=400 code=');
        Observer.Expect('rowI', 'none');
        Observer.Expect('l', 'prompted=1 status=400 code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Seq_OwnMenuAfter_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        Send(Observer, 'a', 'http://localhost');
        Own(Observer, 'after');
        Row(Observer, 'row');
        Observer.Expect('a', 'prompted=1 status=400 code=');
        Observer.Expect('after', 'prompted=1 passed=3 choice=4');
        Observer.Expect('row', 'none');
        Observer.Verify();
    end;
}
#endif
