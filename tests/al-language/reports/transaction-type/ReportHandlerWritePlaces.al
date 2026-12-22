// Probe: table writes from places a [RequestPageHandler] reaches, SaveAs, an Update report and a TryFunction around the run
//   (AL Runner issue 11124, AL Runner pull request 11148)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-handler-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67931, codeunits 67931 (log), 67932 (seeding), 67933 and 67934 (isolated event and its
//   subscriber), reports 67931 (plain), 67932 (Snapshot), 67933 (Update), 67934 and 67935 (datasets for SaveAs), test codeunit 67935
// Every cell starts with row 1 'stored', committed. A request page handler logs "start", makes the call, closes with OK and logs "end".
//   "pending" cells insert row 5 'test' without Commit before the run.
// Observations: "raised", "text" and "code" of the error, "rows" (Id:Tag of every row, read inside the block for a run that returns, after
//   the rollback for one that raises), "order" of triggers, handler steps and writes ("wrote" follows an Insert); F also "try" (the value
//   of the TryFunction) with "try text" and "try code".
// A session started by the handler is not measured: a test of this app cannot start one (its test isolation is not Disabled). A RecordRef
//   Insert in the handler's own body is Handler_RecRefInsert of corpus pull request 2494.
// PREDICTED, not measured yet: A1, A2, A4 the subscriber's row is kept, A3 none, no error reaches the test. D1 and D2 raise DB:Ok, D3 and
//   D4 DB:TransActionIsReadOnly, D5 runs. E raises DB:BWTMissing. F: the handler raises and the TryFunction returns false. No prediction
//   for B.
// Every cell only observes (Observer.Finish()); nothing is expected.
// BC versions: 27, 28, 29 by CI

// local object: the rows the cells write.
table 67931 "RPT HWP Row"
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

// local object: the cell's call and the log of steps; a single instance, so it outlives the rollback.
codeunit 67931 "RPT HWP Log"
{
    SingleInstance = true;

    var
        CallName: Text;
        Steps: Text;

    procedure Set(NewCall: Text)
    begin
        CallName := NewCall;
        Steps := '';
    end;

    procedure Call(): Text
    begin
        exit(CallName);
    end;

    procedure Add(Step: Text)
    begin
        if Steps <> '' then
            Steps += ',';
        Steps += Step;
    end;

    procedure Reached(): Text
    begin
        exit(Steps);
    end;
}

// local object: the row every cell starts with, committed through a used Codeunit.Run.
codeunit 67932 "RPT HWP Seeder"
{
    trigger OnRun()
    var
        Row: Record "RPT HWP Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;
}

// local object: the isolated event the handler raises.
codeunit 67933 "RPT HWP Publisher"
{
    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnRaised()
    begin
    end;
}

// local object: the subscriber that inserts row 2.
codeunit 67934 "RPT HWP Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RPT HWP Publisher", 'OnRaised', '', false, false)]
    local procedure OnRaised()
    var
        Row: Record "RPT HWP Row";
        Log: Codeunit "RPT HWP Log";
    begin
        Log.Add('subscriber');
        Row.Id := 2;
        Row.Tag := 'subscriber';
        Row.Insert();
        Log.Add('wrote');
        if Log.Call() = 'PublishFail' then
            Error('subscriber failed');
    end;
}

// local object: a processing report with a request page.
report 67931 "RPT HWP Report"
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

        trigger OnOpenPage()
        begin
            Log.Add('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('query ' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.Add('close');
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPT HWP Log";
}

// local object: the same with TransactionType = Snapshot.
report 67932 "RPT HWP Snapshot Report"
{
    ProcessingOnly = true;
    TransactionType = Snapshot;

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

        trigger OnOpenPage()
        begin
            Log.Add('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('query ' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.Add('close');
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPT HWP Log";
}

// local object: the same with TransactionType = Update.
report 67933 "RPT HWP Update Report"
{
    ProcessingOnly = true;
    TransactionType = Update;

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

        trigger OnOpenPage()
        begin
            Log.Add('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('query ' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.Add('close');
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPT HWP Log";
}

// local object: a dataset report without a layout, TransactionType = Snapshot, for SaveAs.
report 67934 "RPT HWP Snapshot Dataset"
{
    UseRequestPage = false;
    TransactionType = Snapshot;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    trigger OnPreReport()
    var
        Row: Record "RPT HWP Row";
    begin
        Log.Add('pre');
        if Log.Call() <> 'PreInsert' then
            exit;
        Row.Id := 2;
        Row.Tag := 'prereport';
        Row.Insert();
        Log.Add('wrote');
    end;

    var
        Log: Codeunit "RPT HWP Log";
}

// local object: the same without TransactionType.
report 67935 "RPT HWP Plain Dataset"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    trigger OnPreReport()
    var
        Row: Record "RPT HWP Row";
    begin
        Log.Add('pre');
        if Log.Call() <> 'PreInsert' then
            exit;
        Row.Id := 2;
        Row.Tag := 'prereport';
        Row.Insert();
        Log.Add('wrote');
    end;

    var
        Log: Codeunit "RPT HWP Log";
}

codeunit 67935 "RPT HWP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Isolated_Run_Observed()
    // CLAIM: (A1) The handler raises an isolated event; its subscriber inserts a row (Report.Run).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Publish');
        Run('Run', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Isolated_RequestPage_Observed()
    // CLAIM: (A2) The same under Report.RunRequestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Publish');
        Run('RequestPage', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Isolated_Run_SubscriberFails_Observed()
    // CLAIM: (A3) The subscriber raises an Error after its Insert (Report.Run).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('PublishFail');
        Run('Run', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SnapshotHandler')]
    procedure Isolated_Snapshot_Observed()
    // CLAIM: (A4) The same as A1 from a report with TransactionType = Snapshot.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Publish');
        Run('Snapshot', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,MessageWrites')]
    procedure Message_Run_Observed()
    // CLAIM: (B1) The handler calls Message and the MessageHandler inserts a row (Report.Run).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Message');
        Run('Run', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,ConfirmWrites')]
    procedure Confirm_Run_Observed()
    // CLAIM: (B2) The handler calls Confirm and the ConfirmHandler inserts a row (Report.Run).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Confirm');
        Run('Run', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,StrMenuWrites')]
    procedure StrMenu_Run_Observed()
    // CLAIM: (B3) The handler calls StrMenu and the StrMenuHandler inserts a row (Report.Run).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('StrMenu');
        Run('Run', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,MessageWrites')]
    procedure Message_RequestPage_Observed()
    // CLAIM: (B4) B1 under Report.RunRequestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Message');
        Run('RequestPage', false, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Static_Pending_Observed()
    // CLAIM: (D1) Report.SaveAs (static, Xml) of a Snapshot report with a write of the test pending.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('None');
        Run('SaveAs', true, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Variable_Pending_Observed()
    // CLAIM: (D2) The same on a report variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('None');
        Run('SaveAsVar', true, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Static_PreReportInsert_Observed()
    // CLAIM: (D3) Report.SaveAs (static) of a Snapshot report that inserts in OnPreReport, nothing pending.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('PreInsert');
        Run('SaveAs', false, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Variable_PreReportInsert_Observed()
    // CLAIM: (D4) The same on a report variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('PreInsert');
        Run('SaveAsVar', false, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_NoTransactionType_Pending_Observed()
    // CLAIM: (D5) Control: Report.SaveAs of a report without TransactionType, a write of the test pending.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('None');
        Run('SaveAsPlain', true, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('UpdateHandler')]
    procedure Update_Run_Insert_Observed()
    // CLAIM: (E1) The handler of a report with TransactionType = Update inserts (Report.Run).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert');
        Run('Update', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('UpdateHandler')]
    procedure Update_RequestPage_Insert_Observed()
    // CLAIM: (E2) The same under Report.RunRequestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert');
        Run('UpdateRequestPage', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure TryOfTest_Insert_Observed()
    // CLAIM: (F1) Report.Run inside a used TryFunction of the test; the handler inserts.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert');
        Run('Try', false, Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure TryOfTest_LockTable_Observed()
    // CLAIM: (F2) The same, the handler calls LockTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('LockTable');
        Run('Try', false, Observer);
        Observer.Finish();
    end;

    var
        Log: Codeunit "RPT HWP Log";
        TryText: Text;
        TryCode: Text;

    // Every test starts here: the call of the cell, and row 1 'stored', committed.
    local procedure Initialize(Call: Text)
    begin
        Log.Set(Call);
        if not Codeunit.Run(Codeunit::"RPT HWP Seeder") then
            Error(GetLastErrorText());
    end;

    // The run inside asserterror, ended by an Error when it returns, so that both ways are read the same.
    local procedure Run(Mode: Text; Pending: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "RPT HWP Row";
        Raised: Text;
        ErrorText: Text;
        ErrorCode: Text;
        Listed: Text;
        Tried: Text;
    begin
        if Pending then begin
            Row.Id := 5;
            Row.Tag := 'test';
            Row.Insert();
        end;
        ClearLastError();
        asserterror begin
            Tried := Start(Mode);
            Listed := Rows();
            Error('cell done');
        end;
        if GetLastErrorText() = 'cell done' then
            Raised := 'No'
        else begin
            Raised := 'Yes';
            ErrorText := GetLastErrorText();
            ErrorCode := GetLastErrorCode();
            Listed := Rows();
        end;
        Observer.Observe('raised', Raised);
        Observer.Observe('text', ErrorText);
        Observer.Observe('code', ErrorCode);
        Observer.Observe('rows', Listed);
        Observer.Observe('order', Log.Reached());
        if Mode = 'Try' then begin
            Observer.Observe('try', Tried);
            Observer.Observe('try text', TryText);
            Observer.Observe('try code', TryCode);
        end;
    end;

    // The value of the TryFunction for Mode Try, else empty.
    local procedure Start(Mode: Text): Text
    var
        SnapshotDataset: Report "RPT HWP Snapshot Dataset";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Parameters: Text;
    begin
        TempBlob.CreateOutStream(OutStr);
        TryText := '';
        TryCode := '';
        case Mode of
            'Run':
                Report.Run(Report::"RPT HWP Report");
            'RequestPage':
                Parameters := Report.RunRequestPage(Report::"RPT HWP Report");
            'Snapshot':
                Report.Run(Report::"RPT HWP Snapshot Report");
            'Update':
                Report.Run(Report::"RPT HWP Update Report");
            'UpdateRequestPage':
                Parameters := Report.RunRequestPage(Report::"RPT HWP Update Report");
            'SaveAs':
                Report.SaveAs(Report::"RPT HWP Snapshot Dataset", '', ReportFormat::Xml, OutStr);
            'SaveAsVar':
                SnapshotDataset.SaveAs('', ReportFormat::Xml, OutStr);
            'SaveAsPlain':
                Report.SaveAs(Report::"RPT HWP Plain Dataset", '', ReportFormat::Xml, OutStr);
            'Try':
                begin
                    if TryRun() then
                        exit('Yes');
                    TryText := GetLastErrorText();
                    TryCode := GetLastErrorCode();
                    exit('No');
                end;
        end;
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"RPT HWP Report");
    end;

    local procedure Rows(): Text
    var
        Row: Record "RPT HWP Row";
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

    [RequestPageHandler]
    procedure PlainHandler(var RequestPage: TestRequestPage "RPT HWP Report")
    var
        Row: Record "RPT HWP Row";
        Publisher: Codeunit "RPT HWP Publisher";
    begin
        Log.Add('start');
        case Log.Call() of
            'Publish', 'PublishFail':
                Publisher.Raise();
            'Message':
                Message('hwp');
            'Confirm':
                if Confirm('hwp?') then;
            'StrMenu':
                if StrMenu('a,b') = 0 then;
            'Insert':
                begin
                    Row.Id := 2;
                    Row.Tag := 'handler';
                    Row.Insert();
                    Log.Add('wrote');
                end;
            'LockTable':
                begin
                    Row.LockTable();
                    Row.Get(1);
                    Log.Add('locked');
                end;
        end;
        RequestPage.OK().Invoke();
        Log.Add('end');
    end;

    [RequestPageHandler]
    procedure SnapshotHandler(var RequestPage: TestRequestPage "RPT HWP Snapshot Report")
    var
        Publisher: Codeunit "RPT HWP Publisher";
    begin
        Log.Add('start');
        Publisher.Raise();
        RequestPage.OK().Invoke();
        Log.Add('end');
    end;

    [RequestPageHandler]
    procedure UpdateHandler(var RequestPage: TestRequestPage "RPT HWP Update Report")
    var
        Row: Record "RPT HWP Row";
    begin
        Log.Add('start');
        Row.Id := 2;
        Row.Tag := 'handler';
        Row.Insert();
        Log.Add('wrote');
        RequestPage.OK().Invoke();
        Log.Add('end');
    end;

    [MessageHandler]
    procedure MessageWrites(Msg: Text[1024])
    var
        Row: Record "RPT HWP Row";
    begin
        Log.Add('message');
        Row.Id := 3;
        Row.Tag := 'message';
        Row.Insert();
        Log.Add('wrote');
    end;

    [ConfirmHandler]
    procedure ConfirmWrites(Question: Text[1024]; var Reply: Boolean)
    var
        Row: Record "RPT HWP Row";
    begin
        Log.Add('confirm');
        Reply := true;
        Row.Id := 3;
        Row.Tag := 'confirm';
        Row.Insert();
        Log.Add('wrote');
    end;

    [StrMenuHandler]
    procedure StrMenuWrites(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    var
        Row: Record "RPT HWP Row";
    begin
        Log.Add('strmenu');
        Choice := 1;
        Row.Id := 3;
        Row.Tag := 'strmenu';
        Row.Insert();
        Log.Add('wrote');
    end;
}
