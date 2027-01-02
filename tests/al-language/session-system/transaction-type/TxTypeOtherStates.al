// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-currenttransactiontype-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-transactionmodel-attribute
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// local object: the tests commit, and where a Commit or a database call runs (trigger, subscriber, codeunit, report, page) is under test
// Probe (al-runner issue 10765): the states beside the cells of record/TxTypeUpdateReport.al, TxTypeNextTestMethod.al,
//   TxTypeFirstTestMethod.al and "LT DB Duplicate Buffer". No test calls ALTFixtureCleanup: its DeleteAll starts the transaction
//   whose start is under test.
//   * A Commit keeps the type after a read, a lock, a query, an isolated storage or a number sequence call and a rollback, in a
//     trigger, a subscriber, Codeunit.Run, a TryFunction and an asserterror, in the first test method of a codeunit and under
//     TransactionModel None.
//     Also after FindSet with Next, Count or IsEmpty at Snapshot, Browse and Report, and after an Insert and one of them at UpdateNoLocks.
//   * An Update a test left with a read, a write or a lock, or under AutoRollback, is the type the next test starts with, also when
//     that one runs under AutoRollback; also one set in a subscriber, Codeunit.Run, a TryFunction or an asserterror, and one left two
//     tests before.
//   * A report without a TransactionType keeps the type when it is the first such report of the codeunit. A later one with nothing
//     before it in its transaction leaves UpdateNoLocks; after a read, an insert or another report in the transaction it keeps the type.
//   * Tests under TransactionModel None have a type of their own: one starts with the type the last of them left, whatever a test
//     between them set, and the test after one starts with UpdateNoLocks.
//   * After the rollback of an asserterror in a codeunit's first test method a set takes effect: a read, a lock or a write before it,
//     other errors than Error with a plain text, and the TransactionModels AutoRollback and None.
//   * The Commit that AutoRollback refuses has one text and code: after a read or a lock, in a trigger, a subscriber, a report, a page
//     and a handler.
//   * An Update report joins a transaction of type Update that a trigger, a subscriber or a RecordRef used, and commits its row in a
//     world inside an asserterror for every other type.
//   "TxO Commit Control" shows for each place that its Commit ran: a row written before it stays after a rollback. Under TransactionModel
//   None a test cannot write (DB:BWTMissing), so there the Commit of a codeunit it runs is shown instead.
//   Skipped: a test that ends at Snapshot, Browse or Report (it stops the test runner on a local container) and LockTable at these
//   types (it raises).
//   Measured on BC 28.5 (Docker, Linux); 27.5 and 29.0 are left to CI.
// BC versions: 27.5+
// Fixtures used: Probe Observer; own table 94025, codeunit 94026, reports 94027 and 94028, page 94029, codeunits 94102 and 94110 to 94112, report and query 94102, test codeunits below
table 94025 "TxO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Other No."; Integer) { }
        field(3; "Subscriber No."; Integer) { }
        field(4; "Commit Now"; Boolean)
        {
            trigger OnValidate()
            begin
                Commit();
            end;
        }
        field(5; "Read Now"; Boolean)
        {
            trigger OnValidate()
            var
                Other: Record "TxO Row";
            begin
                if Other.FindFirst() then;
                "Other No." := 1;
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Other: Record "TxO Row";
    begin
        Other."Entry No." := "Other No.";
        Other.Insert();
    end;
}

codeunit 94026 "TxO Committer"
{
    trigger OnRun()
    begin
        Commit();
    end;

    [IntegrationEvent(false, false)]
    procedure OnCommitNow()
    begin
    end;

    [TryFunction]
    procedure TryCommit()
    begin
        Commit();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxO Committer", 'OnCommitNow', '', false, false)]
    local procedure CommitOnCommitNow()
    begin
        Commit();
    end;

    [EventSubscriber(ObjectType::Table, Database::"TxO Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure WriteOnAfterInsert(var Rec: Record "TxO Row"; RunTrigger: Boolean)
    var
        Other: Record "TxO Row";
    begin
        if Rec."Subscriber No." = 0 then
            exit;
        Other."Entry No." := Rec."Subscriber No.";
        Other.Insert();
    end;
}

report 94027 "TxO Commit Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Commit();
    end;
}

// Writes one row, in a transaction world or in the caller's transaction.
report 94028 "TxO Update Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    trigger OnPreReport()
    var
        Marker: Record "TxO Row";
    begin
        Marker."Entry No." := MarkerNo;
        Marker.Insert();
    end;

    var
        MarkerNo: Integer;

    procedure SetMarker(NewMarkerNo: Integer)
    begin
        MarkerNo := NewMarkerNo;
    end;
}

page 94029 "TxO Commit Page"
{
    PageType = Card;
    SourceTable = "TxO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Commit();
    end;
}

codeunit 94102 "TxO Setter"
{
    trigger OnRun()
    begin
        CurrentTransactionType(TransactionType::Update);
    end;

    [TryFunction]
    procedure TrySet()
    begin
        CurrentTransactionType(TransactionType::Update);
    end;

    [IntegrationEvent(false, false)]
    procedure OnSetNow()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxO Setter", 'OnSetNow', '', false, false)]
    local procedure SetOnSetNow()
    begin
        CurrentTransactionType(TransactionType::Update);
    end;
}

codeunit 94110 "TxO Empty"
{
}

report 94102 "TxO Plain Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        OnReportRuns();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnReportRuns()
    begin
    end;
}

// Counts the runs of the report without a database call. Bound by the test, no SingleInstance.
codeunit 94111 "TxO Report Count"
{
    EventSubscriberInstance = Manual;

    var
        RunCount: Integer;

    procedure Runs(): Integer
    begin
        exit(RunCount);
    end;

    [EventSubscriber(ObjectType::Report, Report::"TxO Plain Report", 'OnReportRuns', '', false, false)]
    local procedure CountOnReportRuns()
    begin
        RunCount += 1;
    end;
}

// A used Codeunit.Run commits when it ends without an error, so this one ends with one: only its own Commit keeps the row.
codeunit 94112 "TxO Write And Commit"
{
    trigger OnRun()
    var
        Row: Record "TxO Row";
    begin
        Row."Entry No." := RowNo;
        Row.Insert();
        Commit();
        Error('After the Commit.');
    end;

    var
        RowNo: Integer;

    procedure SetRow(NewRowNo: Integer)
    begin
        RowNo := NewRowNo;
    end;
}

query 94102 "TxO Rows"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "TxO Row")
        {
            column(EntryNo; "Entry No.") { }
        }
    }
}

codeunit 94030 "TxO Commit Type"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_FirstTest_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // The first test method: the test runner's own transaction may have started before it.
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_FieldTrigger_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row.Validate("Commit Now", true);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_EventSubscriber_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Publisher.OnCommitNow();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_CodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Codeunit.Run(Codeunit::"TxO Committer");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_CodeunitRunUsed_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('result', Format(Codeunit.Run(Codeunit::"TxO Committer")));
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('result', 'Yes');
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_TryFunctionStatement_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Publisher.TryCommit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_LockTable_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row.LockTable();
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_UpdLockRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_Get_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if Row.Get(-1) then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_FindSet_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if Row.FindSet() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_FindFirst_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_StorageRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if IsolatedStorage.Contains('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_SequenceExists_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if NumberSequence.Exists('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_QueryRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        RowQuery: Query "TxO Rows";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        RowQuery.Open();
        if RowQuery.Read() then;
        RowQuery.Close();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_Rollback_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        asserterror Error('trapped');
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_EmptyCodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Codeunit.Run(Codeunit::"TxO Empty");
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_InAssertError_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        asserterror begin
            Commit();
            Observer.Observe('type inside', Format(CurrentTransactionType()));
            Error('trapped');
        end;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type inside', 'UpdateNoLocks');
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_ReadThenInsert_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if Row.FindFirst() then;
        Row."Entry No." := 94029017;
        Row.Insert();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_InsertThenModify_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row."Entry No." := 94029018;
        Row.Insert();
        Row."Other No." := 1;
        Row.Modify();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_FieldTrigger_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.Validate("Commit Now", true);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_EventSubscriber_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Publisher.OnCommitNow();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_CodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"TxO Committer");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_CodeunitRunUsed_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('result', Format(Codeunit.Run(Codeunit::"TxO Committer")));
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('result', 'Yes');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_TryFunctionStatement_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Publisher.TryCommit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_LockTable_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.LockTable();
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_UpdLockRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Get_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Row.Get(-1) then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_FindSet_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Row.FindSet() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_FindFirst_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_StorageRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if IsolatedStorage.Contains('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SequenceExists_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if NumberSequence.Exists('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_QueryRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        RowQuery: Query "TxO Rows";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowQuery.Open();
        if RowQuery.Read() then;
        RowQuery.Close();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Rollback_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror Error('trapped');
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_EmptyCodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"TxO Empty");
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_InAssertError_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror begin
            Commit();
            Observer.Observe('type inside', Format(CurrentTransactionType()));
            Error('trapped');
        end;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type inside', 'Update');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ReadThenInsert_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Row.FindFirst() then;
        Row."Entry No." := 94029035;
        Row.Insert();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_InsertThenModify_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 94029036;
        Row.Insert();
        Row."Other No." := 1;
        Row.Modify();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_FieldTrigger_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Row.Validate("Commit Now", true);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_EventSubscriber_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Publisher.OnCommitNow();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_CodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Codeunit.Run(Codeunit::"TxO Committer");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_CodeunitRunUsed_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('result', Format(Codeunit.Run(Codeunit::"TxO Committer")));
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('result', 'Yes');
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_TryFunctionStatement_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Publisher.TryCommit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_Get_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        if Row.Get(-1) then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_FindSet_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        if Row.FindSet() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_FindFirst_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_StorageRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        if IsolatedStorage.Contains('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_SequenceExists_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        if NumberSequence.Exists('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_QueryRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        RowQuery: Query "TxO Rows";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        RowQuery.Open();
        if RowQuery.Read() then;
        RowQuery.Close();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_Rollback_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        asserterror Error('trapped');
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_EmptyCodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Codeunit.Run(Codeunit::"TxO Empty");
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_InAssertError_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        asserterror begin
            Commit();
            Observer.Observe('type inside', Format(CurrentTransactionType()));
            Error('trapped');
        end;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type inside', 'Snapshot');
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_FieldTrigger_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Row.Validate("Commit Now", true);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_EventSubscriber_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Publisher.OnCommitNow();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_CodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Codeunit.Run(Codeunit::"TxO Committer");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_CodeunitRunUsed_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('result', Format(Codeunit.Run(Codeunit::"TxO Committer")));
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('result', 'Yes');
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_TryFunctionStatement_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Publisher.TryCommit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_Get_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        if Row.Get(-1) then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_FindSet_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        if Row.FindSet() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_FindFirst_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_StorageRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        if IsolatedStorage.Contains('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_SequenceExists_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        if NumberSequence.Exists('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_QueryRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        RowQuery: Query "TxO Rows";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        RowQuery.Open();
        if RowQuery.Read() then;
        RowQuery.Close();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_Rollback_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        asserterror Error('trapped');
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_EmptyCodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Codeunit.Run(Codeunit::"TxO Empty");
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_InAssertError_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        asserterror begin
            Commit();
            Observer.Observe('type inside', Format(CurrentTransactionType()));
            Error('trapped');
        end;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type inside', 'Browse');
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_FieldTrigger_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Row.Validate("Commit Now", true);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_EventSubscriber_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Publisher.OnCommitNow();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_CodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Codeunit.Run(Codeunit::"TxO Committer");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_CodeunitRunUsed_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('result', Format(Codeunit.Run(Codeunit::"TxO Committer")));
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('result', 'Yes');
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_TryFunctionStatement_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Publisher.TryCommit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_Get_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        if Row.Get(-1) then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_FindSet_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        if Row.FindSet() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_FindFirst_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        if Row.FindFirst() then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_StorageRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        if IsolatedStorage.Contains('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_SequenceExists_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        if NumberSequence.Exists('TxO') then;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_QueryRead_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        RowQuery: Query "TxO Rows";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        RowQuery.Open();
        if RowQuery.Read() then;
        RowQuery.Close();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_Rollback_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        asserterror Error('trapped');
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_EmptyCodeunitRun_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Codeunit.Run(Codeunit::"TxO Empty");
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_InAssertError_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        asserterror begin
            Commit();
            Observer.Observe('type inside', Format(CurrentTransactionType()));
            Error('trapped');
        end;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type inside', 'Report');
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_UpdateNoLocks_ModelNone_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Update_ModelNone_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Update);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Snapshot_ModelNone_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Snapshot);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Browse_ModelNone_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Browse);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Report_ModelNone_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Report);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_InsertThenFindSetNext_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row."Entry No." := 94030601;
        Row.Insert();
        Row.SetRange("Entry No.", 94030601);
        if Row.FindSet() then
            repeat
                Rows += 1;
            until Row.Next() = 0;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_InsertThenCount_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row."Entry No." := 94030602;
        Row.Insert();
        Row.SetRange("Entry No.", 94030602);
        Rows := Row.Count();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_InsertThenIsEmpty_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        NoRow: Boolean;
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Row."Entry No." := 94030603;
        Row.Insert();
        Row.SetRange("Entry No.", 94030603);
        NoRow := Row.IsEmpty();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(NoRow));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('read', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_FindSetNext_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Row."Entry No." := 94030604;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Row.SetRange("Entry No.", 94030604);
        if Row.FindSet() then
            repeat
                Rows += 1;
            until Row.Next() = 0;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_Count_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Row."Entry No." := 94030605;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Row.SetRange("Entry No.", 94030605);
        Rows := Row.Count();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_IsEmpty_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        NoRow: Boolean;
    begin
        Row."Entry No." := 94030606;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Row.SetRange("Entry No.", 94030606);
        NoRow := Row.IsEmpty();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(NoRow));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Expect('read', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_FindSetNext_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Row."Entry No." := 94030607;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Row.SetRange("Entry No.", 94030607);
        if Row.FindSet() then
            repeat
                Rows += 1;
            until Row.Next() = 0;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_Count_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Row."Entry No." := 94030608;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Row.SetRange("Entry No.", 94030608);
        Rows := Row.Count();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_IsEmpty_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        NoRow: Boolean;
    begin
        Row."Entry No." := 94030609;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        Row.SetRange("Entry No.", 94030609);
        NoRow := Row.IsEmpty();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(NoRow));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Expect('read', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_FindSetNext_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Row."Entry No." := 94030610;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Row.SetRange("Entry No.", 94030610);
        if Row.FindSet() then
            repeat
                Rows += 1;
            until Row.Next() = 0;
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_Count_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Rows: Integer;
    begin
        Row."Entry No." := 94030611;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Row.SetRange("Entry No.", 94030611);
        Rows := Row.Count();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(Rows));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Expect('read', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_IsEmpty_TypeAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        NoRow: Boolean;
    begin
        Row."Entry No." := 94030612;
        Row.Insert();
        Commit();
        CurrentTransactionType(TransactionType::Report);
        Row.SetRange("Entry No.", 94030612);
        NoRow := Row.IsEmpty();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('read', Format(NoRow));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Expect('read', 'No');
        Observer.Verify();
    end;
}

codeunit 94031 "TxO Type Next Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_FirstTest()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Update_ModelNone_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ModelNone_b_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Update_ModelNone_c_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ModelNone_d_NextTestAfterOneThatSetsNothing_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ModelNone_e_SetsSnapshotThenUpdateNoLocks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type set', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type set', 'Snapshot');
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Update_ModelNone_f_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ModelNone_g_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Update_ModelNone_h_SetsAndCommits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Update);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ModelNone_i_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Snapshot_ModelNone_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_ModelNone_b_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Snapshot_ModelNone_c_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_ModelNone_d_NextTestAfterOneThatSetsNothing_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_ModelNone_e_SetsUpdate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Snapshot_ModelNone_f_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_ModelNone_g_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Snapshot_ModelNone_h_SetsAndCommits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Snapshot);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_ModelNone_i_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Browse_ModelNone_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_ModelNone_b_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Browse_ModelNone_c_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_ModelNone_d_NextTestAfterOneThatSetsNothing_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_ModelNone_e_SetsUpdate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Browse_ModelNone_f_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_ModelNone_g_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Browse_ModelNone_h_SetsAndCommits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Browse);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_ModelNone_i_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Report_ModelNone_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_ModelNone_b_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Report_ModelNone_c_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_ModelNone_d_NextTestAfterOneThatSetsNothing_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_ModelNone_e_SetsUpdate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Report_ModelNone_f_NextTestOfModelNone_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_ModelNone_g_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Report_ModelNone_h_SetsAndCommits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Report);
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_ModelNone_i_NextTest_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_ModelNone_SetsUpdateNoLocksBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Read_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Row.FindFirst() then;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Read_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_LockTable_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row.LockTable();
        if Row.FindFirst() then;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_LockTable_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_Update_AutoRollback_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_AutoRollback_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_Update_AutoRollbackRead_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        CurrentTransactionType(TransactionType::Update);
        if Row.FindFirst() then;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_AutoRollbackRead_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_NextIsAutoRollback_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_Update_NextIsAutoRollback_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Write_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 94025001;
        Row.Insert();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Write_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
        Row: Record "TxO Row";
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Observer.Observe('row of the test before', Format(Row.Get(94025001)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('row of the test before', 'Yes');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_Update_WriteAutoRollback_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 94025002;
        Observer.Observe('inserted', Format(Row.Insert()));
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('inserted', 'Yes');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_WriteAutoRollback_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
        Row: Record "TxO Row";
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Observer.Observe('row of the test before', Format(Row.Get(94025002)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('row of the test before', 'No');
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Rollback_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror Error('trapped');
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_Rollback_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_EmptyCodeunitRun_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"TxO Empty");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_EmptyCodeunitRun_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInCodeunitRun_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        Codeunit.Run(Codeunit::"TxO Setter");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInCodeunitRun_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInTryFunction_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Codeunit "TxO Setter";
    begin
        Commit();
        Setter.TrySet();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInTryFunction_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInSubscriber_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Codeunit "TxO Setter";
    begin
        Commit();
        Setter.OnSetNow();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInSubscriber_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInAssertError_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        asserterror begin
            CurrentTransactionType(TransactionType::Update);
            Error('trapped');
        end;
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_SetInAssertError_b_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Observe('type', TypeAtStart);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_TwoTestsBefore_a_Sets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_TwoTestsBefore_b_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
    end;

    [Test]
    procedure TxO_Update_TwoTestsBefore_c_TypeAtStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('type', Format(CurrentTransactionType()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94032 "TxO ReadBefore Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ReadBefore_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94033 "TxO ReadBefore Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ReadBefore_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94034 "TxO ReadBefore Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ReadBefore_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94035 "TxO ReadBefore Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ReadBefore_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94036 "TxO LockBefore Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_LockBefore_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row.LockTable();
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94037 "TxO LockBefore Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_LockBefore_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row.LockTable();
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94038 "TxO LockBefore Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_LockBefore_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row.LockTable();
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94039 "TxO LockBefore Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_LockBefore_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row.LockTable();
        if Row.FindFirst() then;
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94040 "TxO WriteBefore Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_WriteBefore_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94025003;
        Row.Insert();
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94041 "TxO WriteBefore Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_WriteBefore_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94025003;
        Row.Insert();
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94042 "TxO WriteBefore Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_WriteBefore_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94025003;
        Row.Insert();
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94043 "TxO WriteBefore Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_WriteBefore_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94025003;
        Row.Insert();
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94044 "TxO TestField Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_TestField_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.TestField("Entry No.");
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94045 "TxO TestField Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_TestField_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.TestField("Entry No.");
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94046 "TxO TestField Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_TestField_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.TestField("Entry No.");
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94047 "TxO TestField Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_TestField_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.TestField("Entry No.");
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94048 "TxO Get Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Get_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.Get(-1);
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94049 "TxO Get Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Get_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.Get(-1);
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94050 "TxO Get Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Get_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.Get(-1);
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94080 "TxO Get Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Get_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.Get(-1);
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94081 "TxO ErrorInfo Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ErrorInfo_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Info: ErrorInfo;
    begin
        Info.Message('Rolled back.');
        asserterror Error(Info);
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94082 "TxO ErrorInfo Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ErrorInfo_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Info: ErrorInfo;
    begin
        Info.Message('Rolled back.');
        asserterror Error(Info);
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94083 "TxO ErrorInfo Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ErrorInfo_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Info: ErrorInfo;
    begin
        Info.Message('Rolled back.');
        asserterror Error(Info);
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94084 "TxO ErrorInfo Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ErrorInfo_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Info: ErrorInfo;
    begin
        Info.Message('Rolled back.');
        asserterror Error(Info);
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94085 "TxO Substituted Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Substituted_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled %1.', 'back');
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94086 "TxO Substituted Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Substituted_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled %1.', 'back');
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94087 "TxO Substituted Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Substituted_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled %1.', 'back');
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94088 "TxO Substituted Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_Substituted_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled %1.', 'back');
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94089 "TxO AutoRollback Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FirstTest_AutoRollback_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94090 "TxO AutoRollback Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FirstTest_AutoRollback_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94091 "TxO AutoRollback Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FirstTest_AutoRollback_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94092 "TxO AutoRollback Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure FirstTest_AutoRollback_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94093 "TxO ModelNone Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure FirstTest_ModelNone_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94094 "TxO ModelNone Snapshot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure FirstTest_ModelNone_SetSnapshot_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Snapshot);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Snapshot');
        Observer.Verify();
    end;
}

codeunit 94095 "TxO ModelNone Browse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure FirstTest_ModelNone_SetBrowse_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Browse);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Browse');
        Observer.Verify();
    end;
}

codeunit 94096 "TxO ModelNone Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure FirstTest_ModelNone_SetReport_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Rolled back.');
        CurrentTransactionType(TransactionType::Report);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Report');
        Observer.Verify();
    end;
}

codeunit 94097 "TxO AutoRollback Commit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_AfterFindFirst_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        if Row.FindFirst() then;
        asserterror Commit();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_AfterLockTable_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row.LockTable();
        asserterror Commit();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_AfterReadAndInsert_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        if Row.FindFirst() then;
        Row."Entry No." := 94029903;
        Row.Insert();
        asserterror Commit();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_AfterQueryRead_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        RowQuery: Query "TxO Rows";
    begin
        RowQuery.Open();
        if RowQuery.Read() then;
        RowQuery.Close();
        asserterror Commit();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_FieldTrigger_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror Row.Validate("Commit Now", true);
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_EventSubscriber_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "TxO Committer";
    begin
        asserterror Publisher.OnCommitNow();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_Report_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        CommitReport: Report "TxO Commit Report";
    begin
        asserterror CommitReport.Run();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure TxO_AutoRollback_Commit_PageOpen_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        CommitPage: TestPage "TxO Commit Page";
    begin
        asserterror CommitPage.OpenView();
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    [HandlerFunctions('CommitMessageHandler')]
    procedure TxO_AutoRollback_Commit_MessageHandler_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Message('Commit now');
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    [HandlerFunctions('CommitConfirmHandler')]
    procedure TxO_AutoRollback_Commit_ConfirmHandler_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Confirmed: Boolean;
    begin
        asserterror Confirmed := Confirm('Commit now');
        Observer.ObserveError('Commit');
        Observer.Expect('Commit|text', 'Tests cannot call the Commit function if TransactionModel property is set to AutoRollback.');
        Observer.Expect('Commit|code', 'TestExplicitCommitNotAllowed');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    [HandlerFunctions('ErrorMessageHandler')]
    procedure TxO_AutoRollback_ErrorInMessageHandler_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Message('Raise now');
        Observer.ObserveError('Error');
        Observer.Expect('Error|text', 'Raised in the handler.');
        Observer.Expect('Error|code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    [HandlerFunctions('ErrorConfirmHandler')]
    procedure TxO_AutoRollback_ErrorInConfirmHandler_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Confirmed: Boolean;
    begin
        asserterror Confirmed := Confirm('Raise now');
        Observer.ObserveError('Error');
        Observer.Expect('Error|text', 'Raised in the handler.');
        Observer.Expect('Error|code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure CommitMessageHandler(Message: Text[1024])
    begin
        Commit();
    end;

    [MessageHandler]
    procedure ErrorMessageHandler(Message: Text[1024])
    begin
        Error('Raised in the handler.');
    end;

    [ConfirmHandler]
    procedure ErrorConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Error('Raised in the handler.');
    end;

    [ConfirmHandler]
    procedure CommitConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Commit();
        Reply := true;
    end;
}

codeunit 94098 "TxO Update Report Tx"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_FirstTest()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        // The first write of the table in the session.
        Row."Entry No." := 94026000;
        Row.Insert();
        Commit();
    end;

    [Test]
    procedure TxO_Update_InsertSubscriberWrites_Run()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
        Writer: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Writer."Entry No." := 94026001;
        Writer."Subscriber No." := 94027001;
        Writer.Insert();
        UpdateReport.SetMarker(94028001);
        UpdateReport.Run();
        Observer.Observe('marker after the run', Format(Row.Get(94028001)));
        Observer.Observe('row', Format(Row.Get(94026001)));
        Observer.Observe('row of the subscriber', Format(Row.Get(94027001)));
        asserterror Error('trapped');
        Observer.Observe('marker after a rollback', Format(Row.Get(94028001)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after the run', 'Yes');
        Observer.Expect('row', 'Yes');
        Observer.Expect('row of the subscriber', 'Yes');
        Observer.Expect('marker after a rollback', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_ValidateTriggerReads_Run()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
        Writer: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Writer.Validate("Read Now", true);
        UpdateReport.SetMarker(94028002);
        UpdateReport.Run();
        Observer.Observe('marker after the run', Format(Row.Get(94028002)));
        Observer.Observe('field the trigger sets', Format(Writer."Other No."));
        asserterror Error('trapped');
        Observer.Observe('marker after a rollback', Format(Row.Get(94028002)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after the run', 'Yes');
        Observer.Expect('field the trigger sets', '1');
        Observer.Expect('marker after a rollback', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_RecordRefInsert_Run()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
        RowRef: RecordRef;
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowRef.Open(Database::"TxO Row");
        RowRef.Field(1).Value := 94026003;
        RowRef.Insert();
        UpdateReport.SetMarker(94028003);
        UpdateReport.Run();
        Observer.Observe('marker after the run', Format(Row.Get(94028003)));
        Observer.Observe('row', Format(Row.Get(94026003)));
        asserterror Error('trapped');
        Observer.Observe('marker after a rollback', Format(Row.Get(94028003)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after the run', 'Yes');
        Observer.Expect('row', 'Yes');
        Observer.Expect('marker after a rollback', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_RecordRefFindFirst_Run()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
        RowRef: RecordRef;
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        RowRef.Open(Database::"TxO Row");
        Observer.Observe('found', Format(RowRef.FindFirst()));
        UpdateReport.SetMarker(94028004);
        UpdateReport.Run();
        Observer.Observe('marker after the run', Format(Row.Get(94028004)));
        asserterror Error('trapped');
        Observer.Observe('marker after a rollback', Format(Row.Get(94028004)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('found', 'Yes');
        Observer.Expect('marker after the run', 'Yes');
        Observer.Expect('marker after a rollback', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_NoSet_RunInAssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
    begin
        Commit();
        asserterror begin
            UpdateReport.SetMarker(94026005);
            UpdateReport.Run();
            Error('trapped');
        end;
        Observer.Observe('marker after a rollback', Format(Row.Get(94026005)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_UpdateNoLocks_RunInAssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        asserterror begin
            UpdateReport.SetMarker(94026006);
            UpdateReport.Run();
            Error('trapped');
        end;
        Observer.Observe('marker after a rollback', Format(Row.Get(94026006)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Snapshot_RunInAssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        asserterror begin
            UpdateReport.SetMarker(94026007);
            UpdateReport.Run();
            Error('trapped');
        end;
        Observer.Observe('marker after a rollback', Format(Row.Get(94026007)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Browse_RunInAssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        asserterror begin
            UpdateReport.SetMarker(94026008);
            UpdateReport.Run();
            Error('trapped');
        end;
        Observer.Observe('marker after a rollback', Format(Row.Get(94026008)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Report_RunInAssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Report);
        asserterror begin
            UpdateReport.SetMarker(94026009);
            UpdateReport.Run();
            Error('trapped');
        end;
        Observer.Observe('marker after a rollback', Format(Row.Get(94026009)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Update_InsertTriggerWrites_Run()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        UpdateReport: Report "TxO Update Report";
        Writer: Record "TxO Row";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Writer."Entry No." := 94026010;
        Writer."Other No." := 94027010;
        Writer.Insert(true);
        UpdateReport.SetMarker(94028010);
        UpdateReport.Run();
        Observer.Observe('marker after the run', Format(Row.Get(94028010)));
        Observer.Observe('row', Format(Row.Get(94026010)));
        Observer.Observe('row of the trigger', Format(Row.Get(94027010)));
        asserterror Error('trapped');
        Observer.Observe('marker after a rollback', Format(Row.Get(94028010)));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('marker after the run', 'Yes');
        Observer.Expect('row', 'Yes');
        Observer.Expect('row of the trigger', 'Yes');
        Observer.Expect('marker after a rollback', 'No');
        Observer.Verify();
    end;
}

codeunit 94099 "TxO Plain Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_PlainReport_FirstOfTheCodeunit_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterAtUpdate_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterAtSnapshot_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterAtBrowse_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Browse);
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterAtReport_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Report);
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterThenCommit_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PlainReport.Run();
        Commit();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterStatic_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Report.Run(Report::"TxO Plain Report");
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterModal_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PlainReport.RunModal();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterAfterARead_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
        Row: Record "TxO Row";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Row.FindFirst() then;
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_LaterAfterAnInsert_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
        Row: Record "TxO Row";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Row."Entry No." := 94029901;
        Row.Insert();
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;
}

codeunit 94103 "TxO Plain Report Twice"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_PlainReport_TwiceInOneTransaction_TypeAfterEach()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PlainReport.Run();
        Observer.Observe('type after the first', Format(CurrentTransactionType()));
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type after the first', 'Update');
        Observer.Expect('type', 'Update');
        Observer.Expect('report runs', '2');
        Observer.Verify();
    end;
}

codeunit 94104 "TxO Plain Report NoLocks"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_PlainReport_FirstAtUpdateNoLocks_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_PlainReport_FirstAtUpdateAfterOneAtUpdateNoLocks_TypeAfter()
    var
        Observer: Codeunit "Probe Observer";
        PlainReport: Report "TxO Plain Report";
        ReportCount: Codeunit "TxO Report Count";
    begin
        BindSubscription(ReportCount);
        Commit();
        CurrentTransactionType(TransactionType::Update);
        PlainReport.Run();
        Observer.Observe('type', Format(CurrentTransactionType()));
        Observer.Observe('report runs', Format(ReportCount.Runs()));
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'UpdateNoLocks');
        Observer.Expect('report runs', '1');
        Observer.Verify();
    end;
}

codeunit 94105 "TxO ReadThenWrite Update"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FirstTest_ReadThenWrite_SetUpdate_TakesEffect()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        asserterror begin
            if Row.FindFirst() then;
            Row."Entry No." := 94029902;
            Row.Insert();
            Error('trapped');
        end;
        CurrentTransactionType(TransactionType::Update);
        Observer.Observe('type', Format(CurrentTransactionType()));
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Observer.Expect('type', 'Update');
        Observer.Verify();
    end;
}

codeunit 94106 "TxO Commit Control"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxO_FirstTest()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Commit();
    end;

    [Test]
    procedure TxO_Control_NoCommit_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94028001;
        Row.Insert();
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028001)));
        Observer.Expect('row after a rollback', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Control_FieldTrigger_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94028002;
        Row.Insert();
        Row.Validate("Commit Now", true);
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028002)));
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Control_EventSubscriber_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Publisher: Codeunit "TxO Committer";
    begin
        Row."Entry No." := 94028003;
        Row.Insert();
        Publisher.OnCommitNow();
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028003)));
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Control_CodeunitRun_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94028004;
        Row.Insert();
        Codeunit.Run(Codeunit::"TxO Committer");
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028004)));
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Control_TryFunctionStatement_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        Publisher: Codeunit "TxO Committer";
    begin
        Row."Entry No." := 94028005;
        Row.Insert();
        Publisher.TryCommit();
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028005)));
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Control_CodeunitRunUsed_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        WriteAndCommit: Codeunit "TxO Write And Commit";
    begin
        WriteAndCommit.SetRow(94028006);
        Observer.Observe('result', Format(WriteAndCommit.Run()));
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028006)));
        Observer.Expect('result', 'No');
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxO_Control_InAssertError_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94028007;
        Row.Insert();
        asserterror begin
            Commit();
            Error('trapped');
        end;
        Observer.Observe('row after a rollback', Format(Row.Get(94028007)));
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Control_ModelNoneCodeunitRunUsed_RowAfterRollback()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
        WriteAndCommit: Codeunit "TxO Write And Commit";
    begin
        WriteAndCommit.SetRow(94028008);
        Observer.Observe('result', Format(WriteAndCommit.Run()));
        asserterror Error('trapped');
        Observer.Observe('row after a rollback', Format(Row.Get(94028008)));
        Observer.Expect('result', 'No');
        Observer.Expect('row after a rollback', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure TxO_Control_ModelNone_WriteInTheTest_TextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TxO Row";
    begin
        Row."Entry No." := 94028099;
        asserterror Row.Insert();
        Observer.ObserveError('Insert');
        Observer.Expect('Insert|text', 'A transaction must be started before changes can be made to the database.');
        Observer.Expect('Insert|code', 'DB:BWTMissing');
        Observer.Verify();
    end;
}
