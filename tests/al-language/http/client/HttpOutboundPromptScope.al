// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-get-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunits 85663, 85664 and 85665
// Probe: follow-up of "LT Http Send Prompt" (runner issue 10323): who is asked the outbound-request prompt, what each answer
//   stores in the "NAV App Setting" row, and which requests a stored row answers.
// Seen, not asserted: Allow Always inside a TryFunction is a lock timeout (CreateUrl:CSideSQLLockTimeout). Block Always inside a
//   TryFunction wrote the row in one run and was the same lock timeout in another. Allow Once on a loopback or localhost target gives
//   HttpRequest:Security here; see the note in HttpSendFailurePrompt.al.
// HELD (LT_HELD_BCLINUX_HTTP_PROMPT): see HttpSendFailurePrompt.al. PR CI neither compiles nor runs these codeunits. Measured as a
//   standalone app on the BC on Linux image with patch 43 off (BC_DISABLE_PATCHES=43), CI artifacts of 27.5, 28.5 and 29.0: the same
//   on all three. No Windows run yet.
#if LT_HELD_BCLINUX_HTTP_PROMPT
codeunit 85663 "LT Http Prompt Scope"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Prompts: Integer;
        Choose: Integer;
        SeenInstruction: Text;
        Passed: Text;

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

    [TryFunction]
    local procedure TrySend(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    begin
        Send(Observer, Name, Url);
    end;

    local procedure RestClientGet(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text)
    var
        Before: Integer;
    begin
        Before := Prompts;
        ClearLastError();
        asserterror begin
            DoRestClientGet(Url);
            Error('no error');
        end;
        Observer.Observe(Name, 'prompted=' + Format(Prompts - Before) + ' code=' + GetLastErrorCode());
        Observer.Observe(Name + '.instruction', SeenInstruction);
    end;

    local procedure DoRestClientGet(Url: Text)
    var
        RestClient: Codeunit "Rest Client";
    begin
        RestClient.Get(Url);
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
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UnsetChoice_IsAllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Observer.Observe('passed', Passed);
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Expect('passed', '1');
        Observer.Expect('row', 'Yes');
        Observer.Expect('second', 'prompted=0 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ChoiceZero_IsBlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 0;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ChoiceFive_IsBlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 5;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ChoiceSix_IsBlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 6;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ChoiceHundred_IsBlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 100;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ChoiceMinusOne_IsBlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := -1;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ChoiceMinusSeven_IsBlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := -7;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Targets_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        Send(Observer, 's127', 'https://127.0.0.1:1');
        Send(Observer, 'h127', 'http://127.0.0.1:1');
        Send(Observer, 'p2', 'https://127.0.0.1:2');
        Send(Observer, 'p80', 'http://127.0.0.1');
        Send(Observer, 'loc', 'http://localhost:1');
        Send(Observer, 'locs', 'https://localhost');
        Send(Observer, 'v6', 'http://[::1]:1');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Send(Observer, 'n192', 'http://192.168.1.1:1');
        Send(Observer, 'n172', 'http://172.16.0.1:1');
        Send(Observer, 'md', 'http://169.254.169.254');
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'hinv', 'http://a.lt-sq.invalid:8/x?q=1');
        Observer.Expect('s127', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('h127', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('p2', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('p80', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('loc', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('locs', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('v6', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('n10', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('n192', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('n172', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('md', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('inv', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('hinv', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Targets_AllowOnce_NotLoopback()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Send(Observer, 'n192', 'http://192.168.1.1:1');
        Send(Observer, 'n172', 'http://172.16.0.1:1');
        Send(Observer, 'md', 'http://169.254.169.254');
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'hinv', 'http://a.lt-sq.invalid:8/x?q=1');
        Observer.Expect('n10', 'prompted=1 status=0 blocked=No code=HttpRequest:Security');
        Observer.Expect('n192', 'prompted=1 status=0 blocked=No code=HttpRequest:Security');
        Observer.Expect('n172', 'prompted=1 status=0 blocked=No code=HttpRequest:Security');
        Observer.Expect('md', 'prompted=1 status=0 blocked=No code=HttpRequest:Security');
        Observer.Expect('inv', 'prompted=1 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Expect('hinv', 'prompted=1 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure RowBlock_NoPromptHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(false);
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        SendStatement(Observer, 'statement', 'https://lt-sq.invalid');
        Observer.Expect('inv', 'prompted=0 status=400 blocked=Yes code=');
        Observer.Expect('n10', 'prompted=0 status=400 blocked=Yes code=');
        Observer.Expect('statement', 'prompted=0 code=HttpRequest text=The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure RowAllow_NoPromptHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        PutRow(true);
        Send(Observer, 'inv', 'https://lt-sq.invalid');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Observer.Expect('inv', 'prompted=0 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Expect('n10', 'prompted=0 status=0 blocked=No code=HttpRequest:Security');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure BlockAlways_CoversOtherTargets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Send(Observer, 'path', 'https://lt-sq.invalid/x');
        Send(Observer, 'loopback', 'https://127.0.0.1:1');
        Send(Observer, 'n10', 'https://10.0.0.1:1');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'No');
        Observer.Expect('path', 'prompted=0 status=400 blocked=Yes code=');
        Observer.Expect('loopback', 'prompted=0 status=400 blocked=Yes code=');
        Observer.Expect('n10', 'prompted=0 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure BlockAlways_AssertErrorRemovesRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Send(Observer, 'first', 'https://lt-sq.invalid');
        asserterror Error('x');
        Row(Observer, 'row');
        Send(Observer, 'second', 'https://lt-sq.invalid');
        Observer.Expect('first', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Expect('second', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure BlockAlways_OtherAppPromptsItself()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 3;
        Send(Observer, 'mine', 'https://lt-sq.invalid');
        Choose := 4;
        RestClientGet(Observer, 'rest', 'https://lt-sq.invalid');
        Observer.Expect('mine', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('rest', 'prompted=1 code=Dialog');
        Observer.Expect('rest.instruction', 'The extension ''System Application by Microsoft'' is making a request to an external service. Do you want to allow this request?');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure AllowOnce_InTryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 2;
        TrySend(Observer, 'try', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Observer.Expect('try', 'prompted=1 status=0 blocked=No code=HttpRequest:Socket');
        Observer.Expect('row', 'none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure BlockOnce_InTryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Choose := 4;
        TrySend(Observer, 'try', 'https://lt-sq.invalid');
        Row(Observer, 'row');
        Observer.Expect('try', 'prompted=1 status=400 blocked=Yes code=');
        Observer.Expect('row', 'none');
        Observer.Verify();
    end;

}

codeunit 85664 "LT Http Prompt AllowAll"
{
    Subtype = Test;
    TestPermissions = Disabled;
    TestHttpRequestPolicy = AllowAllOutboundRequests;

    var
        Prompts: Integer;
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
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure AllowAll_NoPromptHandler()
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
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure AllowAll_AllowOnce()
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
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure AllowAll_BlockOnce()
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

codeunit 85665 "LT Http Prompt Fall Through"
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
