namespace ALLanguage.IsolationProbe;

// What a test runner resets between the [Test] methods of ONE test codeunit (AL Runner #4826).
//
// Run by the Windows nightly twice: under "Isol Probe Runner Function" (61300,
// TestIsolation = Function) and under the control "Isol Probe Runner Codeunit" (61301).
// OnRun counts itself and inserts a row; T1 sets an AL global, a call counter, a
// SingleInstance field and a row; T2-T7 each read one of them back. The methods are named
// T1..T7 so declaration order and name order agree.
//
// Each assertion states ONE reading: the test codeunit instance is reused across its test
// methods, and Function isolation rolls back the database after each one. A failure message
// carries the observed value, so a red row is itself the measurement:
//   T2 observed 0      -> the AL global was reset: a fresh instance per test.
//   T3 observed 1      -> the same, counted: no earlier test ran on this instance.
//   T4 observed 0      -> SingleInstance state was reset between tests.
//   T5 found the row   -> the database was NOT rolled back after T1 (expected under 61301).
//   T6 no ONRUN row    -> the per-test rollback also discarded what OnRun wrote.
//   T7 observed 0 / 2+ -> OnRun did not run on this instance / ran more than once.
codeunit 61302 "Isol Probe Fixture"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalMark: Integer;
        CallCount: Integer;
        OnRunCount: Integer;

    trigger OnRun()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        OnRunCount += 1;
        if not ProbeRow.Get('ONRUN') then begin
            ProbeRow."Key" := 'ONRUN';
            ProbeRow.Insert();
        end;
    end;

    [Test]
    procedure T1_SetsGlobalCounterSingleInstanceAndRow()
    var
        ProbeRow: Record "Isol Probe Row";
        ProbeSingleInstance: Codeunit "Isol Probe Single Instance";
    begin
        CallCount += 1;
        GlobalMark := 4826;
        ProbeSingleInstance.SetMark(4826);
        if ProbeRow.Get('MARK') then
            ProbeRow.Delete();
        ProbeRow."Key" := 'MARK';
        ProbeRow.Insert();

        ExpectInteger(1, CallCount, 'T1 must be the first test to run on its instance');
        if not ProbeRow.Get('MARK') then
            Error('T1 could not read back the row it inserted');
    end;

    [Test]
    procedure T2_GlobalSetByT1IsStillSet()
    begin
        CallCount += 1;
        ExpectInteger(4826, GlobalMark, 'AL global set to 4826 by T1 (0 means a fresh codeunit instance per test)');
    end;

    [Test]
    procedure T3_CallCounterCountsEveryEarlierTest()
    begin
        CallCount += 1;
        ExpectInteger(3, CallCount, 'call counter incremented by T1, T2 and T3 (1 means a fresh codeunit instance per test)');
    end;

    [Test]
    procedure T4_SingleInstanceSetByT1IsStillSet()
    var
        ProbeSingleInstance: Codeunit "Isol Probe Single Instance";
    begin
        CallCount += 1;
        ExpectInteger(4826, ProbeSingleInstance.GetMark(), 'SingleInstance mark set to 4826 by T1 (0 means SingleInstance state was reset)');
    end;

    [Test]
    procedure T5_RowInsertedByT1IsRolledBack()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        CallCount += 1;
        if ProbeRow.Get('MARK') then
            Error('The row T1 inserted is still there in T5: the database was not rolled back after T1 (expected under TestIsolation = Codeunit, not Function)');
    end;

    [Test]
    procedure T6_RowInsertedByOnRunIsStillThere()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        CallCount += 1;
        if not ProbeRow.Get('ONRUN') then
            Error('The row OnRun inserted is gone in T6: the per-test rollback returned to the state before OnRun, not after it');
    end;

    [Test]
    procedure T7_OnRunRanOnceOnThisInstance()
    begin
        CallCount += 1;
        ExpectInteger(1, OnRunCount, 'OnRun executions counted on the instance T7 runs on (0 means OnRun ran on a different instance)');
    end;

    // T8-T11 (AL Runner issue 5788, writer RX): a test whose LAST statement is an Insert of a key that already
    // exists. The duplicate's error is deferred (record/TestRecordRuntimeTextsAndViews.al:180), so the test method
    // itself never sees it. Whether the test fails, with which text, can only be seen as the runner's result for
    // the test: a test runner cannot be started from a test (events/lt-trigger-pins/PTestRunnerTriggers.al), and
    // the main corpus may hold no test that fails on purpose. T8 and T10 are expected to FAIL; their failure
    // message is the measurement. T9 and T11 read, in the next test, what the failed test left behind.
    // Keys start with RX, so T1-T7 are not affected; they run before these tests.
    [Test]
    procedure T8_EndsWithDeferredDuplicateInsert()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXDUP') then
            ProbeRow.Delete();
        ProbeRow."Key" := 'RXDUP';
        ProbeRow.Insert();
        ProbeRow."Key" := 'RXDUP';
        ProbeRow.Insert();
    end;

    [Test]
    procedure T9_RowOfT8IsGoneAfterItsDeferredDuplicate()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXDUP') then
            Error('The row T8 inserted before its duplicate (RXDUP) is still there in T9: the failed test was not rolled back');
    end;

    [Test]
    procedure T10_EndsWithDeferredDuplicateInsertAfterCommit()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXCOMMIT') then
            ProbeRow.Delete();
        ProbeRow."Key" := 'RXCOMMIT';
        ProbeRow.Insert();
        Commit();
        ProbeRow."Key" := 'RXCOMMIT';
        ProbeRow.Insert();
    end;

    [Test]
    procedure T11_CommittedRowOfT10IsGone()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXCOMMIT') then
            Error('The row T10 inserted and committed before its duplicate (RXCOMMIT) is still there in T11: the Commit outlived the failed test');
    end;

    // T12-T17 (al-runner issue 10317): the T8/T9 pair under the other TransactionModels and after a Commit that
    // [CommitBehavior(CommitBehavior::Ignore)] ignores. Standalone measurement on BC 27.5, 28.5 and 29.0 under
    // the app's own runners 61300 (Function) and 61301 (Codeunit): T12 (AutoCommit) and T16 (default, ignored Commit) FAIL with the duplicate's
    // "already exists" text, T14 (AutoRollback) PASSES; T13, T15 and T17 find no row. The main corpus cells are in
    // record/duplicate-insert/Y7407DuplicateInsertBuffer.al (the Tx* tests).
    [TransactionModel(TransactionModel::AutoCommit)]
    [Test]
    procedure T12_AutoCommitEndsWithDeferredDuplicateInsert()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        ProbeRow."Key" := 'RXACDUP';
        ProbeRow.Insert();
        ProbeRow."Key" := 'RXACDUP';
        ProbeRow.Insert();
    end;

    [Test]
    procedure T13_RowOfT12IsGone()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXACDUP') then
            Error('The row T12 inserted before its duplicate (RXACDUP) is still there in T13: the failed AutoCommit test was not rolled back');
    end;

    [TransactionModel(TransactionModel::AutoRollback)]
    [Test]
    procedure T14_AutoRollbackEndsWithDeferredDuplicateInsert()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        ProbeRow."Key" := 'RXARDUP';
        ProbeRow.Insert();
        ProbeRow."Key" := 'RXARDUP';
        ProbeRow.Insert();
    end;

    [Test]
    procedure T15_RowOfT14IsGone()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXARDUP') then
            Error('The row T14 inserted before its duplicate (RXARDUP) is still there in T15: the AutoRollback test was not rolled back');
    end;

    [Test]
    procedure T16_EndsWithIgnoredCommitAfterDeferredDuplicateInsert()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        ProbeRow."Key" := 'RXIGNDUP';
        ProbeRow.Insert();
        ProbeRow."Key" := 'RXIGNDUP';
        ProbeRow.Insert();
        CommitIgnored();
    end;

    [Test]
    procedure T17_RowOfT16IsGone()
    var
        ProbeRow: Record "Isol Probe Row";
    begin
        if ProbeRow.Get('RXIGNDUP') then
            Error('The row T16 inserted before its duplicate (RXIGNDUP) is still there in T17: the ignored Commit outlived the failed test');
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure CommitIgnored()
    begin
        Commit();
    end;

    local procedure ExpectInteger(Expected: Integer; Actual: Integer; What: Text)
    begin
        if Actual <> Expected then
            Error('%1: expected %2, observed %3', What, Expected, Actual);
    end;
}
