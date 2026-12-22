// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-send-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 85662
// Probe: runner issue 10323 (reported by ivandjordjevic). An HttpClient.Send that fails before any response, answered through the
//   outbound-request approval prompt (StrMenu 'Allow Always,Allow Once,Block Always,Block Once') of a sandbox tenant. Cells: a closed
//   loopback port (https://127.0.0.1:1), a closed port by name (http://localhost:1) and a name that never resolves (lt-sp.invalid), each
//   answered Allow Once, Block Once, Allow Always and Block Always; Allow Once and Block Once also with the Boolean of Send not used.
// Facts (BC 27.5, 28.5 and 29.0 the same):
//  - Every Send asks the prompt once, with the four options above and the instruction "The extension '<app name> by <publisher>' is making a
//    request to an external service. Do you want to allow this request?". After Allow Once or Block Once the next Send in the same test asks
//    again; after Allow Always or Block Always it does not.
//  - Block Once and Block Always: Send answers false, status 400, reason phrase "The request was blocked by the runtime to prevent accidental
//    use of production services.", IsSuccessStatusCode false, IsBlockedByEnvironment true, and NO last error (code and text empty). With the
//    Boolean not used, Send raises that reason phrase as the error text, code HttpRequest.
//  - Allow Once and Allow Always: Send answers false, status 0, reason phrase "NavHttpClient Request Failed", IsBlockedByEnvironment false.
//    The unresolvable name gives code HttpRequest:Socket with "There was an error while executing the HTTP request. Make sure you are
//    connecting to a valid endpoint."; the Boolean not used raises the same.
//  - GetLastErrorText(true) equals GetLastErrorText() in every cell.
// Seen, not asserted: the Allow Always / Block Always answer is kept in the database. Without AutoRollback, after a passing Allow Always
//   test the later tests of the same codeunit got no prompt; a failing test rolled the answer back. So the six Always tests run with
//   TransactionModel AutoRollback, and every test starts with no stored answer.
// Not asserted (Linux suspect): code and text of the loopback and localhost cells after Allow. BC on Linux gives HttpRequest:Security
//   ("..., the connecting endpoint violates security requirements. ..."); the reporter's BC 29.0 container on Windows gives
//   HttpRequest:HttpRequest ("There was an error while executing the HTTP request, error request: ConnectionError. Make sure you are
//   connecting to a valid endpoint."). Which one BC online (SaaS) gives is not measured.
// HELD (LT_HELD_BCLINUX_HTTP_PROMPT, "bind the StrMenuHandler"): only a sandbox tier asks the prompt. The bc-linux runner image that
//   ci.yml pins is built from a commit before bc-linux #268: it answers the prompt with Allow Once itself (StartupHook patch 43), so no
//   StrMenuHandler runs there and these tests would fail with "UI handlers were not executed". So pull request CI neither compiles nor
//   runs this codeunit; ci.yml can define the symbol once its image is past #268. nightly-windows.yml defines it on sandbox artifacts.
//   The values above were measured on the bc-linux image with the patch switched off (BC_DISABLE_PATCHES=43), on the CI artifacts of
//   27.5, 28.5 and 29.0. They match the reporter's Windows BC 29.0 container in every cell he measured (prompt shown, Allow Once /
//   Block Once Boolean, IsBlockedByEnvironment, code and texts of Block Once, text(true) = text) except the loopback error above. No
//   Windows nightly run of these values yet.
#if LT_HELD_BCLINUX_HTTP_PROMPT
codeunit 85662 "LT Http Send Prompt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ChosenOption: Text;
        Prompts: Integer;
        SeenOptions: Text;
        SeenInstruction: Text;

    // One HttpClient.Send that fails before any response. Statement: the Boolean of Send is not used (asserterror).
    // WithErrorText = false: the last error code and text are not asserted (see the header: loopback after Allow, Linux suspect).
    local procedure SendOnce(var Observer: Codeunit "Probe Observer"; Name: Text; Url: Text; Statement: Boolean; WithErrorText: Boolean)
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Sent: Boolean;
        PromptsBefore: Integer;
        LastText: Text;
    begin
        Request.Method := 'GET';
        Request.SetRequestUri(Url);
        PromptsBefore := Prompts;
        ClearLastError();
        if Statement then
            asserterror Client.Send(Request, Response)
        else
            Sent := Client.Send(Request, Response);
        LastText := GetLastErrorText();
        Observer.Observe(Name + '.prompted', Format(Prompts - PromptsBefore));
        if not Statement then
            Observer.Observe(Name + '.sent', Format(Sent));
        Observer.Observe(Name + '.response', 'status=' + Format(Response.HttpStatusCode) + ' reason=[' + Response.ReasonPhrase + '] success=' + Format(Response.IsSuccessStatusCode) + ' blocked=' + Format(Response.IsBlockedByEnvironment));
        if WithErrorText then begin
            Observer.Observe(Name + '.code', GetLastErrorCode());
            Observer.Observe(Name + '.text', LastText);
        end;
        Observer.Observe(Name + '.textTrueEqualsText', Format(GetLastErrorText(true) = LastText));
    end;

    local procedure ObservePrompt(var Observer: Codeunit "Probe Observer")
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        Observer.Observe('options', SeenOptions);
        Observer.Observe('instruction', SeenInstruction.Replace('''' + Info.Name + ' by ' + Info.Publisher + '''', '<this app>'));
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Loopback_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Once';
        SendOnce(Observer, 'first', 'https://127.0.0.1:1', false, false);
        SendOnce(Observer, 'second', 'https://127.0.0.1:1', false, false);
        ObservePrompt(Observer);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '1');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Expect('options', 'Allow Always,Allow Once,Block Always,Block Once');
        Observer.Expect('instruction', 'The extension <this app> is making a request to an external service. Do you want to allow this request?');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Loopback_AllowOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Once';
        SendOnce(Observer, 'first', 'https://127.0.0.1:1', true, false);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Loopback_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Once';
        SendOnce(Observer, 'first', 'https://127.0.0.1:1', false, true);
        SendOnce(Observer, 'second', 'https://127.0.0.1:1', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', '');
        Observer.Expect('first.text', '');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '1');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('second.code', '');
        Observer.Expect('second.text', '');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Loopback_BlockOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Once';
        SendOnce(Observer, 'first', 'https://127.0.0.1:1', true, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', 'HttpRequest');
        Observer.Expect('first.text', 'The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Send_Loopback_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Always';
        SendOnce(Observer, 'first', 'https://127.0.0.1:1', false, false);
        SendOnce(Observer, 'second', 'https://127.0.0.1:1', false, false);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '0');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Send_Loopback_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Always';
        SendOnce(Observer, 'first', 'https://127.0.0.1:1', false, true);
        SendOnce(Observer, 'second', 'https://127.0.0.1:1', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', '');
        Observer.Expect('first.text', '');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '0');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('second.code', '');
        Observer.Expect('second.text', '');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_LocalHost_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Once';
        SendOnce(Observer, 'first', 'http://localhost:1/x', false, false);
        SendOnce(Observer, 'second', 'http://localhost:1/x', false, false);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '1');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_LocalHost_AllowOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Once';
        SendOnce(Observer, 'first', 'http://localhost:1/x', true, false);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_LocalHost_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Once';
        SendOnce(Observer, 'first', 'http://localhost:1/x', false, true);
        SendOnce(Observer, 'second', 'http://localhost:1/x', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', '');
        Observer.Expect('first.text', '');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '1');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('second.code', '');
        Observer.Expect('second.text', '');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_LocalHost_BlockOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Once';
        SendOnce(Observer, 'first', 'http://localhost:1/x', true, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', 'HttpRequest');
        Observer.Expect('first.text', 'The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Send_LocalHost_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Always';
        SendOnce(Observer, 'first', 'http://localhost:1/x', false, false);
        SendOnce(Observer, 'second', 'http://localhost:1/x', false, false);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '0');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Send_LocalHost_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Always';
        SendOnce(Observer, 'first', 'http://localhost:1/x', false, true);
        SendOnce(Observer, 'second', 'http://localhost:1/x', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', '');
        Observer.Expect('first.text', '');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '0');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('second.code', '');
        Observer.Expect('second.text', '');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Unresolvable_AllowOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Once';
        SendOnce(Observer, 'first', 'https://lt-sp.invalid/x', false, true);
        SendOnce(Observer, 'second', 'https://lt-sp.invalid/x', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.code', 'HttpRequest:Socket');
        Observer.Expect('first.text', 'There was an error while executing the HTTP request. Make sure you are connecting to a valid endpoint.');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '1');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('second.code', 'HttpRequest:Socket');
        Observer.Expect('second.text', 'There was an error while executing the HTTP request. Make sure you are connecting to a valid endpoint.');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Unresolvable_AllowOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Once';
        SendOnce(Observer, 'first', 'https://lt-sp.invalid/x', true, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.code', 'HttpRequest:Socket');
        Observer.Expect('first.text', 'There was an error while executing the HTTP request. Make sure you are connecting to a valid endpoint.');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Unresolvable_BlockOnce()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Once';
        SendOnce(Observer, 'first', 'https://lt-sp.invalid/x', false, true);
        SendOnce(Observer, 'second', 'https://lt-sp.invalid/x', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', '');
        Observer.Expect('first.text', '');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '1');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('second.code', '');
        Observer.Expect('second.text', '');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    procedure Send_Unresolvable_BlockOnce_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Once';
        SendOnce(Observer, 'first', 'https://lt-sp.invalid/x', true, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', 'HttpRequest');
        Observer.Expect('first.text', 'The request was blocked by the runtime to prevent accidental use of production services.');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Send_Unresolvable_AllowAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Allow Always';
        SendOnce(Observer, 'first', 'https://lt-sp.invalid/x', false, true);
        SendOnce(Observer, 'second', 'https://lt-sp.invalid/x', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('first.code', 'HttpRequest:Socket');
        Observer.Expect('first.text', 'There was an error while executing the HTTP request. Make sure you are connecting to a valid endpoint.');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '0');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=0 reason=[NavHttpClient Request Failed] success=No blocked=No');
        Observer.Expect('second.code', 'HttpRequest:Socket');
        Observer.Expect('second.text', 'There was an error while executing the HTTP request. Make sure you are connecting to a valid endpoint.');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OutboundRequestHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Send_Unresolvable_BlockAlways()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ChosenOption := 'Block Always';
        SendOnce(Observer, 'first', 'https://lt-sp.invalid/x', false, true);
        SendOnce(Observer, 'second', 'https://lt-sp.invalid/x', false, true);
        Observer.Expect('first.prompted', '1');
        Observer.Expect('first.sent', 'No');
        Observer.Expect('first.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('first.code', '');
        Observer.Expect('first.text', '');
        Observer.Expect('first.textTrueEqualsText', 'Yes');
        Observer.Expect('second.prompted', '0');
        Observer.Expect('second.sent', 'No');
        Observer.Expect('second.response', 'status=400 reason=[The request was blocked by the runtime to prevent accidental use of production services.] success=No blocked=Yes');
        Observer.Expect('second.code', '');
        Observer.Expect('second.text', '');
        Observer.Expect('second.textTrueEqualsText', 'Yes');
        Observer.Verify();
    end;

    [StrMenuHandler]
    procedure OutboundRequestHandler(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    var
        OptionList: List of [Text];
    begin
        Prompts += 1;
        SeenOptions := Options;
        SeenInstruction := Instruction;
        OptionList := Options.Split(',');
        Choice := OptionList.IndexOf(ChosenOption);
    end;
}
#endif
