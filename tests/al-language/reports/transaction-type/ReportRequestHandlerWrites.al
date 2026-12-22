// Probe: table writes in the [RequestPageHandler] of a report without a TransactionType that a test runs (AL Runner issue 11124)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-creating-handler-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67764, report 67767, test codeunit 67764, codeunits 67765 (log),
//   67766 (seeding), 67770 (the Insert), 67791 to 67793 (helper, publisher, subscriber), tables 67790 and 67797, reports 67794 and 67796 and page 67795
// Corpus pull request 2472 measured one cell of this: Insert, no open transaction, OK, raises DB:BWTMissing.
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
// MEASURED by earlier CI runs of this pull request, the same on BC 27.5, 28.5 and 29.0: all 67 cells as written here.
//   With a write of the test pending, the run raises DB:Ok before the request page opens, whatever the handler would do, also for Read and
//   Commit. With nothing pending, the handler's own code (also through a procedure of another codeunit, a subscriber, a table trigger or a
//   RecordRef, and a LockTable or Truncate) has no transaction; what it starts (a page trigger, a TestPage, Codeunit.Run, a report) has one; under
//   AutoRollback everything writes. After a raise the page closes with Cancel. A TryFunction write raises TryFunctionWrite.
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

// local object: the same report with TransactionType = Snapshot.
report 67796 "LT RHW Snapshot Report"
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

// local object: an Insert of row 2 in a procedure, for a call without Codeunit.Run.
codeunit 67791 "LT RHW Helper"
{
    procedure InsertHandlerRow()
    var
        Row: Record "LT RHW Row";
    begin
        Row.Id := 2;
        Row.Tag := 'handler';
        Row.Insert();
    end;
}

// local object: the integration event the handler raises.
codeunit 67792 "LT RHW Publisher"
{
    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// local object: the subscriber that inserts row 2.
codeunit 67793 "LT RHW Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RHW Publisher", 'OnRaised', '', false, false)]
    local procedure OnRaised()
    var
        Helper: Codeunit "LT RHW Helper";
    begin
        Helper.InsertHandlerRow();
    end;
}

// local object: a field whose OnValidate inserts row 2 while its own record is not written.
table 67790 "LT RHW Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer)
        {
            trigger OnValidate()
            var
                Helper: Codeunit "LT RHW Helper";
            begin
                Helper.InsertHandlerRow();
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: a table, used temporary, whose OnInsert writes row 2 of the other table.
table 67797 "LT RHW Temp Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Helper: Codeunit "LT RHW Helper";
    begin
        Helper.InsertHandlerRow();
    end;
}

// local object: the report without a request page that the handler runs.
report 67794 "LT RHW Inner"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }

    trigger OnPreReport()
    var
        Helper: Codeunit "LT RHW Helper";
    begin
        Helper.InsertHandlerRow();
    end;
}

// local object: the card the handler edits on a TestPage.
page 67795 "LT RHW Row Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RHW Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Tag; Rec.Tag) { ApplicationArea = All; }
        }
    }
}

codeunit 67764 "LT RHW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_Ok_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, OK: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_Ok_RaisesStopped()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, OK: the run raises that the transaction is stopped, before the
    //   request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRunModal_Ok_RaisesStopped()
    // CLAIM: Insert in the handler, a write of the test pending, Report.RunModal, OK: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_None_Ok_RaisesNoTransaction()
    // CLAIM: Modify in the handler, no open transaction, OK: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_OpenRun_Ok_RaisesStopped()
    // CLAIM: Modify in the handler, a write of the test pending, Report.Run, OK: the run raises that the transaction is stopped, before the
    //   request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_OpenRunModal_Ok_RaisesStopped()
    // CLAIM: Modify in the handler, a write of the test pending, Report.RunModal, OK: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Delete_None_Ok_RaisesNoTransaction()
    // CLAIM: Delete in the handler, no open transaction, OK: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Delete', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Delete_OpenRun_Ok_RaisesStopped()
    // CLAIM: Delete in the handler, a write of the test pending, Report.Run, OK: the run raises that the transaction is stopped, before the
    //   request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Delete', 'Ok');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Delete_OpenRunModal_Ok_RaisesStopped()
    // CLAIM: Delete in the handler, a write of the test pending, Report.RunModal, OK: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Delete', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_Ok_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, OK: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_Ok_RaisesStopped()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, OK: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Ok');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRunModal_Ok_RaisesStopped()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.RunModal, OK: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Commit_None_Ok_NoError()
    // CLAIM: Commit in the handler, no open transaction, OK: the run returns through OnPostReport and nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Commit', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Commit_OpenRun_Ok_RaisesStopped()
    // CLAIM: Commit in the handler, a write of the test pending, Report.Run, OK: the run raises that the transaction is stopped, before the
    //   request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Commit', 'Ok');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Commit_OpenRunModal_Ok_RaisesStopped()
    // CLAIM: Commit in the handler, a write of the test pending, Report.RunModal, OK: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Commit', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Read_None_Ok_NoError()
    // CLAIM: Read in the handler, no open transaction, OK: the run returns through OnPostReport and nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Read', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Read_OpenRun_Ok_RaisesStopped()
    // CLAIM: Read in the handler, a write of the test pending, Report.Run, OK: the run raises that the transaction is stopped, before the
    //   request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Read', 'Ok');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Read_OpenRunModal_Ok_RaisesStopped()
    // CLAIM: Read in the handler, a write of the test pending, Report.RunModal, OK: the run raises that the transaction is stopped, before
    //   the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Read', 'Ok');
        Run('OpenRunModal', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_Cancel_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, Cancel: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Cancel');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_Cancel_RaisesStopped()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, Cancel: the run raises that the transaction is stopped, before
    //   the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Cancel');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_HandlerError_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, an Error() in the handler after it: the run raises that no transaction is started;
    //   nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'HandlerError');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_HandlerError_RaisesStopped()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, an Error() in the handler after it: the run raises that the
    //   transaction is stopped, before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'HandlerError');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_None_VetoOnce_RaisesNoTransaction()
    // CLAIM: Insert in the handler, no open transaction, OK with OnQueryClosePage answering false once: the run raises that no transaction
    //   is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'VetoOnce');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Insert_OpenRun_VetoOnce_RaisesStopped()
    // CLAIM: Insert in the handler, a write of the test pending, Report.Run, OK with OnQueryClosePage answering false once: the run raises
    //   that the transaction is stopped, before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'VetoOnce');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_Cancel_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, Cancel: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Cancel');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_Cancel_RaisesStopped()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, Cancel: the run raises that the transaction is stopped,
    //   before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'Cancel');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_HandlerError_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, an Error() in the handler after it: the run raises that no transaction is
    //   started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'HandlerError');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_HandlerError_RaisesStopped()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, an Error() in the handler after it: the run raises that
    //   the transaction is stopped, before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'HandlerError');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_None_VetoOnce_RaisesNoTransaction()
    // CLAIM: InsertCommit in the handler, no open transaction, OK with OnQueryClosePage answering false once: the run raises that no
    //   transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'VetoOnce');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_InsertCommit_OpenRun_VetoOnce_RaisesStopped()
    // CLAIM: InsertCommit in the handler, a write of the test pending, Report.Run, OK with OnQueryClosePage answering false once: the run
    //   raises that the transaction is stopped, before the request page opens; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('InsertCommit', 'VetoOnce');
        Run('OpenRun', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('code', 'DB:Ok');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_AssertedInsert_None_Ok_NoError()
    // CLAIM: The Insert inside asserterror in the handler, no open transaction: asserterror catches DB:BWTMissing, and the run returns
    //   through OnPostReport with nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('AssertedInsert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,caught DB:BWTMissing,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Handler_Insert_AutoRollback_Ok_RowKept()
    // CLAIM: Insert in the handler of a test with TransactionModel::AutoRollback: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeUncommitted('Insert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure Handler_Insert_NoTransaction_Ok_RaisesNoTransaction()
    // CLAIM: Insert in the handler of a test with TransactionModel::None: the run raises that no transaction is started; nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Insert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_OnValidate_None_Ok_RowKept()
    // CLAIM: No open transaction: an Insert in a request page control's OnValidate, run by SetValue: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('OnValidate', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,wrote,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_QueryClose_None_Ok_RowKept()
    // CLAIM: No open transaction: an Insert in the request page's OnQueryClosePage: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('QueryClose', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,wrote,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_ClosePage_None_Ok_RowKept()
    // CLAIM: No open transaction: an Insert in the request page's OnClosePage: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ClosePage', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,wrote,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRun_None_Ok_RowKept()
    // CLAIM: No open transaction: an Insert in a codeunit the handler runs with a statement Codeunit.Run: the run returns and the row is
    //   kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRun', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRunUsed_None_Ok_RowKept()
    // CLAIM: No open transaction: the same with the result of Codeunit.Run used: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRunUsed', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,run Yes,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TryFunction_None_Ok_RaisesTryFunctionWrite()
    // CLAIM: No open transaction: an Insert in a [TryFunction] the handler calls: the run raises that INSERT is not allowed in a
    //   TryFunction; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryFunction', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'Call to the function ''INSERT'' is not allowed inside the call to ''Report 67767 - LT RHW Report'' when it is used as a TryFunction.');
        Observer.Expect('code', 'TryFunctionWrite');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_ModifyAll_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction: ModifyAll in the handler: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ModifyAll', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_HelperCodeunit_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, an Insert in a procedure of another codeunit that the handler calls: raises that no transaction is
    //   started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('HelperCodeunit', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Subscriber_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, an Insert in a subscriber of an integration event that the handler raises: raises that no transaction is
    //   started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Subscriber', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_ValidateTrigger_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, an Insert in a field's OnValidate that Validate in the handler runs: raises that no transaction is
    //   started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ValidateTrigger', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_RecRefInsert_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, an Insert through a RecordRef in the handler: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('RecRefInsert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TempInsert_None_Ok_NoError()
    // CLAIM: No open transaction, an Insert into a temporary record in the handler: the run returns, nothing stored.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TempInsert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TestPageEdit_None_Ok_RowKept()
    // CLAIM: No open transaction, a field edited on a TestPage the handler opens: the edit is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TestPageEdit', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:modified');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_LockTable_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, LockTable and a read in the handler: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('LockTable', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_NestedReport_None_Ok_RowKept()
    // CLAIM: No open transaction, the handler runs a report without request page whose OnPreReport inserts: the run returns and the row is
    //   kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NestedReport', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_OnValidate_RequestPage_Ok_RowKept()
    // CLAIM: Report.RunRequestPage, an Insert in a request page control's OnValidate: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('OnValidate', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,wrote,query OK Yes,close,end');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRun_RequestPage_Ok_RowKept()
    // CLAIM: Report.RunRequestPage, an Insert in a codeunit the handler runs with Codeunit.Run: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRun', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,end');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TryFunction_RequestPage_Ok_RaisesTryFunctionWrite()
    // CLAIM: Report.RunRequestPage, an Insert in a [TryFunction] the handler calls: the run raises that INSERT is not allowed in a
    //   TryFunction; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryFunction', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'Call to the function ''INSERT'' is not allowed inside the call to ''Report 67767 - LT RHW Report'' when it is used as a TryFunction.');
        Observer.Expect('code', 'TryFunctionWrite');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Handler_Insert_RequestPage_AutoRollback_Ok_RowKept()
    // CLAIM: Report.RunRequestPage, an Insert in the handler of a test with TransactionModel::AutoRollback: the run returns and the row is
    //   kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeUncommitted('Insert', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,end');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotHelper_None_Ok_RaisesNoTransaction()
    // CLAIM: A Snapshot report, no open transaction, an Insert in a procedure of another codeunit that the handler calls: raises that no
    //   transaction is started.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('HelperCodeunit', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotLockTable_None_Ok_RaisesNoTransaction()
    // CLAIM: A Snapshot report, no open transaction, LockTable in the handler: raises that no transaction is started.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('LockTable', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotNestedReport_None_Ok_RowKept()
    // CLAIM: A Snapshot report, no open transaction, the handler runs a report without TransactionType that inserts: the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NestedReport', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_RecRefLockTable_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, RecordRef.LockTable in the handler: raises that no transaction is started.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('RecRefLockTable', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_LockTable_RequestPage_Ok_RaisesNoTransaction()
    // CLAIM: Report.RunRequestPage, LockTable in the handler: raises that no transaction is started.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('LockTable', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Modify_RequestPage_Ok_RaisesNoTransaction()
    // CLAIM: Report.RunRequestPage, a Modify in the handler: raises that no transaction is started, nothing written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Modify', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TempLockTable_None_Ok_NoError()
    // CLAIM: No open transaction, LockTable of a temporary record in the handler: the run returns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TempLockTable', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'No');
        Observer.Expect('text', '');
        Observer.Expect('code', '');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query OK Yes,close,end,pre,post');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRunThenInsert_None_Ok_RaisesNoTransaction()
    // CLAIM: Report.Run, the handler runs a codeunit that inserts and then inserts itself: raises that no transaction is started; the
    //   codeunit's row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRunThenInsert', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_CodeunitRunThenInsert_RequestPage_Ok_RaisesNoTransaction()
    // CLAIM: Report.RunRequestPage, the handler runs a codeunit that inserts and then inserts itself: raises that no transaction is
    //   started; the codeunit's row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRunThenInsert', 'Ok');
        Run('RequestPage', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored,2:handler');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotSubscriber_None_Ok_RaisesNoTransaction()
    // CLAIM: A Snapshot report, no open transaction, an Insert by a subscriber of an integration event the handler raises in the handler:
    //   the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Subscriber', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotValidateTrigger_None_Ok_RaisesNoTransaction()
    // CLAIM: A Snapshot report, no open transaction, an Insert by a field's OnValidate that Validate runs in the handler: the run raises
    //   that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ValidateTrigger', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotTempInsertTrigger_None_Ok_RaisesNoTransaction()
    // CLAIM: A Snapshot report, no open transaction, an Insert by the OnInsert trigger that Insert(true) on a temporary record runs in the
    //   handler: the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TempInsertTrigger', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInSnapshotHandler')]
    procedure Handler_SnapshotTruncate_None_Ok_RaisesNoTransaction()
    // CLAIM: A Snapshot report, no open transaction, Truncate() of the table in the handler: the run raises that no transaction is started;
    //   nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Truncate', 'Ok');
        Run('Snapshot', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_TempInsertTrigger_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, an Insert by the OnInsert trigger that Insert(true) on a temporary record runs in the handler: the run
    //   raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TempInsertTrigger', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WriteInHandler')]
    procedure Handler_Truncate_None_Ok_RaisesNoTransaction()
    // CLAIM: No open transaction, Truncate() of the table in the handler: the run raises that no transaction is started; nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Truncate', 'Ok');
        Run('None', Observer);
        Observer.Expect('raised', 'Yes');
        Observer.Expect('text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('code', 'DB:BWTMissing');
        Observer.Expect('rows', '1:stored');
        Observer.Expect('order', 'open,start,query Cancel Yes,close');
        Observer.Verify();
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
        Parameters: Text;
    begin
        if Mode in ['OpenRun', 'OpenRunModal'] then begin
            Row.Id := 5;
            Row.Tag := 'test';
            Row.Insert();
        end;
        ClearLastError();
        asserterror begin
            case Mode of
                'OpenRunModal':
                    Report.RunModal(Report::"LT RHW Report");
                'Snapshot':
                    Report.Run(Report::"LT RHW Snapshot Report");
                'RequestPage':
                    Parameters := Report.RunRequestPage(Report::"LT RHW Report");
                else
                    Report.Run(Report::"LT RHW Report");
            end;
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
        if Mode in ['OpenRun', 'OpenRunModal'] then begin
            // The run above never reached the handler, and a test whose handler is not called fails; its pending write is rolled back.
            Log.Set('Read', 'Ok');
            Report.Run(Report::"LT RHW Report");
        end;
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

    // A second row of the handler's own, after the one a Codeunit.Run inserted.
    local procedure RunInserterThenInsert()
    var
        Row: Record "LT RHW Row";
    begin
        Codeunit.Run(Codeunit::"LT RHW Inserter");
        Row.Id := 3;
        Row.Tag := 'handler';
        Row.Insert();
    end;

    // The calls the handler of the Snapshot report makes too.
    local procedure CallEitherHandler()
    var
        Row: Record "LT RHW Row";
        TempTrigger: Record "LT RHW Temp Trigger" temporary;
        TriggerRow: Record "LT RHW Trigger";
        Helper: Codeunit "LT RHW Helper";
        Publisher: Codeunit "LT RHW Publisher";
    begin
        case Log.Call() of
            'Subscriber':
                Publisher.Raise();
            'ValidateTrigger':
                TriggerRow.Validate(Value, 1);
            'TempInsertTrigger':
                begin
                    TempTrigger.Id := 1;
                    TempTrigger.Insert(true);
                end;
            'Truncate':
                Row.Truncate();
            'HelperCodeunit':
                Helper.InsertHandlerRow();
            'LockTable':
                begin
                    Row.LockTable();
                    Row.Get(1);
                end;
            'NestedReport':
                Report.Run(Report::"LT RHW Inner", false);
        end;
    end;

    [RequestPageHandler]
    procedure WriteInSnapshotHandler(var RequestPage: TestRequestPage "LT RHW Snapshot Report")
    begin
        Log.Add('start');
        CallEitherHandler();
        RequestPage.OK().Invoke();
        Log.Add('end');
    end;

    [RequestPageHandler]
    procedure WriteInHandler(var RequestPage: TestRequestPage "LT RHW Report")
    var
        Row: Record "LT RHW Row";
        TempRow: Record "LT RHW Row" temporary;
        Helper: Codeunit "LT RHW Helper";
        RecRef: RecordRef;
        RowCard: TestPage "LT RHW Row Card";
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
            'HelperCodeunit', 'LockTable', 'NestedReport', 'Subscriber', 'ValidateTrigger', 'TempInsertTrigger', 'Truncate':
                CallEitherHandler();
            'TempInsert':
                begin
                    TempRow.Id := 2;
                    TempRow.Tag := 'handler';
                    TempRow.Insert();
                end;
            'RecRefInsert':
                begin
                    RecRef.Open(Database::"LT RHW Row");
                    RecRef.Field(1).Value := 2;
                    RecRef.Field(2).Value := 'handler';
                    RecRef.Insert();
                end;
            'RecRefLockTable':
                begin
                    RecRef.Open(Database::"LT RHW Row");
                    RecRef.LockTable();
                end;
            'TempLockTable':
                TempRow.LockTable();
            'TestPageEdit':
                begin
                    RowCard.OpenEdit();
                    RowCard.GoToKey(1);
                    RowCard.Tag.SetValue('modified');
                    RowCard.Close();
                end;
            'CodeunitRunThenInsert':
                RunInserterThenInsert();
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
