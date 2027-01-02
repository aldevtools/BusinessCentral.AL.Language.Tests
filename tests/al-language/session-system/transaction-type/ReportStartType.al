// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-currenttransactiontype-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// local object: what the report contains, what starts it and which report runs first in a test codeunit is under test, and the tests commit
// Probe (al-runner issue 10765): the transaction type a report without a TransactionType leaves. "TxO Plain Report" (TxTypeOtherStates.al)
//   has the plain report started by Run, RunModal and the static Run. Here is the area around it. No test calls ALTFixtureCleanup: its
//   DeleteAll starts the transaction whose start is under test.
//   * The report sets UpdateNoLocks as it starts, after OnInitReport and before OnPreReport, when the transaction has not started.
//     This does not depend on what the report does, on its data items or on what starts it.
//   * The transaction has started, and the type stays, after a database read or write, a lock, a query, a test page, an isolated
//     storage call, also one in OnInitReport. A temporary record, a number sequence, CompanyName, UserId, a Codeunit.Run that reads nothing
//     and another report do not start it, and a rollback ends it.
//   * The first report of a test codeunit starts the transaction itself and keeps the type, whatever kind of report it is. A set after it
//     to Update or Snapshot raises, a set to Browse or Report has no effect.
//   * In a guarded Codeunit.Run, under TransactionModel None and with the request page the report runs at UpdateNoLocks and the type of
//     the caller stays.
//   * What follows runs at UpdateNoLocks: the report can write where Browse, Snapshot and Report would raise, an Update report commits its
//     row in a world of its own, and a set takes effect.
//   Skipped: a read at Browse, Snapshot or Report before the report, and a codeunit whose first report runs at one of them: the test
//   runner stops there on a local container. SaveAs in a format other than Xml needs a layout.
//   Measured on BC 28.5 (Docker, Linux); 27.5 and 29.0 are left to CI.
// BC versions: 27.5+
// Fixtures used: Probe Observer; own objects 52760 to 52782
table 52760 "SES ReportType Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Run Now"; Boolean)
        {
            trigger OnValidate()
            var
                StepsReport: Report "SES ReportType Steps";
            begin
                StepsReport.Run();
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

query 52760 "SES ReportType Rows"
{
    elements
    {
        dataitem(Row; "SES ReportType Row")
        {
            column(EntryNo; "Entry No.") { }
        }
    }
}

page 52760 "SES ReportType List"
{
    PageType = List;
    SourceTable = "SES ReportType Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }
}

// Tells the type where it is called, without a database call.
codeunit 52760 "SES ReportType Publisher"
{
    procedure Note(Place: Text)
    begin
        OnNote(Place + '=' + Format(CurrentTransactionType()));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnNote(Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnRunTheReport()
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure OnRunTheReportIsolated()
    begin
    end;
}

// Bound by the test, no SingleInstance.
codeunit 52761 "SES ReportType Recorder"
{
    EventSubscriberInstance = Manual;

    var
        All: Text;

    procedure Seen(): Text
    begin
        exit(All.Trim());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SES ReportType Publisher", 'OnNote', '', false, false)]
    local procedure KeepOnNote(Seen: Text)
    begin
        All += Seen + ' ';
    end;
}

codeunit 52762 "SES ReportType Caller"
{
    trigger OnRun()
    begin
        RunIt();
    end;

    procedure RunIt()
    var
        StepsReport: Report "SES ReportType Steps";
    begin
        StepsReport.Run();
    end;

    [TryFunction]
    procedure TryRunIt()
    var
        StepsReport: Report "SES ReportType Steps";
    begin
        StepsReport.Run();
    end;
}

codeunit 52763 "SES ReportType Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SES ReportType Publisher", 'OnRunTheReport', '', false, false)]
    local procedure RunOnRunTheReport()
    var
        StepsReport: Report "SES ReportType Steps";
    begin
        StepsReport.Run();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SES ReportType Publisher", 'OnRunTheReportIsolated', '', false, false)]
    local procedure RunOnRunTheReportIsolated()
    var
        StepsReport: Report "SES ReportType Steps";
    begin
        StepsReport.Run();
    end;
}

codeunit 52764 "SES ReportType Empty"
{
    trigger OnRun()
    begin
    end;
}

codeunit 52765 "SES ReportType Reader"
{
    trigger OnRun()
    var
        Row: Record "SES ReportType Row";
    begin
        if Row.FindFirst() then;
    end;
}

codeunit 52766 "SES ReportType Failing"
{
    trigger OnRun()
    begin
        Error('the codeunit fails');
    end;
}

// What it does in OnPreReport is set by the test, so one report has every content that is code.
report 52760 "SES ReportType Steps"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Row: Record "SES ReportType Row";
        TempRow: Record "SES ReportType Row" temporary;
        RowRef: RecordRef;
        BareReport: Report "SES ReportType Integer";
        Found: Boolean;
    begin
        Publisher.Note('pre');
        case Step of
            'FindFirst':
                Found := Row.FindFirst();
            'Count':
                Found := Row.Count() > 0;
            'RecordRef':
                begin
                    RowRef.Open(Database::"SES ReportType Row");
                    Found := RowRef.IsEmpty();
                end;
            'LockTable':
                Row.LockTable();
            'Insert':
                begin
                    if Row.Get(52719001) then
                        Row.Delete();
                    Row."Entry No." := 52719001;
                    Row.Insert();
                end;
            'TemporaryInsert':
                TempRow.Insert();
            'IsolatedStorage':
                IsolatedStorage.Set('SESReportType', '1');
            'NumberSequence':
                Found := NumberSequence.Exists('SESReportType');
            'CompanyName':
                Found := CompanyName() <> '';
            'Commit':
                Commit();
            'SetBrowse':
                CurrentTransactionType(TransactionType::Browse);
            'SetUpdate':
                CurrentTransactionType(TransactionType::Update);
            'CodeunitRun':
                Codeunit.Run(Codeunit::"SES ReportType Empty");
            'GuardedCodeunitRun':
                Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
            'AssertError':
                asserterror Error('trapped');
            'ReportInReport':
                BareReport.Run();
            'Quit':
                CurrReport.Quit();
            'Error':
                Error('the report fails');
        end;
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
        Step: Text;

    procedure SetStep(NewStep: Text)
    begin
        Step := NewStep;
    end;
}

report 52761 "SES ReportType Empty"
{
    ProcessingOnly = true;
    UseRequestPage = false;
}

report 52762 "SES ReportType Integer"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Publisher.Note('record');
            end;
        }
    }

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

report 52763 "SES ReportType Table"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "SES ReportType Row") { }
    }

    trigger OnPostReport()
    begin
        Publisher.Note('post');
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

report 52764 "SES ReportType Init Read"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    var
        Row: Record "SES ReportType Row";
    begin
        Publisher.Note('init');
        if Row.FindFirst() then;
    end;

    trigger OnPreReport()
    begin
        Publisher.Note('pre');
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

report 52765 "SES ReportType Init Set"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Publisher.Note('init');
        CurrentTransactionType(TransactionType::Browse);
    end;

    trigger OnPreReport()
    begin
        Publisher.Note('pre');
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

report 52769 "SES ReportType Init Fails"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Error('the report fails');
    end;
}

report 52770 "SES ReportType Init Quits"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        CurrReport.Quit();
    end;
}

report 52766 "SES ReportType Page"
{
    ProcessingOnly = true;

    trigger OnPreReport()
    begin
        Publisher.Note('pre');
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

report 52767 "SES ReportType Dataset"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(No; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Publisher.Note('pre');
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

report 52768 "SES ReportType Update"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    trigger OnPreReport()
    var
        Row: Record "SES ReportType Row";
    begin
        Publisher.Note('update report');
        Row."Entry No." := 52727001;
        if not Row.Insert() then;
    end;

    var
        Publisher: Codeunit "SES ReportType Publisher";
}

codeunit 52767 "SES ReportType Later"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstOfTheCodeunit_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AtSnapshot_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AtReport_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Report);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_Execute_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Report.Execute(Report::"SES ReportType Steps", '');
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_Execute_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Report.Execute(Report::"SES ReportType Steps", '');
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_StaticRunModal_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Report.RunModal(Report::"SES ReportType Steps", false);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_StaticRunModal_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Report.RunModal(Report::"SES ReportType Steps", false);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_StaticRunWithRecord_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Report.Run(Report::"SES ReportType Table", false, false, Row);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'post=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_StaticRunWithRecord_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Report.Run(Report::"SES ReportType Table", false, false, Row);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'post=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_Procedure_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Caller.RunIt();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_Procedure_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Caller.RunIt();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TryFunction_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Caller.TryRunIt();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TryFunction_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Found := Caller.TryRunIt();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"SES ReportType Caller");
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CodeunitRun_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Codeunit.Run(Codeunit::"SES ReportType Caller");
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TableTrigger_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.Validate("Run Now", true);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TableTrigger_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Row.Validate("Run Now", true);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_Subscriber_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Publisher.OnRunTheReport();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_Subscriber_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Publisher.OnRunTheReport();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_HiddenRequestPage_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PageReport.UseRequestPage(false);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_HiddenRequestPage_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        PageReport.UseRequestPage(false);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SaveAsXml_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        DatasetReport: Report "SES ReportType Dataset";
        TempBlob: Codeunit "Temp Blob";
        XmlStream: OutStream;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TempBlob.CreateOutStream(XmlStream);
        DatasetReport.SaveAs('', ReportFormat::Xml, XmlStream);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SaveAsXml_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        DatasetReport: Report "SES ReportType Dataset";
        TempBlob: Codeunit "Temp Blob";
        XmlStream: OutStream;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        TempBlob.CreateOutStream(XmlStream);
        DatasetReport.SaveAs('', ReportFormat::Xml, XmlStream);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AssertError_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror
        begin
            StepsReport.Run();
            Error('trapped');
        end;
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AssertError_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        asserterror
        begin
            StepsReport.Run();
            Error('trapped');
        end;
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_IsolatedSubscriber_AtUpdate_KeepsTheTypeOfTheCaller()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Publisher.OnRunTheReportIsolated();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_IsolatedSubscriber_AtBrowse_KeepsTheTypeOfTheCaller()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Publisher.OnRunTheReportIsolated();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Browse');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_RunModal_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.RunModal();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_GuardedCodeunitRun_AtUpdate_KeepsTheTypeOfTheCaller()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Codeunit.Run(Codeunit::"SES ReportType Caller");
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_GuardedCodeunitRun_AtBrowse_KeepsTheTypeOfTheCaller()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Found := Codeunit.Run(Codeunit::"SES ReportType Caller");
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Browse');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PressOk')]
    procedure ReportType_Later_RequestPage_AtUpdate_KeepsTheTypeOfTheCaller()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PressOk')]
    procedure ReportType_Later_RequestPage_AtBrowse_KeepsTheTypeOfTheCaller()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Browse');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ReportType_Later_AutoRollback_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure ReportType_Later_ModelNone_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_FindFirstInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('FindFirst');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_FindFirstInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('FindFirst');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CountInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('Count');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CountInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('Count');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_RecordRefInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('RecordRef');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_RecordRefInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('RecordRef');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_LockTableInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('LockTable');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_LockTableInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('LockTable');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_InsertInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('Insert');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_InsertInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('Insert');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TemporaryInsertInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('TemporaryInsert');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TemporaryInsertInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('TemporaryInsert');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_IsolatedStorageInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('IsolatedStorage');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_IsolatedStorageInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('IsolatedStorage');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_NumberSequenceInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('NumberSequence');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_NumberSequenceInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('NumberSequence');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CompanyNameInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('CompanyName');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CompanyNameInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('CompanyName');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CommitInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('Commit');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CommitInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('Commit');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CodeunitRunInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('CodeunitRun');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_CodeunitRunInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('CodeunitRun');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_GuardedCodeunitRunInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('GuardedCodeunitRun');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_GuardedCodeunitRunInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('GuardedCodeunitRun');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AssertErrorInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('AssertError');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_AssertErrorInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('AssertError');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_QuitInTheReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('Quit');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_QuitInTheReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('Quit');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_ReportInReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('ReportInReport');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks record=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_ReportInReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('ReportInReport');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks record=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SetBrowseInTheReport_AtUpdate_TheSetStays()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('SetBrowse');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Browse');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SetBrowseInTheReport_AtBrowse_TheSetStays()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('SetBrowse');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Browse');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SetUpdateInTheReport_AtUpdate_TheSetStays()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('SetUpdate');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SetUpdateInTheReport_AtBrowse_TheSetStays()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('SetUpdate');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_ReportThatFails_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('Error');
        asserterror StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_ReportThatFails_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.SetStep('Error');
        asserterror StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_EmptyReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        EmptyReport: Report "SES ReportType Empty";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        EmptyReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_IntegerDataItem_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        IntegerReport: Report "SES ReportType Integer";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        IntegerReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'record=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TableDataItem_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        TableReport: Report "SES ReportType Table";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TableReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'post=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SetInOnInitReport_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        InitSetReport: Report "SES ReportType Init Set";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        InitSetReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'init=Update pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_EmptyReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        EmptyReport: Report "SES ReportType Empty";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        EmptyReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_IntegerDataItem_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        IntegerReport: Report "SES ReportType Integer";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        IntegerReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'record=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_TableDataItem_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        TableReport: Report "SES ReportType Table";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        TableReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'post=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_SetInOnInitReport_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        InitSetReport: Report "SES ReportType Init Set";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        InitSetReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'init=Browse pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_Later_ReadInOnInitReport_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        InitReadReport: Report "SES ReportType Init Read";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        InitReadReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'init=Update pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGet_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.Get(1);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterFindFirst_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.FindFirst();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterFindSet_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.FindSet();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterCount_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Number := Row.Count();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsEmpty_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.IsEmpty();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterRecordRef_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        RowRef: RecordRef;
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowRef.Open(Database::"SES ReportType Row");
        Found := RowRef.FindFirst();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterQuery_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Rows: Query "SES ReportType Rows";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Rows.Open();
        Found := Rows.Read();
        Rows.Close();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterLockTable_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.LockTable();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterUpdLockRead_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Found := Row.FindFirst();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterInsert_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 52725001;
        Row.Insert();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterInsertModify_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 52725002;
        Row.Insert();
        Row.Modify();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterInsertDelete_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 52725003;
        Row.Insert();
        Row.Delete();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterTestPage_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        RowList: TestPage "SES ReportType List";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowList.OpenView();
        RowList.Close();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageContains_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := IsolatedStorage.Contains('SESReportType');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageSet_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        IsolatedStorage.Set('SESReportType', '1');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageDelete_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := IsolatedStorage.Delete('SESReportType');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterTemporaryInsert_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        TempRow: Record "SES ReportType Row" temporary;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TempRow.Insert();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterTemporaryInsert_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        TempRow: Record "SES ReportType Row" temporary;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        TempRow.Insert();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequence_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := NumberSequence.Exists('SESReportType');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequence_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Found := NumberSequence.Exists('SESReportType');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterCompanyName_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Value: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Value := CompanyName();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterCompanyName_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Value: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Value := CompanyName();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterUserId_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Value: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Value := UserId();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterUserId_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Value: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Value := UserId();
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterCodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterCodeunitRun_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGuardedCodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGuardedCodeunitRun_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterRollback_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGuardedCodeunitRunThatReads_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Codeunit.Run(Codeunit::"SES ReportType Reader");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGuardedCodeunitRunThatFails_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Codeunit.Run(Codeunit::"SES ReportType Failing");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGuardedCodeunitRunThatReads_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Found := Codeunit.Run(Codeunit::"SES ReportType Reader");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGuardedCodeunitRunThatFails_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Found := Codeunit.Run(Codeunit::"SES ReportType Failing");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterCodeunitRunThatReads_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"SES ReportType Reader");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceInsert_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Update);
        NumberSequence.Insert('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceInsert_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        NumberSequence.Insert('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceNext_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Number := NumberSequence.Next('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceNext_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Number := NumberSequence.Next('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceRange_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Number := NumberSequence.Range('SESReportTypeNo', 2);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceRange_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Number := NumberSequence.Range('SESReportTypeNo', 2);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceCurrent_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Number := NumberSequence.Current('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceCurrent_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Number: Integer;
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Number := NumberSequence.Current('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceRestart_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Update);
        NumberSequence.Restart('SESReportTypeNo', 5);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceRestart_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        NumberSequence.Restart('SESReportTypeNo', 5);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceDelete_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Update);
        NumberSequence.Delete('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterNumberSequenceDelete_AtBrowse_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        if NumberSequence.Exists('SESReportTypeNo') then
            NumberSequence.Delete('SESReportTypeNo');
        NumberSequence.Insert('SESReportTypeNo');
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        NumberSequence.Delete('SESReportTypeNo');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterQueryThenRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Rows: Query "SES ReportType Rows";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Rows.Open();
        Found := Rows.Read();
        Rows.Close();
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterQueryThenGuardedCodeunitRunThatFails_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Rows: Query "SES ReportType Rows";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Rows.Open();
        Found := Rows.Read();
        Rows.Close();
        Found := Codeunit.Run(Codeunit::"SES ReportType Failing");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterQueryThenGuardedCodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Rows: Query "SES ReportType Rows";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Rows.Open();
        Found := Rows.Read();
        Rows.Close();
        Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageThenRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := IsolatedStorage.Contains('SESReportType');
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageThenGuardedCodeunitRunThatFails_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := IsolatedStorage.Contains('SESReportType');
        Found := Codeunit.Run(Codeunit::"SES ReportType Failing");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageThenGuardedCodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := IsolatedStorage.Contains('SESReportType');
        Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterIsolatedStorageSetThenRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        IsolatedStorage.Set('SESReportType', '1');
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterTestPageThenRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        RowList: TestPage "SES ReportType List";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowList.OpenView();
        RowList.Close();
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterTestPageThenGuardedCodeunitRunThatFails_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        RowList: TestPage "SES ReportType List";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowList.OpenView();
        RowList.Close();
        Found := Codeunit.Run(Codeunit::"SES ReportType Failing");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterTestPageThenGuardedCodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        RowList: TestPage "SES ReportType List";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowList.OpenView();
        RowList.Close();
        Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterLockTableThenRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.LockTable();
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGetThenRollback_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.Get(1);
        asserterror Error('trapped');
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGetThenGuardedCodeunitRunThatFails_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.Get(1);
        Found := Codeunit.Run(Codeunit::"SES ReportType Failing");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterGetThenGuardedCodeunitRun_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Row.Get(1);
        Found := Codeunit.Run(Codeunit::"SES ReportType Empty");
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterARolledBackInsert_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror
        begin
            Row."Entry No." := 52725004;
            Row.Insert();
            Error('trapped');
        end;
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterARolledBackRead_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror
        begin
            Found := Row.FindFirst();
            Error('trapped');
        end;
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AfterACommittedInsert_AtUpdate_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        Row."Entry No." := 52725005;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_AtTheStartOfATest_a_SetsUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
    end;

    [Test]
    procedure ReportType_AtTheStartOfATest_b_SetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenTheNextTest_a_RunsAtUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenTheNextTest_b_StartsAtUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
    begin
        BindSubscription(Recorder);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenCommit_AtUpdate_IsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Commit();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenCommit_AtBrowse_IsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.Run();
        Commit();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenCommit_AtSnapshot_IsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        StepsReport.Run();
        Commit();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenCommit_AtReport_IsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Report);
        StepsReport.Run();
        Commit();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenSet_AtUpdate_ToBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        CurrentTransactionType(TransactionType::Browse);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Browse');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenSet_AtBrowse_ToUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.Run();
        CurrentTransactionType(TransactionType::Update);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenSet_AtSnapshot_ToReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        StepsReport.Run();
        CurrentTransactionType(TransactionType::Report);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Report');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenSet_AtReport_ToSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Report);
        StepsReport.Run();
        CurrentTransactionType(TransactionType::Snapshot);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenInsert_AtUpdate_Writes()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Row."Entry No." := 52725011;
        Row.Insert();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52725011)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks No=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenInsert_AtBrowse_Writes()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.Run();
        Row."Entry No." := 52725012;
        Row.Insert();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52725012)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks No=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenInsert_AtSnapshot_Writes()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        StepsReport.Run();
        Row."Entry No." := 52725013;
        Row.Insert();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52725013)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks No=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenInsert_AtReport_Writes()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Report);
        StepsReport.Run();
        Row."Entry No." := 52725014;
        Row.Insert();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52725014)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks No=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenUpdateReport_AtUpdate_CommitsItsRow()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        UpdateReport: Report "SES ReportType Update";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        if Row.Get(52727001) then
            Row.Delete();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        UpdateReport.Run();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52727001)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks update report=Update Yes=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenUpdateReport_AtBrowse_CommitsItsRow()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        UpdateReport: Report "SES ReportType Update";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        if Row.Get(52727001) then
            Row.Delete();
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        StepsReport.Run();
        UpdateReport.Run();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52727001)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks update report=Update Yes=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenUpdateReport_AtSnapshot_CommitsItsRow()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        UpdateReport: Report "SES ReportType Update";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        if Row.Get(52727001) then
            Row.Delete();
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        StepsReport.Run();
        UpdateReport.Run();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52727001)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks update report=Update Yes=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_ThenUpdateReport_AtReport_CommitsItsRow()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        UpdateReport: Report "SES ReportType Update";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        if Row.Get(52727001) then
            Row.Delete();
        Commit();
        CurrentTransactionType(TransactionType::Report);
        StepsReport.Run();
        UpdateReport.Run();
        asserterror Error('trapped');
        Publisher.Note(Format(Row.Get(52727001)));
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks update report=Update Yes=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure PressOk(var RequestPage: TestRequestPage "SES ReportType Page")
    begin
        RequestPage.OK().Invoke();
    end;
}

codeunit 52768 "SES ReportType First SaveAs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstSaveAs_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        DatasetReport: Report "SES ReportType Dataset";
        TempBlob: Codeunit "Temp Blob";
        XmlStream: OutStream;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TempBlob.CreateOutStream(XmlStream);
        DatasetReport.SaveAs('', ReportFormat::Xml, XmlStream);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstSaveAs_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52769 "SES ReportType First Page"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PressOk')]
    procedure ReportType_FirstPage_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstPage_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure PressOk(var RequestPage: TestRequestPage "SES ReportType Page")
    begin
        RequestPage.OK().Invoke();
    end;
}

codeunit 52770 "SES ReportType First Hidden"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstHidden_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PageReport.UseRequestPage(false);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstHidden_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52771 "SES ReportType First Failing"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstFailing_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.SetStep('Error');
        asserterror StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstFailing_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52772 "SES ReportType First Bad Init"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstBadInit_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        FailingReport: Report "SES ReportType Init Fails";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror FailingReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstBadInit_ThenTheSecondKeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=Update after=Update');
        Observer.Verify();
    end;
}

codeunit 52773 "SES ReportType First Quit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstQuit_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        QuittingReport: Report "SES ReportType Init Quits";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        QuittingReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstQuit_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52774 "SES ReportType First Cancel"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PressCancel')]
    procedure ReportType_FirstCancel_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstCancel_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure PressCancel(var RequestPage: TestRequestPage "SES ReportType Page")
    begin
        RequestPage.Cancel().Invoke();
    end;
}

codeunit 52775 "SES ReportType First Pending"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstPending_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        PageReport: Report "SES ReportType Page";
        Row: Record "SES ReportType Row";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 52725020;
        Row.Insert();
        asserterror PageReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstPending_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52776 "SES ReportType First Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstUpdate_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        UpdateReport: Report "SES ReportType Update";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        UpdateReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'update report=Update after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstUpdate_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52777 "SES ReportType First RunPage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PressOk')]
    procedure ReportType_FirstRunPage_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Value: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Value := Report.RunRequestPage(Report::"SES ReportType Page");
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstRunPage_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure PressOk(var RequestPage: TestRequestPage "SES ReportType Page")
    begin
        RequestPage.OK().Invoke();
    end;
}

codeunit 52778 "SES ReportType First Guarded"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_FirstGuarded_AtUpdate_KeepsTheType()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        Caller: Codeunit "SES ReportType Caller";
        Found: Boolean;
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Found := Codeunit.Run(Codeunit::"SES ReportType Caller");
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=Update');
        Observer.Verify();
    end;

    [Test]
    procedure ReportType_FirstGuarded_ThenTheSecondSetsUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        StepsReport.Run();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52779 "SES ReportType Set Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_First_ThenSetUpdate_Raises()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        ErrorText: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        StepsReport.Run();
        asserterror CurrentTransactionType(TransactionType::Update);
        ErrorText := GetLastErrorText();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('error', ErrorText);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('error', 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.');
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52780 "SES ReportType Set Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_First_ThenSetBrowse_HasNoEffect()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        StepsReport.Run();
        CurrentTransactionType(TransactionType::Browse);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52781 "SES ReportType Set Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_First_ThenSetSnapshot_Raises()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
        ErrorText: Text;
    begin
        BindSubscription(Recorder);
        Commit();
        StepsReport.Run();
        asserterror CurrentTransactionType(TransactionType::Snapshot);
        ErrorText := GetLastErrorText();
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('error', ErrorText);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('error', 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Snapshot.');
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}

codeunit 52782 "SES ReportType Set Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReportType_First_ThenSetReport_HasNoEffect()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "SES ReportType Publisher";
        Recorder: Codeunit "SES ReportType Recorder";
        StepsReport: Report "SES ReportType Steps";
    begin
        BindSubscription(Recorder);
        Commit();
        StepsReport.Run();
        CurrentTransactionType(TransactionType::Report);
        Publisher.Note('after');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('types', Recorder.Seen());
        Observer.Expect('types', 'pre=UpdateNoLocks after=UpdateNoLocks');
        Observer.Verify();
    end;
}
