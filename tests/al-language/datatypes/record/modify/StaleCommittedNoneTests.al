// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-transactionmodel-attribute
// Scope: in-scope
// Fixtures used: the objects of StaleCommittedNoneObjects.al
// local object: the test codeunits differ in TestPermissions and in the test before the cell, and hold no log.
// Probe: al-runner issue 12735. A test seeds and commits row A, a TransactionModel None test runs, and the test after it makes a
// stale write (Get into B, Modify by another variable, Modify of B). Each codeunit flips one fact of the first pair. The method
// order is part of the cells. The values are the ones BC produced on BC 28.5. BC 27.5 differs in D3 and M3, where it raises
// DB:RecordChanged; those two tests hold both values. The cause is the test route, not TestPermissions: the CI runs a codeunit
// with TestPermissions = Disabled on the TestRunnerHub from BC 28 on, and every other codeunit under the page runner.
// BC versions: 27+

// TestPermissions = Disabled, the None test reads and writes, the cell is AutoCommit.
codeunit 99640 "SWN Disabled Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "SWN Cells";

    [Test]
    procedure D1_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure D2_None()
    begin
        asserterror Cells.Stale();
        Cells.VerifyNoTransaction();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure D3_AutoCommit_AfterNone_Written()
    begin
        asserterror Cells.Stale();
#if BC28PLUS
        Cells.VerifyAccepted();
#else
        Cells.VerifyRecordChanged();
#endif
    end;
}

// The same three tests without the TestPermissions property.
codeunit 99641 "SWN Default Perm Tests"
{
    Subtype = Test;

    var
        Cells: Codeunit "SWN Cells";

    [Test]
    procedure P1_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure P2_None()
    begin
        asserterror Cells.Stale();
        Cells.VerifyNoTransaction();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure P3_AutoCommit_AfterNone_RaisesRecordChanged()
    begin
        asserterror Cells.Stale();
        Cells.VerifyRecordChanged();
    end;
}

// TestPermissions = Disabled, the cell has no TransactionModel attribute.
codeunit 99642 "SWN Default Model Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "SWN Cells";

    [Test]
    procedure M1_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure M2_None()
    begin
        asserterror Cells.Stale();
        Cells.VerifyNoTransaction();
    end;

    [Test]
    procedure M3_DefaultModel_AfterNone()
    begin
        asserterror Cells.Stale();
#if BC28PLUS
        Cells.VerifyAccepted();
#else
        Cells.VerifyRecordChanged();
#endif
    end;
}

// TestPermissions = Disabled, the None test is empty.
codeunit 99650 "SWN Empty None Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "SWN Cells";

    [Test]
    procedure E1_Seed()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure E2_EmptyNone()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E3_AutoCommit_AfterEmptyNone()
    begin
        asserterror Cells.Stale();
        Cells.VerifyRecordChanged();
    end;
}
