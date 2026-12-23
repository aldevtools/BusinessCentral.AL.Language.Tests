// Probe: writes reached from a [RequestPageHandler] of a report a test runs, through other handlers and through an isolated event inside a
//   TryFunction (AL Runner issue 11124)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-handler-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67936, codeunits 67936 (log), 67937 (seeding), 67938 and 67939 (isolated event and its
//   subscriber), report 67936, page 67936, test codeunit 67940
// Every cell starts with row 1 'stored', committed. The request page handler makes the call and closes with OK.
// Readings: one value per cell: whether the run raised, the error code and text, every row (Id:Tag), and for T the TryFunction's value with
//   its error code and text ("-" where it is not used).
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every cell except T6 and T7. T1, T2, T3 and T5: the
//   used TryFunction refuses the subscriber's write as outside a report, the isolation swallows the error (the TryFunction returns true,
//   TryFunctionWrite stays readable), and the name in the text is the caller of the procedure that uses the TryFunction. T4 keeps the row.
//   N1 to N6 raise DB:BWTMissing and write nothing.
// PREDICTED, not measured yet: T6 and T7, in a test with TransactionModel::None. T6 as T5; T7 (the result not used) keeps the row.
// BC versions: 27, 28, 29 by CI

// local object: the rows the cells write.
table 67936 "RPT HRW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the cell's call and the value of its TryFunction; a single instance, so it outlives the rollback.
codeunit 67936 "RPT HRW Log"
{
    SingleInstance = true;

    var
        CallName: Text;
        Tried: Text;
        TriedCode: Text;
        TriedText: Text;

    procedure Set(NewCall: Text)
    begin
        CallName := NewCall;
        Tried := '';
        TriedCode := '';
        TriedText := '';
    end;

    procedure Call(): Text
    begin
        exit(CallName);
    end;

    procedure SetTry(Value: Text; ErrorCode: Text; ErrorText: Text)
    begin
        Tried := Value;
        TriedCode := ErrorCode;
        TriedText := ErrorText;
    end;

    procedure TryReading(): Text
    begin
        if Tried = '' then
            exit('');
        exit('; try=' + Tried + '; try code=' + TriedCode + '; try text=' + TriedText);
    end;
}

// local object: the row every cell starts with, committed through a used Codeunit.Run.
codeunit 67937 "RPT HRW Seeder"
{
    trigger OnRun()
    var
        Row: Record "RPT HRW Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;
}

// local object: the isolated event a TryFunction raises.
codeunit 67938 "RPT HRW Publisher"
{
    procedure Raise()
    begin
        OnRaised();
    end;

    [InternalEvent(false, true)]
    local procedure OnRaised()
    begin
    end;
}

// local object: the subscriber that writes.
codeunit 67939 "RPT HRW Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RPT HRW Publisher", 'OnRaised', '', false, false)]
    local procedure OnRaised()
    var
        Row: Record "RPT HRW Row";
        Log: Codeunit "RPT HRW Log";
    begin
        if Log.Call() = 'TryModify' then begin
            Row.Get(1);
            Row.Tag := 'modified';
            Row.Modify();
        end else begin
            Row.Id := 2;
            Row.Tag := 'subscriber';
            Row.Insert();
        end;
    end;
}

// local object: a processing report with a request page.
report 67936 "RPT HRW Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
        }
    }
}

// local object: the page N5 and N6 run.
page 67936 "RPT HRW Card"
{
    PageType = Card;
    SourceTable = "RPT HRW Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
        }
    }
}

codeunit 67940 "RPT HRW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerUsedTryIsolatedInsert_WritesNothing()
    // CLAIM: (T1) Report.Run: the handler uses the result of its own TryFunction, which raises an isolated event whose subscriber inserts:
    //   the TryFunction returns true, nothing is written, and the swallowed TryFunctionWrite stays readable, naming PlainHandler.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryInsert');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored; try=Yes; try code=TryFunctionWrite; try text=Call to the function ''INSERT'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_RunRequestPage_HandlerUsedTryIsolatedInsert_WritesNothing()
    // CLAIM: (T2) The same under Report.RunRequestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryInsert');
        Run('RequestPage', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored; try=Yes; try code=TryFunctionWrite; try text=Call to the function ''INSERT'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerUsedTryIsolatedModify_WritesNothing()
    // CLAIM: (T3) The same as T1 with a Modify of the row the test committed: the TryFunction returns true and the row is unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryModify');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored; try=Yes; try code=TryFunctionWrite; try text=Call to the function ''MODIFY'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerUnusedTryIsolatedInsert_KeepsRow()
    // CLAIM: (T4) Control: as T1, but the result of the TryFunction is not used: the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('PlainTryInsert');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored,2:subscriber; try=-; try code=; try text=');
        Observer.Verify();
    end;

    [Test]
    procedure Test_UsedTryIsolatedInsert_WritesNothing()
    // CLAIM: (T5) Control: the same used TryFunction and isolated event called in the test, no report: the TryFunction returns true,
    //   nothing is written; the name in the text is Start, the caller of the procedure that uses the TryFunction.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryInsert');
        Run('Direct', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored; try=Yes; try code=TryFunctionWrite; try text=Call to the function ''INSERT'' is not allowed inside the call to ''Start'' when it is used as a TryFunction.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,SendWrites')]
    procedure Report_Run_HandlerSendsNotification_RaisesNoTransaction()
    // CLAIM: (N1) Report.Run: the handler sends a Notification and the SendNotificationHandler inserts: raises that no transaction is
    //   started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Send');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,SendWrites')]
    procedure Report_RunRequestPage_HandlerSendsNotification_RaisesNoTransaction()
    // CLAIM: (N2) The same under Report.RunRequestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Send');
        Run('RequestPage', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,LinkWrites')]
    procedure Report_Run_HandlerHyperlink_RaisesNoTransaction()
    // CLAIM: (N3) The handler calls Hyperlink and the HyperlinkHandler inserts: raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Hyperlink');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,SendOnly,RecallWrites')]
    procedure Report_Run_HandlerRecallsNotification_RaisesNoTransaction()
    // CLAIM: (N4) The handler sends and recalls a Notification and the RecallNotificationHandler inserts: raises that no transaction is
    //   started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Recall');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,ModalWrites')]
    procedure Report_Run_HandlerRunsPageModally_RaisesNoTransaction()
    // CLAIM: (N5) The handler runs a page modally and the ModalPageHandler inserts: raises that no transaction is started; nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('RunModal');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,PageWrites')]
    procedure Report_Run_HandlerRunsPage_RaisesNoTransaction()
    // CLAIM: (N6) The handler calls Page.Run and the PageHandler inserts: raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('PageRun');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure Test_NoTransactionUsedTryIsolatedInsert_WritesNothing()
    // CLAIM: (T6) As T5 in a test with TransactionModel::None: the TryFunction returns true, nothing is written and the swallowed
    //   TryFunctionWrite names Start.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryInsert');
        Run('Direct', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored; try=Yes; try code=TryFunctionWrite; try text=Call to the function ''INSERT'' is not allowed inside the call to ''Start'' when it is used as a TryFunction.');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure Test_NoTransactionUnusedTryIsolatedInsert_KeepsRow()
    // CLAIM: (T7) As T6 with the result of the TryFunction not used: the row is kept, no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('PlainTryInsert');
        Run('DirectUnused', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; rows=1:stored,2:subscriber; try=-; try code=; try text=');
        Observer.Verify();
    end;

    var
        Log: Codeunit "RPT HRW Log";

    // Every test starts here: the call of the cell, and row 1 'stored', committed.
    local procedure Initialize(Call: Text)
    begin
        Log.Set(Call);
        if not Codeunit.Run(Codeunit::"RPT HRW Seeder") then
            Error(GetLastErrorText());
    end;

    // The run inside asserterror, ended by an Error when it returns, so that both ways are read the same.
    local procedure Run(Mode: Text; var Observer: Codeunit "Probe Observer")
    var
        Reading: Text;
        Listed: Text;
    begin
        ClearLastError();
        asserterror begin
            Start(Mode);
            Listed := Rows();
            Error('cell done');
        end;
        if GetLastErrorText() = 'cell done' then
            Reading := 'raised=No; code=; text=; rows=' + Listed
        else
            Reading := 'raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText() + '; rows=' + Rows();
        Observer.Observe('reading', Reading + Log.TryReading());
    end;

    local procedure Start(Mode: Text)
    var
        Parameters: Text;
    begin
        case Mode of
            'Run':
                Report.Run(Report::"RPT HRW Report");
            'RequestPage':
                Parameters := Report.RunRequestPage(Report::"RPT HRW Report");
            'Direct':
                UseTry();
            'DirectUnused':
                begin
                    TryRaise();
                    Log.SetTry('-', '', '');
                end;
        end;
    end;

    // The used TryFunction, with its value and its error.
    local procedure UseTry()
    begin
        ClearLastError();
        if TryRaise() then
            Log.SetTry('Yes', GetLastErrorCode(), GetLastErrorText())
        else
            Log.SetTry('No', GetLastErrorCode(), GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRaise()
    var
        Publisher: Codeunit "RPT HRW Publisher";
    begin
        Publisher.Raise();
    end;

    local procedure Rows(): Text
    var
        Row: Record "RPT HRW Row";
        Listed: Text;
    begin
        if Row.FindSet() then
            repeat
                if Listed <> '' then
                    Listed += ',';
                Listed += Format(Row.Id) + ':' + Row.Tag;
            until Row.Next() = 0;
        exit(Listed);
    end;

    local procedure InsertRow(Tag: Text[30])
    var
        Row: Record "RPT HRW Row";
    begin
        Row.Id := 2;
        Row.Tag := Tag;
        Row.Insert();
    end;

    [RequestPageHandler]
    procedure PlainHandler(var RequestPage: TestRequestPage "RPT HRW Report")
    var
        Sent: Notification;
    begin
        case Log.Call() of
            'TryInsert', 'TryModify':
                UseTry();
            'PlainTryInsert':
                begin
                    TryRaise();
                    Log.SetTry('-', '', '');
                end;
            'Send':
                begin
                    Sent.Message('hwp');
                    Sent.Send();
                end;
            'Recall':
                begin
                    Sent.Id := CreateGuid();
                    Sent.Message('hwp');
                    Sent.Send();
                    Sent.Recall();
                end;
            'Hyperlink':
                Hyperlink('https://example.com');
            'RunModal':
                Page.RunModal(Page::"RPT HRW Card");
            'PageRun':
                Page.Run(Page::"RPT HRW Card");
        end;
        RequestPage.OK().Invoke();
    end;

    [SendNotificationHandler]
    procedure SendWrites(var Sent: Notification): Boolean
    begin
        InsertRow('send');
        exit(true);
    end;

    [SendNotificationHandler]
    procedure SendOnly(var Sent: Notification): Boolean
    begin
        exit(true);
    end;

    [RecallNotificationHandler]
    procedure RecallWrites(var Sent: Notification): Boolean
    begin
        InsertRow('recall');
        exit(true);
    end;

    [HyperlinkHandler]
    procedure LinkWrites(Url: Text[1024])
    begin
        InsertRow('hyperlink');
    end;

    [ModalPageHandler]
    procedure ModalWrites(var Card: TestPage "RPT HRW Card")
    begin
        InsertRow('modalpage');
        Card.OK().Invoke();
    end;

    [PageHandler]
    procedure PageWrites(var Card: TestPage "RPT HRW Card")
    begin
        InsertRow('page');
    end;
}
