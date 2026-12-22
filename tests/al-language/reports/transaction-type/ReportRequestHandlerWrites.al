// Probe: table writes in the [RequestPageHandler] of a report without a TransactionType that a test runs (AL Runner issue 11124)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-handler-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67764, report 67767, test codeunit 67764, codeunits 67765 (log), 67766 (seeding) and 67770 (the Insert)
// ReportSnapshotWritePlaces.al measured one cell of this: Insert, no open transaction, OK, raises DB:BWTMissing.
// Every cell starts with row 1 'stored'. The handler logs "start", makes the call, closes the page and logs "end".
//   Call: Insert (row 2 'handler'), Modify (row 1 to 'modified'), Delete (row 1), InsertCommit, Commit, Read (the control), AssertedInsert
//     (the Insert inside asserterror in the handler; the log gets "caught" and the error code). With no open transaction only, also: OnValidate
//     (an Insert in a request page control's OnValidate, by SetValue), QueryClose and ClosePage (an Insert in that trigger, the log gets
//     "wrote"), CodeunitRun, CodeunitRunUsed, TryFunction (an Insert there) and ModifyAll.
//   Transaction: None (committed before the run); OpenRun and OpenRunModal (the test inserted row 5 'test' without Commit; Report.Run or
//     Report.RunModal).
//   Close: Ok, Cancel, HandlerError (Error() after the call), VetoOnce (OK, and OnQueryClosePage answers false the first time).
//   AutoRollback and NoTransaction are the TransactionModel of the test; under AutoRollback nothing is committed before the run.
// Observations: "raised" whether the run raised, "text" and "code" of the error, "rows" (Id:Tag of every row, read inside the block for a run
//   that returns, after the rollback for one that raises), and "order" of the triggers and handler steps.
// PREDICTED, not measured yet: the None cells that write. The others only observe (Observer.Finish()); nothing is expected of them.
// BC versions: 27, 28, 29 by CI

// local object: the rows the cells write.
table 67764 "LT RHW Row"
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

// local object: the cell's call and close, and the log of steps; a single instance, so it outlives the rollback.
codeunit 67765 "LT RHW Log"
{
    SingleInstance = true;

    var
        CallName: Text;
        CloseName: Text;
        Steps: Text;
        Queries: Integer;

    procedure Set(NewCall: Text; NewClose: Text)
    begin
        CallName := NewCall;
        CloseName := NewClose;
        Steps := '';
        Queries := 0;
    end;

    procedure Call(): Text
    begin
        exit(CallName);
    end;

    procedure Close(): Text
    begin
        exit(CloseName);
    end;

    procedure Add(Step: Text)
    begin
        if Steps <> '' then
            Steps += ',';
        Steps += Step;
    end;

    // False on the first query of a VetoOnce cell.
    procedure AllowClose(): Boolean
    begin
        Queries += 1;
        exit((CloseName <> 'VetoOnce') or (Queries > 1));
    end;

    procedure Reached(): Text
    begin
        exit(Steps);
    end;
}

// local object: the row every cell starts with, committed through a used Codeunit.Run.
codeunit 67766 "LT RHW Seeder"
{
    trigger OnRun()
    var
        Row: Record "LT RHW Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;
}

// local object: the report: a request page that logs its triggers.
report 67767 "LT RHW Report"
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
            area(Content)
            {
                field(Entry; EntryValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        WriteAt('OnValidate');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Allow: Boolean;
        begin
            Allow := Log.AllowClose();
            Log.Add('query ' + Format(CloseAction) + ' ' + Format(Allow));
            WriteAt('QueryClose');
            exit(Allow);
        end;

        trigger OnClosePage()
        begin
            Log.Add('close');
            WriteAt('ClosePage');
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
        Log: Codeunit "LT RHW Log";
        EntryValue: Text;

    local procedure WriteAt(Place: Text)
    var
        Row: Record "LT RHW Row";
    begin
        if Log.Call() <> Place then
            exit;
        Row.Id := 2;
        Row.Tag := 'handler';
        Row.Insert();
        Log.Add('wrote');
    end;
}

// local object: the Insert of row 2 in a codeunit of its own.
codeunit 67770 "LT RHW Inserter"
{
    trigger OnRun()
    var
        Row: Record "LT RHW Row";
    begin
        Row.Id := 2;
        Row.Tag := 'handler';
        Row.Insert();
    end;
}

codeunit 67764 "LT RHW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_Ok_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, OK: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_Ok_Observed()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRunModal_Ok_Observed()
    // CLAIM: Insert in the handler, a write of the test pending, Report.RunModal, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_None_Ok_RaisesNoTransaction()
    // CLAIM: Modify in the handler, no open transaction, OK: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_OpenRun_Ok_Observed()
    // CLAIM: Modify in the handler, a write of the test pending, Report.Run, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_OpenRunModal_Ok_Observed()
    // CLAIM: Modify in the handler, a write of the test pending, Report.RunModal, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Delete_None_Ok_RaisesNoTransaction()
    // CLAIM: Delete in the handler, no open transaction, OK: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Delete', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Delete_OpenRun_Ok_Observed()
    // CLAIM: Delete in the handler, a write of the test pending, Report.Run, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Delete', 'Ok');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Delete_OpenRunModal_Ok_Observed()
    // CLAIM: Delete in the handler, a write of the test pending, Report.RunModal, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Delete', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_Ok_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, OK: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_Ok_Observed()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Ok');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRunModal_Ok_Observed()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.RunModal, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Commit_None_Ok_Observed()
    // CLAIM: Commit in the handler, no open transaction, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Commit', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Commit_OpenRun_Ok_Observed()
    // CLAIM: Commit in the handler, a write of the test pending, Report.Run, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Commit', 'Ok');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Commit_OpenRunModal_Ok_Observed()
    // CLAIM: Commit in the handler, a write of the test pending, Report.RunModal, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Commit', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Read_None_Ok_Observed()
    // CLAIM: Read in the handler, no open transaction, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Read', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Read_OpenRun_Ok_Observed()
    // CLAIM: Read in the handler, a write of the test pending, Report.Run, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Read', 'Ok');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Read_OpenRunModal_Ok_Observed()
    // CLAIM: Read in the handler, a write of the test pending, Report.RunModal, OK: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Read', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_Cancel_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, Cancel: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Cancel');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_Cancel_Observed()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, Cancel: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Cancel');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_HandlerError_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, an Error() in the handler after it: raises that no transaction is started, nothing
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'HandlerError');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_HandlerError_Observed()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, an Error() in the handler after it: what the run raises,
    //   leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'HandlerError');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_VetoOnce_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, OK with OnQueryClosePage answering false once: raises that no transaction is
    //   started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'VetoOnce');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_VetoOnce_Observed()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, OK with OnQueryClosePage answering false once: what the run
    //   raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'VetoOnce');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_Cancel_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, Cancel: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Cancel');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_Cancel_Observed()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, Cancel: what the run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Cancel');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_HandlerError_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, an Error() in the handler after it: raises that no transaction is started,
    //   nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'HandlerError');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_HandlerError_Observed()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, an Error() in the handler after it: what the run raises,
    //   leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'HandlerError');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_VetoOnce_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, OK with OnQueryClosePage answering false once: raises that no transaction is
    //   started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'VetoOnce');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_VetoOnce_Observed()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, OK with OnQueryClosePage answering false once: what the
    //   run raises, leaves and triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'VetoOnce');
        Run('OpenRun', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_AssertedInsert_None_Ok_Observed()
    // CLAIM: The Insert inside asserterror in the handler, no open transaction: whether it is caught and how the run ends.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('AssertedInsert', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Handler_Insert_AutoRollback_Ok_Observed()
    // CLAIM: Insert in the handler of a test with TransactionModel::AutoRollback.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeUncommitted('Insert', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure Handler_Insert_NoTransaction_Ok_Observed()
    // CLAIM: Insert in the handler of a test with TransactionModel::None.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_OnValidate_None_Ok_Observed()
    // CLAIM: No open transaction: an Insert in a request page control's OnValidate, run by SetValue.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('OnValidate', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_QueryClose_None_Ok_Observed()
    // CLAIM: No open transaction: an Insert in the request page's OnQueryClosePage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('QueryClose', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_ClosePage_None_Ok_Observed()
    // CLAIM: No open transaction: an Insert in the request page's OnClosePage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ClosePage', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRun_None_Ok_Observed()
    // CLAIM: No open transaction: an Insert in a codeunit the handler runs with a statement Codeunit.Run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRun', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRunUsed_None_Ok_Observed()
    // CLAIM: No open transaction: the same with the result of Codeunit.Run used.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRunUsed', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TryFunction_None_Ok_Observed()
    // CLAIM: No open transaction: an Insert in a [TryFunction] the handler calls.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryFunction', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_ModifyAll_None_Ok_Observed()
    // CLAIM: No open transaction: ModifyAll in the handler.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ModifyAll', 'Ok');
        Run('None', Observer);
        Observer.Finish();
    end;

    var
        Log: Codeunit "LT RHW Log";

    // Every test starts here: the call and close of the cell, and row 1 'stored', committed.
    local procedure Initialize(Call: Text; Close: Text)
    begin
        Log.Set(Call, Close);
        if not Codeunit.Run(Codeunit::"LT RHW Seeder") then
            Error(GetLastErrorText());
    end;

    // The same without a commit, which TransactionModel::AutoRollback does not allow.
    local procedure InitializeUncommitted(Call: Text; Close: Text)
    var
        Row: Record "LT RHW Row";
    begin
        Log.Set(Call, Close);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;

    // The run inside asserterror, ended by an Error when it returns, so that both ways are read the same.
    local procedure Run(Mode: Text; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RHW Row";
        Raised: Text;
        ErrorText: Text;
        ErrorCode: Text;
        Listed: Text;
    begin
        if Mode <> 'None' then begin
            Row.Id := 5;
            Row.Tag := 'test';
            Row.Insert();
        end;
        ClearLastError();
        asserterror begin
            if Mode = 'OpenRunModal' then
                Report.RunModal(Report::"LT RHW Report")
            else
                Report.Run(Report::"LT RHW Report");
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
    end;

    local procedure Rows(): Text
    var
        Row: Record "LT RHW Row";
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

    local procedure InsertRow()
    var
        Row: Record "LT RHW Row";
    begin
        Row.Id := 2;
        Row.Tag := 'handler';
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryInsertRow()
    begin
        InsertRow();
    end;

    [RequestPageHandler]
    procedure WriteInHandler(var RequestPage: TestRequestPage "LT RHW Report")
    var
        Row: Record "LT RHW Row";
    begin
        Log.Add('start');
        case Log.Call() of
            'Insert':
                InsertRow();
            'Modify':
                begin
                    Row.Get(1);
                    Row.Tag := 'modified';
                    Row.Modify();
                end;
            'Delete':
                begin
                    Row.Get(1);
                    Row.Delete();
                end;
            'InsertCommit':
                begin
                    InsertRow();
                    Commit();
                end;
            'Commit':
                Commit();
            'Read':
                Row.Get(1);
            'OnValidate':
                RequestPage.Entry.SetValue('x');
            'CodeunitRun':
                Codeunit.Run(Codeunit::"LT RHW Inserter");
            'CodeunitRunUsed':
                Log.Add('run ' + Format(Codeunit.Run(Codeunit::"LT RHW Inserter")));
            'TryFunction':
                Log.Add('try ' + Format(TryInsertRow()));
            'ModifyAll':
                Row.ModifyAll(Tag, 'modified');
            'AssertedInsert':
                begin
                    asserterror InsertRow();
                    Log.Add('caught ' + GetLastErrorCode());
                end;
        end;
        case Log.Close() of
            'Cancel':
                RequestPage.Cancel().Invoke();
            'HandlerError':
                Error('handler stops');
            else
                RequestPage.OK().Invoke();
        end;
        Log.Add('end');
    end;
}
