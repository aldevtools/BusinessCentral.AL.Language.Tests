// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-currenttransactiontype-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// local object: a TransactionType = Update report run without its request page after one more step between the start of
//   the test and the run, and the session's transaction type at the run, are what is under test
// Fixtures used: shared Assert (60021); own table 95001, report 95000, codeunits 95247 to 95279, 95282, 95283 and 95285 (TxV Runs)
// Probe (al-runner issues 6924 and 8976): the sibling of "TxU Update Report Tests". Each test codeunit holds one step
//   shape, after an empty first test so that the shape does not start in the test runner's transaction. A run in the
//   session's Update type passes; a run at another type with a pending write stops the transaction.
//   Every test that reaches its end resets the type, as the type carries into the next test.
//   Every step shape also asserts how often the report's OnPreReport ran: 0 where the run stops the transaction.
// BC versions: 27, 28, 29
table 95001 "TxV Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Touched; Boolean) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

report 95000 "TxV Update Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    dataset
    {
        dataitem(TxVRow; "TxV Row")
        {
            trigger OnAfterGetRecord()
            begin
                Touched := true;
                Modify();
            end;
        }
    }

    trigger OnPreReport()
    var
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Add();
    end;
}

// Counts the report's runs in memory, so that counting adds no read or write to the transaction shape under test.
// singleinstance-shared-on-purpose: every test calls Reset before it counts, so no test reads another test's count.
codeunit 95285 "TxV Runs"
{
    SingleInstance = true;

    var
        Runs: Integer;

    procedure Reset()
    begin
        Runs := 0;
    end;

    procedure Add()
    begin
        Runs += 1;
    end;

    procedure Expect(Expected: Integer)
    begin
        if Runs <> Expected then
            Error('TxV: the report ran %1 times, expected %2', Runs, Expected);
    end;
}

codeunit 95247 "TxV Writer"
{
    trigger OnRun()
    var
        TxVRow: Record "TxV Row";
    begin
        TxVRow."Entry No." := 3;
        TxVRow.Insert();
    end;
}

codeunit 95248 "TxV Committer"
{
    trigger OnRun()
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
    end;
}

codeunit 95249 "TxV Publisher"
{
    procedure Raise()
    begin
        OnCommitPoint();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCommitPoint()
    begin
    end;
}

codeunit 95250 "TxV Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxV Publisher", 'OnCommitPoint', '', false, false)]
    local procedure CommitSetUpdateAndRun()
    var
        TxVReport: Report "TxV Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TxVReport.Run();
    end;
}

codeunit 95251 "TxV Library"
{
    procedure RefreshThenError(Modal: Boolean)
    var
        TxVReport: Report "TxV Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if Modal then
            TxVReport.RunModal()
        else
            TxVReport.Run();
        Error('after the run');
    end;

    procedure TrapBlockThenError()
    var
        TxVReport: Report "TxV Update Report";
    begin
        asserterror begin
            Commit();
            CurrentTransactionType(TransactionType::Update);
            TxVReport.RunModal();
            Error('after the run');
        end;
    end;

    procedure CommitAndSet()
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
    end;

    procedure RunThenError()
    var
        TxVReport: Report "TxV Update Report";
    begin
        TxVReport.RunModal();
        Error('after the run');
    end;
}

codeunit 95252 "TxV 00 SecondRunAfterWorldComm"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure SecondRunAfterWorldCommit()
    var
        First: Report "TxV Update Report";
        Second: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        First.UseRequestPage(false);
        First.Run();
        Second.UseRequestPage(false);
        Second.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(2);
    end;
}

codeunit 95253 "TxV 01 ReadBeforeRun"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure ReadBeforeRun()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        if TxVRow.FindFirst() then;
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95254 "TxV 02 AfterTrappedRollback"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure AfterTrappedRollback()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        asserterror Error('trapped');
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95255 "TxV 03 AfterCodeunitRun"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure AfterCodeunitRun()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Codeunit.Run(Codeunit::"TxV Writer");
        TxVReport.UseRequestPage(false);
        asserterror TxVReport.Run();
        Assert.ExpectedError('An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(0);
    end;
}

codeunit 95256 "TxV 04 SetSnapshotAtTestStart"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure SetSnapshotAtTestStart()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CurrentTransactionType(TransactionType::Snapshot);
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95257 "TxV 08 SetUpdateAtStartReadThe"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure SetUpdateAtStartReadThenWrite()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CurrentTransactionType(TransactionType::Update);
        if TxVRow.FindFirst() then;
        TxVRow."Entry No." := 11;
        TxVRow.Insert();
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95258 "TxV 09 CommitSetUpdateReadWrit"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateReadWriteTwoRuns()
    var
        TxVRow: Record "TxV Row";
        First: Report "TxV Update Report";
        Second: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TxVRow."Entry No." := 13;
        TxVRow.Insert();
        First.Run();
        Second.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(2);
    end;
}

codeunit 95259 "TxV 10 CommitKeepsUpdateNoSet"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitKeepsUpdateNoSet()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CurrentTransactionType(TransactionType::Update);
        TxVRow."Entry No." := 12;
        TxVRow.Insert();
        Commit();
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95260 "TxV 11 CommitSetUpdateCodeunit"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateCodeunitRunBetween()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        Codeunit.Run(Codeunit::"TxV Writer");
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95261 "TxV 12 CommitSetUpdateTwice"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateTwice()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        CurrentTransactionType(TransactionType::Update);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95262 "TxV 13 CommitSetUpdateLockTabl"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateLockTable()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TxVRow.LockTable();
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95263 "TxV 14 CommitSetUpdateRunInTry"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateRunInTry()
    var
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if TryRun() then;
        if GetLastErrorText() <> '' then
            Error(GetLastErrorText());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;

    [TryFunction]
    local procedure TryRun()
    var
        TxVReport: Report "TxV Update Report";
    begin
        TxVReport.Run();
    end;
}

codeunit 95264 "TxV 15 CommitSetUpdateRunInAss"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateRunInAssertError()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        asserterror begin
            TxVReport.Run();
            Error('after the run');
        end;
        Assert.ExpectedError('after the run');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95265 "TxV 16 LibraryStepsRunInAssert"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure LibraryStepsRunInAssertError()
    var
        TxVLibrary: Codeunit "TxV Library";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        asserterror TxVLibrary.RefreshThenError(false);
        Assert.ExpectedError('after the run');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95266 "TxV 17 LibraryTrapBlockInAsser"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure LibraryTrapBlockInAssertError()
    var
        TxVLibrary: Codeunit "TxV Library";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        TxVLibrary.TrapBlockThenError();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95267 "TxV 18 LibrarySplitStepsInAsse"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure LibrarySplitStepsInAssertError()
    var
        TxVLibrary: Codeunit "TxV Library";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        asserterror begin
            TxVLibrary.CommitAndSet();
            TxVLibrary.RunThenError();
        end;
        Assert.ExpectedError('after the run');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95268 "TxV 19 LocalStepsInAssertError"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure LocalStepsInAssertError()
    var
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        asserterror LocalStepsThenError();
        Assert.ExpectedError('after the run');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;

    local procedure LocalStepsThenError()
    var
        TxVReport: Report "TxV Update Report";
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TxVReport.RunModal();
        Error('after the run');
    end;
}

codeunit 95269 "TxV 20 CommitSetUpdateThreeRun"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateThreeRuns()
    var
        First: Report "TxV Update Report";
        Second: Report "TxV Update Report";
        Third: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        First.Run();
        Second.Run();
        Third.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(3);
    end;
}

codeunit 95270 "TxV 21 CommitSetSnapshotThenRe"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetSnapshotThenRead()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Snapshot);
        if TxVRow.FindFirst() then;
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95271 "TxV 22 SetUpdateAtStartDeleteA"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure SetUpdateAtStartDeleteAll()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CurrentTransactionType(TransactionType::Update);
        TxVRow.DeleteAll();
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95272 "TxV 23 CommitSetUpdateFindLast"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateFindLast()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        if TxVRow.FindLast() then;
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95273 "TxV 24 CommitSetUpdateRunInser"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateRunInsertRun()
    var
        TxVRow: Record "TxV Row";
        First: Report "TxV Update Report";
        Second: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        First.Run();
        TxVRow."Entry No." := 14;
        TxVRow.Insert();
        Second.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(2);
    end;
}

codeunit 95274 "TxV 25 CodeunitRunCommitsAndSe"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CodeunitRunCommitsAndSetsUpdate()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Codeunit.Run(Codeunit::"TxV Committer");
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95275 "TxV 26 CommitAndSetInAProcedur"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitAndSetInAProcedure()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CommitAndSetUpdate();
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;

    local procedure CommitAndSetUpdate()
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
    end;
}

codeunit 95276 "TxV 27 CommitIsolatedStorageRu"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitIsolatedStorageRun()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        IsolatedStorage.Set('k', 'v', DataScope::Module);
        asserterror TxVReport.Run();
        Assert.ExpectedError('An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(0);
    end;
}

codeunit 95277 "TxV 28 CommitSetUpdateIsolated"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateIsolatedStorageRun()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        IsolatedStorage.Set('k', 'v', DataScope::Module);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95278 "TxV 29 CommitSetUpdateRunInASu"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure CommitSetUpdateRunInASubscriber()
    var
        TxVPublisher: Codeunit "TxV Publisher";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        TxVPublisher.Raise();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95279 "TxV 38 AfterCommitWithoutWrite"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure UpdateReportAfterTypeSetToUpdate()
    var
        TxVRow: Record "TxV Row";
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        CurrentTransactionType(TransactionType::Update);
        TxVRow."Entry No." := 1;
        TxVRow.Insert();
        TxVRow.SetRange("Entry No.", 1);
        TxVReport.SetTableView(TxVRow);
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        TxVRow.Get(1);
        if not TxVRow.Touched then
            Error('The report did not touch the row');
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;

    [Test]
    procedure AfterCommitWithoutWrite()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        Commit();
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95282 "TxV 39 SetReportAtTestStart"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure SetReportAtTestStart()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CurrentTransactionType(TransactionType::Report);
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}

codeunit 95283 "TxV 40 SetBrowseAtTestStart"
{
    Subtype = Test;

    [Test]
    procedure Nothing()
    begin
    end;

    [Test]
    procedure SetBrowseAtTestStart()
    var
        TxVReport: Report "TxV Update Report";
        TxVRuns: Codeunit "TxV Runs";
    begin
        TxVRuns.Reset();
        CurrentTransactionType(TransactionType::Browse);
        TxVReport.UseRequestPage(false);
        TxVReport.Run();
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        TxVRuns.Expect(1);
    end;
}
