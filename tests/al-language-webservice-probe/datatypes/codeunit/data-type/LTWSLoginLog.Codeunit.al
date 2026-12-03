// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application
// Scope: in-scope
// Fixtures used: LT WS Observer (codeunit 97890, WsObserver.al); own objects 97880-97882 (WsSessionDialogs.al), 97884-97889 and
//   97893-97898 (LT WS ...)
// Probe: the neighbors of the cells in WsSessionDialogs.al, for the `--no-client` option of al-runner (al-runner issues 8154,
//   8158 and 8028; review round 1 of al-runner PR 8163), run in the same web-service session. Measured on BC 27.5, 28.5 and
//   29.0 on Linux, the same on all three:
//   - OnCompanyOpenCompleted is raised in the web-service session and sees GuiAllowed false, CurrentClientType ODataV4 and
//     DefaultClientType Windows; the test codeunit's OnRun sees the same; DefaultClientType in a test method is Windows.
//   - Confirm and Message call their bound handlers inside Codeunit.Run, a TryFunction and an event subscriber.
//   - A Message that no handler takes makes `Codeunit.Run` and a TryFunction return false, with "Unhandled UI: Message <text>"
//     as the last error.
//   - Report.RunModal of the measured report calls a bound ReportHandler.
//   - Report.Run and Report.RunModal after an Insert (a write transaction is open) fail with "An error occurred and the
//     transaction is stopped. Contact your administrator or partner for further assistance." (code DB:Ok).
//   - Report.Run of reports that differ from report 97882 in one fact (SaveValues, a column, UseTemporary, request page
//     Caption and SourceTable, a global variable and a procedure) returns.
// How to run: as WsSessionDialogs.al (job "BC WebService" of ci.yml).
// BC versions: 27, 28, 29

report 97884 "LT WS Report SaveValues"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT WS Row") { }
    }
    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content) { }
        }
    }
}

report 97885 "LT WS Report Column"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT WS Row")
        {
            column(No; "No.") { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content) { }
        }
    }
}

report 97886 "LT WS Report Temp Item"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT WS Row")
        {
            UseTemporary = true;
        }
    }
    requestpage
    {
        layout
        {
            area(Content) { }
        }
    }
}

report 97887 "LT WS Report Page Props"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT WS Row") { }
    }
    requestpage
    {
        Caption = 'Ask';
        SourceTable = "LT WS Row";

        layout
        {
            area(Content) { }
        }
    }
}

report 97888 "LT WS Report Global"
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

    var
        Counter: Integer;

    procedure SetCounter(Value: Integer)
    begin
        Counter := Value;
    end;
}

// What login code and the test codeunit's OnRun saw: kept for the session, read by the tests.
codeunit 97889 "LT WS Login Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(Entry: Text)
    begin
        Log += Entry + ';';
    end;

    procedure Get(): Text
    begin
        exit(Log);
    end;
}

codeunit 97893 "LT WS Login Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompanyOpenCompleted()
    var
        LoginLog: Codeunit "LT WS Login Log";
    begin
        LoginLog.Add(StrSubstNo('login gui=%1 ct=%2 default=%3', GuiAllowed(), CurrentClientType(), DefaultClientType()));
    end;
}

codeunit 97894 "LT WS Dialog Runner"
{
    trigger OnRun()
    begin
        if Confirm('In Codeunit.Run?') then;
        Message('In Codeunit.Run.');
    end;
}

codeunit 97895 "LT WS Message Runner"
{
    trigger OnRun()
    begin
        Message('Unhandled in Codeunit.Run.');
    end;
}

codeunit 97896 "LT WS Publisher"
{
    procedure Raise()
    begin
        OnDialogEvent();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnDialogEvent()
    begin
    end;
}

codeunit 97897 "LT WS Dialog Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT WS Publisher", 'OnDialogEvent', '', false, false)]
    local procedure OnDialogEvent()
    begin
        if Confirm('In a subscriber?') then;
        Message('In a subscriber.');
    end;
}

codeunit 97898 "LT WS Session Neighbors"
{
    Subtype = Test;

    var
        Seen: Text;

    trigger OnRun()
    var
        LoginLog: Codeunit "LT WS Login Log";
    begin
        LoginLog.Add(StrSubstNo('onrun gui=%1 ct=%2 default=%3', GuiAllowed(), CurrentClientType(), DefaultClientType()));
    end;

    [Test]
    procedure Login_ClientTypes()
    var
        Observer: Codeunit "LT WS Observer";
        LoginLog: Codeunit "LT WS Login Log";
    begin
        // The first entry of each kind (empty when BC raised no OnCompanyOpenCompleted or ran no OnRun in this session). How often
        // OnRun ran depends on the test runner (finding the test methods runs the codeunit too), so only the first entry counts.
        Observer.Observe('login', FirstEntry(LoginLog.Get(), 'login '));
        Observer.Observe('onrun', FirstEntry(LoginLog.Get(), 'onrun '));
        Observer.Observe('default client type', Format(DefaultClientType()));
        Observer.Expect('login', 'login gui=No ct=ODataV4 default=Windows');
        Observer.Expect('onrun', 'onrun gui=No ct=ODataV4 default=Windows');
        Observer.Expect('default client type', 'Windows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnConfirm,OnMessage')]
    procedure Dialogs_InCodeunitRun()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Observer.Observe('run', Format(Codeunit.Run(Codeunit::"LT WS Dialog Runner")));
        Observer.Observe('handler', Seen);
        Observer.Expect('run', 'Yes');
        Observer.Expect('handler', 'confirm:In Codeunit.Run?;message:In Codeunit.Run.;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnConfirm,OnMessage')]
    procedure Dialogs_InTryFunction()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Observer.Observe('try', Format(TryDialogs()));
        Observer.Observe('handler', Seen);
        Observer.Expect('try', 'Yes');
        Observer.Expect('handler', 'confirm:In a TryFunction?;message:In a TryFunction.;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnConfirm,OnMessage')]
    procedure Dialogs_InSubscriber()
    var
        Observer: Codeunit "LT WS Observer";
        Publisher: Codeunit "LT WS Publisher";
    begin
        Seen := '';
        Publisher.Raise();
        Observer.Observe('handler', Seen);
        Observer.Expect('handler', 'confirm:In a subscriber?;message:In a subscriber.;');
        Observer.Verify();
    end;

    [Test]
    procedure MessageUnhandled_InCodeunitRun()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Observer.Observe('run', Format(Codeunit.Run(Codeunit::"LT WS Message Runner")));
        Observer.Observe('last error', GetLastErrorText());
        Observer.Expect('run', 'No');
        Observer.Expect('last error', 'Unhandled UI: Message Unhandled in Codeunit.Run.');
        Observer.Verify();
    end;

    [Test]
    procedure MessageUnhandled_InTryFunction()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Observer.Observe('try', Format(TryMessage()));
        Observer.Observe('last error', GetLastErrorText());
        Observer.Expect('try', 'No');
        Observer.Expect('last error', 'Unhandled UI: Message Unhandled in a TryFunction.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OnReport')]
    procedure ReportRunModal_ReportHandler()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Seen := '';
        Report.RunModal(Report::"LT WS Report");
        Observer.Observe('handler', Seen);
        Observer.Expect('handler', 'report;');
        Observer.Verify();
    end;

    [Test]
    procedure ReportRun_InWriteTransaction()
    var
        Observer: Codeunit "LT WS Observer";
        Row: Record "LT WS Row";
    begin
        Row."No." := 'RUN';
        Row.Insert();
        asserterror RunAndFail(Report::"LT WS Report");
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('run|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ReportRunModal_InWriteTransaction()
    var
        Observer: Codeunit "LT WS Observer";
        Row: Record "LT WS Row";
    begin
        Row."No." := 'MODAL';
        Row.Insert();
        asserterror RunModalAndFail(Report::"LT WS Report");
        Observer.ObserveError('run modal');
        Observer.Expect('run modal|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('run modal|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure ReportNeighbors_Run()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        asserterror RunAndFail(Report::"LT WS Report SaveValues");
        Observer.ObserveError('save values');
        asserterror RunAndFail(Report::"LT WS Report Column");
        Observer.ObserveError('column');
        asserterror RunAndFail(Report::"LT WS Report Temp Item");
        Observer.ObserveError('temp item');
        asserterror RunAndFail(Report::"LT WS Report Page Props");
        Observer.ObserveError('page props');
        asserterror RunAndFail(Report::"LT WS Report Global");
        Observer.ObserveError('global');
        Observer.Expect('save values|text', 'returned');
        Observer.Expect('save values|code', 'Dialog');
        Observer.Expect('column|text', 'returned');
        Observer.Expect('column|code', 'Dialog');
        Observer.Expect('temp item|text', 'returned');
        Observer.Expect('temp item|code', 'Dialog');
        Observer.Expect('page props|text', 'returned');
        Observer.Expect('page props|code', 'Dialog');
        Observer.Expect('global|text', 'returned');
        Observer.Expect('global|code', 'Dialog');
        Observer.Verify();
    end;

    local procedure FirstEntry(Log: Text; Prefix: Text): Text
    var
        Entry: Text;
    begin
        foreach Entry in Log.Split(';') do
            if Entry.StartsWith(Prefix) then
                exit(Entry);
        exit('');
    end;

    // Runs report `Id`, then raises a marker error: the observed error is BC's when the run failed, `returned` when it returned.
    local procedure RunAndFail(Id: Integer)
    begin
        Report.Run(Id);
        Error('returned');
    end;

    local procedure RunModalAndFail(Id: Integer)
    begin
        Report.RunModal(Id);
        Error('returned');
    end;

    [TryFunction]
    local procedure TryDialogs()
    begin
        if Confirm('In a TryFunction?') then;
        Message('In a TryFunction.');
    end;

    [TryFunction]
    local procedure TryMessage()
    begin
        Message('Unhandled in a TryFunction.');
    end;

    [ConfirmHandler]
    procedure OnConfirm(Question: Text[1024]; var Reply: Boolean)
    begin
        Seen += 'confirm:' + Question + ';';
        Reply := true;
    end;

    [MessageHandler]
    procedure OnMessage(Msg: Text[1024])
    begin
        Seen += 'message:' + Msg + ';';
    end;

    [ReportHandler]
    procedure OnReport(var R: Report "LT WS Report")
    begin
        Seen += 'report;';
    end;
}
