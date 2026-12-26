// Probe: where a report with TransactionType = Snapshot refuses a write (AL Runner issue 10987, pull request 10992)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67700 "W3 Marker" and codeunit 67702 "W3 Runner" (_fixtures/W3Fixtures.al); own table 67750,
//   codeunits 67750 (tests), 67751 (which place and statement, and the trigger note), 67752 (publisher), 67753 (subscriber), 67754 (the
//   procedure of place I), 67757 (seeding), reports 67755 (no request page), 67756 (request page) and 67761 to 67763 (controls) and 67768 (page triggers); page 67768 and codeunit 67769
// reports/W3ReportTransactions.al pins the refusal for a Snapshot report that inserts in OnAfterGetRecord. These cells move the statement.
// Every cell starts with one marker row 1 'seed' and one "LT RSW Trig" row 1, committed. The report runs through "W3 Runner" (a used
//   Codeunit.Run), J through a statement Report.Run inside asserterror. The statement is Insert of marker 2, Modify of marker 1 or Delete of
//   marker 1; "markers" lists the marker rows afterwards.
//   A OnInitReport, B OnPreReport, C OnPostReport, D OnPreDataItem and OnPostDataItem, E OnOpenPage of the request page, F the
//     RequestPageHandler of the test, G an ordinary subscriber of an integration event raised in OnAfterGetRecord, H a table trigger reached
//     by Validate, Insert(true), Modify(true) or Delete(true) from OnAfterGetRecord, I a procedure of a codeunit called from
//     OnAfterGetRecord, J OnAfterGetRecord in a test with TransactionModel::None.
//   In the report's own places the statement is in a local procedure of the report that the trigger calls.
//   E: "handler" says whether the request page reached the handler.
//   H: each trigger writes marker 2; "note" says whether it was entered and whether it got past that write, "trig" lists the trigger table.
// MEASURED in run 51171730137, the same on BC 27.5, 28.5 and 29.0: every cell as written here. A Snapshot report refuses a write from
//   OnPreReport on, not in OnOpenPage of the request page; OnInitReport and the RequestPageHandler raise other errors. Without a
//   TransactionType the Plain_ controls of the request page (OnOpenPage and the handler) read the same, while OnInitReport and the data
//   item write. A write made in OnOpenPage stays when the data item of the same run is then refused. A used Codeunit.Run with a write
//   pending is refused by the caller before a report starts, so there is no cell for it.
//   K: while the request page handler runs; "note" lists the handler steps reached ("handler", "called", "closed"). W: other run forms and
//     other things pending in the caller; "note" as in K.
//   While the handler runs, a write in a page trigger, through Codeunit.Run or on a TestPage is kept; DeleteAll, ModifyAll, Rename and an
//   Insert of the handler itself (also after Commit or Codeunit.Run) raise DB:BWTMissing; a TryFunction Insert raises TryFunctionWrite.
//   With a pending Insert of the caller every run form raises DB:Ok, except SaveAs, which raises ReportProcessingOnly first. A pending
//   LockTable, DeleteAll or ModifyAll of no row is measured with the static Report.Run only, which raises DB:Ok. A request page action is
//   not reachable from a TestRequestPage, so there is no cell for it.
// BC versions: 27, 28, 29 by CI

// local object: a table whose triggers write a second table.
table 67750 "LT RSW Trig"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                WriteMarker();
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        WriteMarker();
    end;

    trigger OnModify()
    begin
        WriteMarker();
    end;

    trigger OnDelete()
    begin
        WriteMarker();
    end;

    local procedure WriteMarker()
    var
        Marker: Record "W3 Marker";
        Ctl: Codeunit "LT RSW Ctl";
    begin
        Ctl.Note('entered');
        Marker.Id := 2;
        Marker.Tag := 'trigger';
        Marker.Insert();
        Ctl.Note('wrote');
    end;
}

// local object: which place writes which statement, and what the table triggers reached; a single instance, so it outlives the rollback.
codeunit 67751 "LT RSW Ctl"
{
    SingleInstance = true;

    var
        PlaceName: Text;
        StatementName: Text;
        Notes: Text;

    procedure Set(NewPlace: Text; NewStatement: Text)
    begin
        PlaceName := NewPlace;
        StatementName := NewStatement;
        Notes := '';
    end;

    procedure IsPlace(Name: Text): Boolean
    begin
        exit(PlaceName = Name);
    end;

    procedure Statement(): Text
    begin
        exit(StatementName);
    end;

    procedure Note(Step: Text)
    begin
        if Notes <> '' then
            Notes += ',';
        Notes += Step;
    end;

    procedure Reached(): Text
    begin
        exit(Notes);
    end;
}

// local object: the integration event of place G.
codeunit 67752 "LT RSW Publisher"
{
    procedure Raise()
    begin
        OnRow();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRow()
    begin
    end;
}

// local object: the ordinary subscriber of place G.
codeunit 67753 "LT RSW Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RSW Publisher", 'OnRow', '', false, false)]
    local procedure OnRow()
    var
        Marker: Record "W3 Marker";
        Ctl: Codeunit "LT RSW Ctl";
    begin
        if not Ctl.IsPlace('G') then
            exit;
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
    end;
}

// local object: the procedure of place I.
codeunit 67754 "LT RSW Writer"
{
    procedure Write()
    var
        Marker: Record "W3 Marker";
        Ctl: Codeunit "LT RSW Ctl";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
    end;
}

// local object: the rows every cell starts with.
codeunit 67757 "LT RSW Seeder"
{
    trigger OnRun()
    var
        Marker: Record "W3 Marker";
        Trig: Record "LT RSW Trig";
    begin
        Marker.DeleteAll();
        Trig.DeleteAll();
        Marker.Id := 1;
        Marker.Tag := 'seed';
        Marker.Insert();
        Trig.Id := 1;
        Trig.Insert();
    end;
}

// local object: the Snapshot report without a request page: places A to D and G to J.
report 67755 "LT RSW Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Snapshot;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnPreDataItem()
            begin
                if Ctl.IsPlace('D-Pre') then
                    Write();
            end;

            trigger OnAfterGetRecord()
            var
                Trig: Record "LT RSW Trig";
                Publisher: Codeunit "LT RSW Publisher";
                Writer: Codeunit "LT RSW Writer";
            begin
                if Ctl.IsPlace('G') then
                    Publisher.Raise();
                if Ctl.IsPlace('I') then
                    Writer.Write();
                if Ctl.IsPlace('J') then
                    Write();
                if not Ctl.IsPlace('H') then
                    exit;
                case Ctl.Statement() of
                    'Validate':
                        begin
                            Trig.Get(1);
                            Trig.Validate(Name, 'changed');
                        end;
                    'Insert':
                        begin
                            Trig.Id := 2;
                            Trig.Insert(true);
                        end;
                    'Modify':
                        begin
                            Trig.Get(1);
                            Trig.Modify(true);
                        end;
                    'Delete':
                        begin
                            Trig.Get(1);
                            Trig.Delete(true);
                        end;
                end;
            end;

            trigger OnPostDataItem()
            begin
                if Ctl.IsPlace('D-Post') then
                    Write();
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Ctl.IsPlace('A') then
            Write();
    end;

    trigger OnPreReport()
    begin
        if Ctl.IsPlace('B') then
            Write();
    end;

    trigger OnPostReport()
    begin
        if Ctl.IsPlace('C') then
            Write();
    end;

    var
        Ctl: Codeunit "LT RSW Ctl";

    local procedure Write()
    var
        Marker: Record "W3 Marker";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
    end;
}

// local object: the Snapshot report with a request page: places E and F.
report 67756 "LT RSW Request Report"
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
        trigger OnOpenPage()
        begin
            if Ctl.IsPlace('E') then
                Write();
        end;
    }

    var
        Ctl: Codeunit "LT RSW Ctl";

    local procedure Write()
    var
        Marker: Record "W3 Marker";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
    end;
}

// local object: the control without a TransactionType and without a request page.
report 67761 "LT RSW Plain Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                if Ctl.IsPlace('J') then
                    Write();
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Ctl.IsPlace('A') then
            Write();
    end;

    var
        Ctl: Codeunit "LT RSW Ctl";

    local procedure Write()
    var
        Marker: Record "W3 Marker";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
    end;
}

// local object: the control without a TransactionType, with a request page.
report 67762 "LT RSW Plain Request Report"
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
        trigger OnOpenPage()
        begin
            if Ctl.IsPlace('E') then
                Write();
        end;
    }

    var
        Ctl: Codeunit "LT RSW Ctl";

    local procedure Write()
    var
        Marker: Record "W3 Marker";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
    end;
}

// local object: the Snapshot report that writes in OnOpenPage and in the data item of one run.
report 67763 "LT RSW Both Report"
{
    ProcessingOnly = true;
    TransactionType = Snapshot;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                WriteRow(3);
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            WriteRow(2);
        end;
    }

    local procedure WriteRow(Id: Integer)
    var
        Marker: Record "W3 Marker";
    begin
        Marker.Id := Id;
        Marker.Tag := 'written';
        Marker.Insert();
    end;
}

// local object: the card the handler edits on a TestPage.
page 67768 "LT RSW Marker Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W3 Marker";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Tag; Rec.Tag) { ApplicationArea = All; }
        }
    }
}

// local object: the Insert of marker 2 in a codeunit of its own.
codeunit 67769 "LT RSW Inserter"
{
    trigger OnRun()
    var
        Marker: Record "W3 Marker";
    begin
        Marker.Id := 2;
        Marker.Tag := 'written';
        Marker.Insert();
    end;
}

// local object: the Snapshot report whose request page triggers write, and whose data item writes at place J.
report 67768 "LT RSW Handler Report"
{
    ProcessingOnly = true;
    TransactionType = Snapshot;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                if Ctl.IsPlace('J') then
                    WriteRow();
            end;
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
                        if Ctl.IsPlace('OnValidate') then
                            WriteRow();
                    end;
                }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            if Ctl.IsPlace('QueryClose') then
                WriteRow();
            exit(true);
        end;

        trigger OnClosePage()
        begin
            if Ctl.IsPlace('ClosePage') then
                WriteRow();
        end;
    }

    var
        Ctl: Codeunit "LT RSW Ctl";
        EntryValue: Text;

    local procedure WriteRow()
    var
        Marker: Record "W3 Marker";
    begin
        Marker.Id := 2;
        Marker.Tag := 'written';
        Marker.Insert();
    end;
}

codeunit 67750 "LT RSW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Snapshot_InitReport_Insert_RaisesTransactionStopped()
    // CLAIM: (A) A Snapshot report, a statement Insert in OnInitReport: raises the stopped-transaction error, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('A', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_InitReport_Modify_RaisesTransactionStopped()
    // CLAIM: (A) A Snapshot report, a statement Modify in OnInitReport: raises the stopped-transaction error, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('A', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_InitReport_Delete_RaisesTransactionStopped()
    // CLAIM: (A) A Snapshot report, a statement Delete in OnInitReport: raises the stopped-transaction error, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('A', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PreReport_Insert_IsRefused()
    // CLAIM: (B) A Snapshot report, a statement Insert in OnPreReport: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('B', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PreReport_Modify_IsRefused()
    // CLAIM: (B) A Snapshot report, a statement Modify in OnPreReport: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('B', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PreReport_Delete_IsRefused()
    // CLAIM: (B) A Snapshot report, a statement Delete in OnPreReport: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('B', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PostReport_Insert_IsRefused()
    // CLAIM: (C) A Snapshot report, a statement Insert in OnPostReport: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('C', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PostReport_Modify_IsRefused()
    // CLAIM: (C) A Snapshot report, a statement Modify in OnPostReport: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('C', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PostReport_Delete_IsRefused()
    // CLAIM: (C) A Snapshot report, a statement Delete in OnPostReport: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('C', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PreDataItem_Insert_IsRefused()
    // CLAIM: (D) A Snapshot report, a statement Insert in OnPreDataItem: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('D-Pre', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PreDataItem_Modify_IsRefused()
    // CLAIM: (D) A Snapshot report, a statement Modify in OnPreDataItem: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('D-Pre', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PreDataItem_Delete_IsRefused()
    // CLAIM: (D) A Snapshot report, a statement Delete in OnPreDataItem: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('D-Pre', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PostDataItem_Insert_IsRefused()
    // CLAIM: (D) A Snapshot report, a statement Insert in OnPostDataItem: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('D-Post', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PostDataItem_Modify_IsRefused()
    // CLAIM: (D) A Snapshot report, a statement Modify in OnPostDataItem: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('D-Post', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PostDataItem_Delete_IsRefused()
    // CLAIM: (D) A Snapshot report, a statement Delete in OnPostDataItem: refused for the transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('D-Post', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Snapshot_RequestPageOpen_Insert_Writes()
    // CLAIM: (E) A Snapshot report, a statement Insert in OnOpenPage of the request page: it writes, and the run succeeds.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('E', 'Insert');
        RunAndObserve(Report::"LT RSW Request Report", Observer);
        Observer.Observe('handler', Ctl.Reached());
        UseTheHandler();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('handler', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Snapshot_RequestPageOpen_Modify_Writes()
    // CLAIM: (E) A Snapshot report, a statement Modify in OnOpenPage of the request page: it writes, and the run succeeds.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('E', 'Modify');
        RunAndObserve(Report::"LT RSW Request Report", Observer);
        Observer.Observe('handler', Ctl.Reached());
        UseTheHandler();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:written');
        Observer.Expect('handler', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Snapshot_RequestPageOpen_Delete_Writes()
    // CLAIM: (E) A Snapshot report, a statement Delete in OnOpenPage of the request page: it writes, and the run succeeds.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('E', 'Delete');
        RunAndObserve(Report::"LT RSW Request Report", Observer);
        Observer.Observe('handler', Ctl.Reached());
        UseTheHandler();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '');
        Observer.Expect('handler', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WritingHandler')]
    procedure Snapshot_RequestPageHandler_Insert_RaisesNoTransaction()
    // CLAIM: (F) A Snapshot report, a statement Insert in the RequestPageHandler of the test: raises that no transaction is started, the
    //   marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('F', 'Insert');
        RunAndObserve(Report::"LT RSW Request Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WritingHandler')]
    procedure Snapshot_RequestPageHandler_Modify_RaisesNoTransaction()
    // CLAIM: (F) A Snapshot report, a statement Modify in the RequestPageHandler of the test: raises that no transaction is started, the
    //   marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('F', 'Modify');
        RunAndObserve(Report::"LT RSW Request Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WritingHandler')]
    procedure Snapshot_RequestPageHandler_Delete_RaisesNoTransaction()
    // CLAIM: (F) A Snapshot report, a statement Delete in the RequestPageHandler of the test: raises that no transaction is started, the
    //   marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('F', 'Delete');
        RunAndObserve(Report::"LT RSW Request Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_EventSubscriber_Insert_IsRefused()
    // CLAIM: (G) A Snapshot report, a statement Insert in an ordinary event subscriber called from OnAfterGetRecord: refused for the
    //   transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('G', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_EventSubscriber_Modify_IsRefused()
    // CLAIM: (G) A Snapshot report, a statement Modify in an ordinary event subscriber called from OnAfterGetRecord: refused for the
    //   transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('G', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_EventSubscriber_Delete_IsRefused()
    // CLAIM: (G) A Snapshot report, a statement Delete in an ordinary event subscriber called from OnAfterGetRecord: refused for the
    //   transaction type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('G', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_CodeunitProcedure_Insert_IsRefused()
    // CLAIM: (I) A Snapshot report, a statement Insert in a codeunit procedure called from OnAfterGetRecord: refused for the transaction
    //   type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('I', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_CodeunitProcedure_Modify_IsRefused()
    // CLAIM: (I) A Snapshot report, a statement Modify in a codeunit procedure called from OnAfterGetRecord: refused for the transaction
    //   type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('I', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_CodeunitProcedure_Delete_IsRefused()
    // CLAIM: (I) A Snapshot report, a statement Delete in a codeunit procedure called from OnAfterGetRecord: refused for the transaction
    //   type, the marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('I', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_TableTrigger_Validate_IsRefused()
    // CLAIM: (H) A Snapshot report, Validate of a field whose OnValidate writes a second table: the write in the trigger is refused,
    //   nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H', 'Validate');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Observe('trig', TrigRows());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'entered');
        Observer.Expect('trig', '1:');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_TableTrigger_Insert_IsRefused()
    // CLAIM: (H) A Snapshot report, Insert(true), whose OnInsert writes a second table: the write in the trigger is refused, nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H', 'Insert');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Observe('trig', TrigRows());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'entered');
        Observer.Expect('trig', '1:');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_TableTrigger_Modify_IsRefused()
    // CLAIM: (H) A Snapshot report, Modify(true), whose OnModify writes a second table: the write in the trigger is refused, nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H', 'Modify');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Observe('trig', TrigRows());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'entered');
        Observer.Expect('trig', '1:');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_TableTrigger_Delete_IsRefused()
    // CLAIM: (H) A Snapshot report, Delete(true), whose OnDelete writes a second table: the write in the trigger is refused, nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H', 'Delete');
        RunAndObserve(Report::"LT RSW Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Observe('trig', TrigRows());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'entered');
        Observer.Expect('trig', '1:');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure Snapshot_NoneTransaction_Insert_IsRefused()
    // CLAIM: (J) Under TransactionModel::None, a statement Insert in OnAfterGetRecord of a Snapshot report run as a statement: refused, the
    //   marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunStatementAndObserve(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure Snapshot_NoneTransaction_Modify_IsRefused()
    // CLAIM: (J) Under TransactionModel::None, a statement Modify in OnAfterGetRecord of a Snapshot report run as a statement: refused, the
    //   marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Modify');
        RunStatementAndObserve(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure Snapshot_NoneTransaction_Delete_IsRefused()
    // CLAIM: (J) Under TransactionModel::None, a statement Delete in OnAfterGetRecord of a Snapshot report run as a statement: refused, the
    //   marker rows unchanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Delete');
        RunStatementAndObserve(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_InitReport_Insert_Writes()
    // CLAIM: Control of A without a TransactionType: the Insert in OnInitReport writes.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('A', 'Insert');
        RunAndObserve(Report::"LT RSW Plain Report", Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainOkHandler')]
    procedure Plain_RequestPageOpen_Insert_Writes()
    // CLAIM: Control of E without a TransactionType: the Insert in OnOpenPage writes.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('E', 'Insert');
        RunAndObserve(Report::"LT RSW Plain Request Report", Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainWritingHandler')]
    procedure Plain_RequestPageHandler_Insert_RaisesNoTransaction()
    // CLAIM: Control of F without a TransactionType: the Insert in the RequestPageHandler raises the same error.
    //   RequestPageHandler_InsertBeforeOk in tests/al-language/testing/handlers/general/AzHandlerTests.al pins the same error; kept here as the control
    //   next to the Snapshot cell.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('F', 'Insert');
        RunAndObserve(Report::"LT RSW Plain Request Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_DataItem_Insert_Writes()
    // CLAIM: Control of the data item cells without a TransactionType: the Insert in OnAfterGetRecord writes.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunAndObserve(Report::"LT RSW Plain Report", Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BothOkHandler')]
    procedure Snapshot_OpenPageThenDataItem_DataItemRefused_OpenPageRowStays()
    // CLAIM: A Snapshot report that inserts marker 2 in OnOpenPage and marker 3 in OnAfterGetRecord of the same run: the second is refused
    //   for the transaction type; the OnOpenPage row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('', 'Insert');
        RunAndObserve(Report::"LT RSW Both Report", Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('error|code', 'DB:TransActionIsReadOnly');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_ReportRun_RaisesTransactionStopped()
    // CLAIM: A Snapshot report run with a statement Report.Run while the caller has an uncommitted Insert: the stopped-transaction error; the
    //   pending row is rolled back with it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunWithPendingWrite(Observer);
        Observer.Expect('result', 'No');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_OnValidate_RowKept()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: an Insert in a request page control's
    //   OnValidate, run by SetValue: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('OnValidate', 'OnValidate');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('note', 'handler,called,closed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_QueryClose_RowKept()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: an Insert in the request page's
    //   OnQueryClosePage: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('QueryClose', 'QueryClose');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('note', 'handler,called,closed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_ClosePage_RowKept()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: an Insert in the request page's
    //   OnClosePage: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ClosePage', 'ClosePage');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('note', 'handler,called,closed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_CodeunitRun_RowKept()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: an Insert in a codeunit the handler runs
    //   with a statement Codeunit.Run: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRun', 'CodeunitRun');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('note', 'handler,called,closed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_CodeunitRunUsed_RowKept()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: the same with the result of Codeunit.Run
    //   used: the run returns and the row is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRunUsed', 'CodeunitRunUsed');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('note', 'handler,run Yes,called,closed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_TryFunction_RaisesTryFunctionWrite()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: an Insert in a [TryFunction] the handler
    //   calls: the run raises that INSERT is not allowed in a TryFunction; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TryFunction', 'TryFunction');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Call to the function ''INSERT'' is not allowed inside the call to ''Report 67768 - LT RSW Handler Report'' when it is used as a TryFunction.');
        Observer.Expect('error|code', 'TryFunctionWrite');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_TestPage_EditKept()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: a field of row 1 edited on a TestPage the
    //   handler opens: the run returns and the edit is kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('TestPage', 'TestPage');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('markers', '1:edited');
        Observer.Expect('note', 'handler,called,closed');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_DeleteAll_RaisesNoTransaction()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: DeleteAll in the handler: the run raises
    //   that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('DeleteAll', 'DeleteAll');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_ModifyAll_RaisesNoTransaction()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: ModifyAll in the handler: the run raises
    //   that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('ModifyAll', 'ModifyAll');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_Rename_RaisesNoTransaction()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: Rename of row 1 in the handler: the run
    //   raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rename', 'Rename');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_CommitThenInsert_RaisesNoTransaction()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: Commit and then an Insert in the handler:
    //   the run raises that no transaction is started; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CommitThenInsert', 'CommitThenInsert');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', 'handler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_Handler_CodeunitRunThenInsert_RaisesNoTransaction()
    // CLAIM: (K) While the request page handler of a Snapshot report runs, no transaction open: a Codeunit.Run that inserts, then an Insert
    //   of the handler: the run raises that no transaction is started; the codeunit's row stays and the handler's is not written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('CodeunitRunThenInsert', 'CodeunitRunThenInsert');
        RunAndObserve(Report::"LT RSW Handler Report", Observer);
        Observer.Observe('note', Ctl.Reached());
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('error|code', 'DB:BWTMissing');
        Observer.Expect('markers', '1:seed,2:written');
        Observer.Expect('note', 'handler');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_StaticRunModal_RaisesStopped()
    // CLAIM: (W) Report.RunModal of a Snapshot report while the test has an uncommitted Insert: the run raises that the transaction is
    //   stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'StaticRunModal', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_VarRun_RaisesStopped()
    // CLAIM: (W) Run of a report variable of a Snapshot report while the test has an uncommitted Insert: the run raises that the
    //   transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'VarRun', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_VarRunModal_RaisesStopped()
    // CLAIM: (W) RunModal of a report variable of a Snapshot report while the test has an uncommitted Insert: the run raises that the
    //   transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'VarRunModal', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Snapshot_PendingWrite_StaticRunRequestPage_RaisesStopped()
    // CLAIM: (W) Report.RunRequestPage of a Snapshot report while the test has an uncommitted Insert: the run raises that the transaction
    //   is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'StaticRunRequestPage', Observer);
        UseTheHandler();
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Snapshot_PendingWrite_VarRunRequestPage_RaisesStopped()
    // CLAIM: (W) RunRequestPage of a report variable of a Snapshot report while the test has an uncommitted Insert: the run raises that the
    //   transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'VarRunRequestPage', Observer);
        UseTheHandler();
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_Execute_RaisesStopped()
    // CLAIM: (W) Report.Execute of a Snapshot report while the test has an uncommitted Insert: the run raises that the transaction is
    //   stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'Execute', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_Print_RaisesStopped()
    // CLAIM: (W) Report.Print of a Snapshot report while the test has an uncommitted Insert: the run raises that the transaction is stopped
    //   and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'Print', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_SaveAs_RaisesProcessingOnly()
    // CLAIM: (W) Report.SaveAs of a Snapshot report while the test has an uncommitted Insert: the run raises that a processing-only report
    //   cannot be saved to a file.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'SaveAs', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'Report 67755 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('error|code', 'ReportProcessingOnly');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CellHandler')]
    procedure Snapshot_PendingWrite_RequestPageRun_RaisesStopped()
    // CLAIM: (W) Report.Run of the report with a request page of a Snapshot report while the test has an uncommitted Insert: the run raises
    //   that the transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'RequestPageRun', Observer);
        UseCellHandler();
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingWrite_NoRequestPageRun_RaisesStopped()
    // CLAIM: (W) Report.Run(Id, false) of the report with a request page of a Snapshot report while the test has an uncommitted Insert: the
    //   run raises that the transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('Insert', 'NoRequestPageRun', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingLockTable_ReportRun_RaisesStopped()
    // CLAIM: (W) Report.Run of a Snapshot report after the test has called LockTable, nothing committed since: the run raises that the
    //   transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('LockTable', 'StaticRun', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingDeleteAllNone_ReportRun_RaisesStopped()
    // CLAIM: (W) Report.Run of a Snapshot report after the test has run DeleteAll over no row, nothing committed since: the run raises that
    //   the transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('DeleteAllNone', 'StaticRun', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    [Test]
    procedure Snapshot_PendingModifyAllNone_ReportRun_RaisesStopped()
    // CLAIM: (W) Report.Run of a Snapshot report after the test has run ModifyAll over no row, nothing committed since: the run raises that
    //   the transaction is stopped and writes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('J', 'Insert');
        RunPendingForm('ModifyAllNone', 'StaticRun', Observer);
        Observer.Expect('result', 'raised');
        Observer.Expect('error|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('markers', '1:seed');
        Observer.Expect('note', '');
        Observer.Verify();
    end;

    var
        Ctl: Codeunit "LT RSW Ctl";

    // Every test starts here: the place and statement, one marker row and one trigger row, committed by a used Codeunit.Run, which works
    // under TransactionModel::None too.
    local procedure Initialize(Place: Text; Statement: Text)
    begin
        Ctl.Set(Place, Statement);
        if not Codeunit.Run(Codeunit::"LT RSW Seeder") then
            Error(GetLastErrorText());
    end;

    // Place E: a page that fails to open never calls OkHandler, and a handler that was not called fails the test. A run that writes
    // nothing calls it.
    local procedure UseTheHandler()
    begin
        if Ctl.Reached() <> '' then
            exit;
        Ctl.Set('', '');
        Report.Run(Report::"LT RSW Request Report");
    end;

    local procedure RunAndObserve(ReportId: Integer; var Observer: Codeunit "Probe Observer")
    var
        Runner: Codeunit "W3 Runner";
        Result: Text;
        Ok: Boolean;
    begin
        Ok := Runner.Exec(ReportId, 0, '', Result);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Observe('markers', Markers());
    end;

    // Marker 5 is inserted and not committed before the run. The rows of a run that returns are read before the Error that ends the block.
    local procedure RunWithPendingWrite(var Observer: Codeunit "Probe Observer")
    var
        Marker: Record "W3 Marker";
        Result: Text;
        ErrorText: Text;
        ErrorCode: Text;
        Listed: Text;
    begin
        Marker.Id := 5;
        Marker.Tag := 'pending';
        Marker.Insert();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"LT RSW Report");
            Result := 'Yes';
            ErrorText := GetLastErrorText();
            ErrorCode := GetLastErrorCode();
            Listed := Markers();
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then begin
            Result := 'No';
            ErrorText := GetLastErrorText();
            ErrorCode := GetLastErrorCode();
            Listed := Markers();
        end;
        Observer.Observe('result', Result);
        Observer.Observe('error|text', ErrorText);
        Observer.Observe('error|code', ErrorCode);
        Observer.Observe('markers', Listed);
    end;

    // The handler of the report with page triggers was not called: a run with nothing to write calls it.
    local procedure UseCellHandler()
    begin
        if Ctl.Reached() <> '' then
            exit;
        Ctl.Set('', '');
        Report.Run(Report::"LT RSW Handler Report");
    end;

    // "Before" is what the test does, uncommitted, ahead of the run; marker 5 is its Insert. "result" is returned or raised.
    local procedure RunPendingForm(Before: Text; Form: Text; var Observer: Codeunit "Probe Observer")
    var
        Marker: Record "W3 Marker";
        Result: Text;
        ErrorText: Text;
        ErrorCode: Text;
        Listed: Text;
    begin
        case Before of
            'Insert':
                InsertMarker(5);
            'LockTable':
                Marker.LockTable();
            'DeleteAllNone':
                begin
                    Marker.SetRange(Id, 99);
                    Marker.DeleteAll();
                end;
            'ModifyAllNone':
                begin
                    Marker.SetRange(Id, 99);
                    Marker.ModifyAll(Tag, 'none');
                end;
        end;
        ClearLastError();
        asserterror begin
            RunForm(Form);
            ErrorText := GetLastErrorText();
            ErrorCode := GetLastErrorCode();
            Listed := Markers();
            Error('cell done');
        end;
        if GetLastErrorText() = 'cell done' then
            Result := 'returned'
        else begin
            Result := 'raised';
            ErrorText := GetLastErrorText();
            ErrorCode := GetLastErrorCode();
            Listed := Markers();
        end;
        Observer.Observe('result', Result);
        Observer.Observe('error|text', ErrorText);
        Observer.Observe('error|code', ErrorCode);
        Observer.Observe('markers', Listed);
        Observer.Observe('note', Ctl.Reached());
    end;

    local procedure RunForm(Form: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Plain: Report "LT RSW Report";
        WithPage: Report "LT RSW Request Report";
        OutStr: OutStream;
        Parameters: Text;
    begin
        case Form of
            'StaticRun':
                Report.Run(Report::"LT RSW Report");
            'StaticRunModal':
                Report.RunModal(Report::"LT RSW Report");
            'VarRun':
                Plain.Run();
            'VarRunModal':
                Plain.RunModal();
            'StaticRunRequestPage':
                Parameters := Report.RunRequestPage(Report::"LT RSW Request Report");
            'VarRunRequestPage':
                Parameters := WithPage.RunRequestPage();
            'Execute':
                Report.Execute(Report::"LT RSW Report", '');
            'Print':
                Report.Print(Report::"LT RSW Report", '', '');
            'SaveAs':
                begin
                    TempBlob.CreateOutStream(OutStr);
                    Report.SaveAs(Report::"LT RSW Report", '', ReportFormat::Xml, OutStr);
                end;
            'RequestPageRun':
                Report.Run(Report::"LT RSW Handler Report");
            'NoRequestPageRun':
                Report.Run(Report::"LT RSW Handler Report", false);
        end;
    end;

    local procedure InsertMarker(Id: Integer)
    var
        Marker: Record "W3 Marker";
    begin
        Marker.Id := Id;
        if Id = 5 then
            Marker.Tag := 'pending'
        else
            Marker.Tag := 'written';
        Marker.Insert();
    end;

    [TryFunction]
    local procedure TryInsertMarker()
    begin
        InsertMarker(2);
    end;

    [RequestPageHandler]
    procedure CellHandler(var RequestPage: TestRequestPage "LT RSW Handler Report")
    var
        Marker: Record "W3 Marker";
        MarkerCard: TestPage "LT RSW Marker Card";
    begin
        Ctl.Note('handler');
        case Ctl.Statement() of
            'OnValidate':
                RequestPage.Entry.SetValue('x');
            'CodeunitRun':
                Codeunit.Run(Codeunit::"LT RSW Inserter");
            'CodeunitRunUsed':
                Ctl.Note('run ' + Format(Codeunit.Run(Codeunit::"LT RSW Inserter")));
            'TryFunction':
                Ctl.Note('try ' + Format(TryInsertMarker()));
            'TestPage':
                begin
                    MarkerCard.OpenEdit();
                    MarkerCard.GoToKey(1);
                    MarkerCard.Tag.SetValue('edited');
                    MarkerCard.Close();
                end;
            'DeleteAll':
                Marker.DeleteAll();
            'ModifyAll':
                Marker.ModifyAll(Tag, 'written');
            'Rename':
                begin
                    Marker.Get(1);
                    Marker.Rename(7);
                end;
            'CommitThenInsert':
                begin
                    Commit();
                    InsertMarker(2);
                end;
            'CodeunitRunThenInsert':
                begin
                    Codeunit.Run(Codeunit::"LT RSW Inserter");
                    InsertMarker(3);
                end;
        end;
        Ctl.Note('called');
        RequestPage.OK().Invoke();
        Ctl.Note('closed');
    end;

    // The statement form: the rows of a run that returns are read inside the block, which then ends in an Error.
    local procedure RunStatementAndObserve(var Observer: Codeunit "Probe Observer")
    var
        Listed: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror begin
            Report.Run(Report::"LT RSW Report");
            Listed := Markers();
            Error('cell done');
        end;
        Ok := GetLastErrorText() = 'cell done';
        Observer.Observe('ok', Format(Ok));
        if Ok then
            ClearLastError()
        else
            Listed := '';
        Observer.ObserveError('error');
        if not Ok then
            Listed := Markers();
        Observer.Observe('markers', Listed);
    end;

    local procedure Markers(): Text
    var
        Marker: Record "W3 Marker";
        Listed: Text;
    begin
        if Marker.FindSet() then
            repeat
                if Listed <> '' then
                    Listed += ',';
                Listed += Format(Marker.Id) + ':' + Marker.Tag;
            until Marker.Next() = 0;
        exit(Listed);
    end;

    local procedure TrigRows(): Text
    var
        Trig: Record "LT RSW Trig";
        Listed: Text;
    begin
        if Trig.FindSet() then
            repeat
                if Listed <> '' then
                    Listed += ',';
                Listed += Format(Trig.Id) + ':' + Trig.Name;
            until Trig.Next() = 0;
        exit(Listed);
    end;

    [RequestPageHandler]
    procedure OkHandler(var RequestPage: TestRequestPage "LT RSW Request Report")
    begin
        Ctl.Note('handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure WritingHandler(var RequestPage: TestRequestPage "LT RSW Request Report")
    var
        Marker: Record "W3 Marker";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PlainOkHandler(var RequestPage: TestRequestPage "LT RSW Plain Request Report")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PlainWritingHandler(var RequestPage: TestRequestPage "LT RSW Plain Request Report")
    var
        Marker: Record "W3 Marker";
    begin
        case Ctl.Statement() of
            'Insert':
                begin
                    Marker.Id := 2;
                    Marker.Tag := 'written';
                    Marker.Insert();
                end;
            'Modify':
                begin
                    Marker.Get(1);
                    Marker.Tag := 'written';
                    Marker.Modify();
                end;
            'Delete':
                begin
                    Marker.Get(1);
                    Marker.Delete();
                end;
        end;
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure BothOkHandler(var RequestPage: TestRequestPage "LT RSW Both Report")
    begin
        RequestPage.OK().Invoke();
    end;
}
