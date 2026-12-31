// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application
// Scope: in-scope
// Fixtures used: LT WS Observer (codeunit 97890, WsObserver.al); own objects 97880-97883 (LT WS ...)
// Probe: al-runner issues 8154, 8158 and 8028 (the `--no-client` option, which stands for a web-service session).
//   What a test sees when Microsoft's test runner runs it in a web-service session, as a mutation-testing tool does: codeunit
//   130450 / 130454 run inside an ODataV4 unbound action (tests/al-language-webservice-runner), so the session has no client.
//   Measured on BC 27.5, 28.5 and 29.0 on Linux (local stacks of the CI legs), the same on all three:
//   - GuiAllowed is false, CurrentClientType is ODataV4.
//   - Confirm, StrMenu, Message, Hyperlink and Notification.Send call their bound handler. Without one, Confirm, StrMenu,
//     Message and Hyperlink fail with "Unhandled UI: <kind> <text>" (code MissingUIHandler), and asserterror catches it;
//     Notification.Send returns true.
//   - Page.Run and Page.RunModal of a page id fail with "Unhandled UI: Page <id>" / "Unhandled UI: ModalPage <id>".
//   - Dialog.Open, Update and Close return.
//   - Report.Run and Report.RunModal of a processing-only report with a request page return without a handler (BC skips
//     the request page); a bound ReportHandler is called.
//   - Report.RunRequestPage fails with "The report request page cannot be used in background or server sessions."
//     (code ReportRequestPageScope).
//   - A read of the Session table fails with "The Active Session does not exist." (DB:RecordNotFound); the Active Session
//     table has no row for SessionId().
// Measured, not asserted here (a passing test cannot hold them):
//   - A bound RequestPageHandler is never called by Report.Run, Report.RunModal or Report.RunRequestPage: the test fails
//     with "The following UI handlers were not executed: OnRequest" (a text of the test host, rule 2 of the writer guide).
//   - TestPage.OpenView ends the test with "Unexpected CLR exception thrown.: System.NotSupportedException: Specified method
//     is not supported."; neither asserterror nor a TryFunction catches it.
// How to run: the job "BC WebService" of ci.yml (.github/scripts/run-webservice-tests.sh). The main legs and the Windows nightly
//   cannot run it: they run every test in a session with a client, and a test cannot start a web-service session
//   (tests/al-language/datatypes/testpage/runpagebackgroundtask/BjNoClientDialogs.al:7-8).
// The report is the reporter's report 51440 of al-runner issue 8028 member for member (ProcessingOnly = true, one data item with
//   nothing in it, an empty Content area, nothing else). Neighbors of these cells: WsSessionNeighbors.al.
// BC versions: 27, 28, 29

table 97880 "LT WS Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 97881 "LT WS Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT WS Row";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
        }
    }
}

report 97882 "LT WS Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT WS Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content) { }
        }
    }
}

codeunit 97883 "LT WS Session Dialogs"
{
    Subtype = Test;

    var
        Seen: Text;

    [Test]
    procedure Session_GuiAllowedAndClientType()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Observer.Observe('gui allowed', Format(GuiAllowed()));
        Observer.Observe('client type', Format(CurrentClientType()));
        Observer.Expect('gui allowed', 'No');
        Observer.Expect('client type', 'ODataV4');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnConfirm')]
    procedure Confirm_Handler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Observer.Observe('reply', Format(Confirm('Go on?')));
        Observer.Observe('handler', Seen);
        Observer.Expect('reply', 'Yes');
        Observer.Expect('handler', 'confirm:Go on?');
        Observer.Verify();
    end;

    [Test]
    procedure Confirm_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror if Confirm('Go on?') then;
        Observer.ObserveError('confirm');
        Observer.Expect('confirm|text', 'Unhandled UI: Confirm Go on?');
        Observer.Expect('confirm|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnStrMenu')]
    procedure StrMenu_Handler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Observer.Observe('choice', Format(StrMenu('One,Two')));
        Observer.Observe('handler', Seen);
        Observer.Expect('choice', '1');
        Observer.Expect('handler', 'strmenu:One,Two');
        Observer.Verify();
    end;

    [Test]
    procedure StrMenu_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror if StrMenu('One,Two') = 1 then;
        Observer.ObserveError('strmenu');
        Observer.Expect('strmenu|text', 'Unhandled UI: StrMenu One,Two');
        Observer.Expect('strmenu|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnMessage')]
    procedure Message_Handler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Message('Done.');
        Observer.Observe('handler', Seen);
        Observer.Expect('handler', 'message:Done.');
        Observer.Verify();
    end;

    [Test]
    procedure Message_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror Message('Done.');
        Observer.ObserveError('message');
        Observer.Expect('message|text', 'Unhandled UI: Message Done.');
        Observer.Expect('message|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnHyperlink')]
    procedure Hyperlink_Handler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Hyperlink('https://example.com');
        Observer.Observe('handler', Seen);
        Observer.Expect('handler', 'hyperlink:https://example.com');
        Observer.Verify();
    end;

    [Test]
    procedure Hyperlink_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror Hyperlink('https://example.com');
        Observer.ObserveError('hyperlink');
        Observer.Expect('hyperlink|text', 'Unhandled UI: Hyperlink https://example.com');
        Observer.Expect('hyperlink|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnSend')]
    procedure Notification_Handler()
    var
        Observer: Codeunit "LT WS Observer";
        N: Notification;
    begin
        Seen := '';
        N.Message := 'note';
        Observer.Observe('sent', Format(N.Send()));
        Observer.Observe('handler', Seen);
        Observer.Expect('sent', 'Yes');
        Observer.Expect('handler', 'notification:note');
        Observer.Verify();
    end;

    [Test]
    procedure Notification_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
        N: Notification;
    begin
        N.Message := 'note';
        Observer.Observe('sent', Format(N.Send()));
        Observer.Expect('sent', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PageRun_ById()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror Page.Run(Page::"LT WS Card");
        Observer.ObserveError('page run');
        asserterror Page.RunModal(Page::"LT WS Card");
        Observer.ObserveError('page run modal');
        Observer.Expect('page run|text', 'Unhandled UI: Page 97881');
        Observer.Expect('page run|code', 'MissingUIHandler');
        Observer.Expect('page run modal|text', 'Unhandled UI: ModalPage 97881');
        Observer.Expect('page run modal|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_OpenUpdateClose()
    var
        Observer: Codeunit "LT WS Observer";
        D: Dialog;
    begin
        D.Open('working #1######');
        D.Update(1, 5);
        D.Close();
        Observer.Observe('dialog', 'returned');
        Observer.Expect('dialog', 'returned');
        Observer.Verify();
    end;

    [Test]
    procedure ReportRun_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Report.Run(Report::"LT WS Report");
        Observer.Observe('run', 'returned');
        Report.RunModal(Report::"LT WS Report");
        Observer.Observe('run modal', 'returned');
        Observer.Expect('run', 'returned');
        Observer.Expect('run modal', 'returned');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnReport')]
    procedure ReportRun_ReportHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Report.Run(Report::"LT WS Report");
        Observer.Observe('handler', Seen);
        Observer.Expect('handler', 'report');
        Observer.Verify();
    end;

    [Test]
    procedure ReportRunRequestPage_NoHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror if Report.RunRequestPage(Report::"LT WS Report") = '' then;
        Observer.ObserveError('run request page');
        Observer.Expect('run request page|text', 'The report request page cannot be used in background or server sessions.');
        Observer.Expect('run request page|code', 'ReportRequestPageScope');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Read()
    var
        Observer: Codeunit "LT WS Observer";
        S: Record Session;
    begin
        // The Error is reached only when the read finds a row; the failure then shows the row (corpus issue 2312).
        asserterror
        begin
            if S.IsEmpty() then;
            Error(SessionRowFacts());
        end;
        Observer.ObserveError('is empty');
        asserterror
        begin
            S.FindFirst();
            Error(SessionRowFacts());
        end;
        Observer.ObserveError('find first');
        Observer.Expect('is empty|text', 'The Active Session does not exist. Identification fields and values: Server Instance ID=''n'',Session ID=''n''');
        Observer.Expect('is empty|code', 'DB:RecordNotFound');
        Observer.Expect('find first|text', 'The Active Session does not exist. Identification fields and values: Server Instance ID=''n'',Session ID=''n''');
        Observer.Expect('find first|code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure ActiveSession_Read()
    var
        Observer: Codeunit "LT WS Observer";
        A: Record "Active Session";
    begin
        A.SetRange("Session ID", SessionId());
        // Observed only when a row is there, and first: Verify reports the first difference, so the failure shows the row (corpus issue 2312).
        if not A.IsEmpty() then
            Observer.Observe('row', SessionRowFacts());
        Observer.Observe('own row', Format(not A.IsEmpty()));
        Observer.Expect('own row', 'No');
        Observer.Verify();
    end;

    // The Active Session rows of this session id, for a failure message: when the row was written and by which server instance.
    local procedure SessionRowFacts() Facts: Text
    var
        Row: Record "Active Session";
        Age: Duration;
        AgeMs: BigInteger;
    begin
        Row.SetRange("Session ID", SessionId());
        if not Row.FindSet() then
            exit('no Active Session row for this session id');
        repeat
            Age := CurrentDateTime() - Row."Login Datetime";
            AgeMs := Age;
            Facts += StrSubstNo('[login %1, client type %2, server instance %3, current instance %4, ms since login %5]',
                Format(Row."Login Datetime", 0, 9), Row."Client Type", Format(Row."Server Instance ID", 0, 9), Format(ServiceInstanceId(), 0, 9),
                Format(AgeMs, 0, 9));
        until Row.Next() = 0;
    end;

    [ConfirmHandler]
    procedure OnConfirm(Question: Text[1024]; var Reply: Boolean)
    begin
        Seen += 'confirm:' + Question;
        Reply := true;
    end;

    [StrMenuHandler]
    procedure OnStrMenu(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Seen += 'strmenu:' + Options;
        Choice := 1;
    end;

    [MessageHandler]
    procedure OnMessage(Msg: Text[1024])
    begin
        Seen += 'message:' + Msg;
    end;

    [HyperlinkHandler]
    procedure OnHyperlink(Link: Text[1024])
    begin
        Seen += 'hyperlink:' + Link;
    end;

    [SendNotificationHandler]
    procedure OnSend(var N: Notification): Boolean
    begin
        Seen += 'notification:' + N.Message;
    end;

    [ReportHandler]
    procedure OnReport(var R: Report "LT WS Report")
    begin
        Seen += 'report';
    end;
}
