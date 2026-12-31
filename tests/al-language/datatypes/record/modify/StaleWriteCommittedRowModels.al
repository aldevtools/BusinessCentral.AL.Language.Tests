// TransactionModel cells of the stale write matrix in StaleWriteCommittedRowObjects.al. A test here may not commit before its
// cell, so the test right before it seeds and commits the rows. The method order is part of the cells.
// M04_AutoCommit and M13_AutoCommit_AfterNoneTest are a pair: they differ by the TransactionModel None test before.
codeunit 94125 "LT SW Model Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "LT SW Cells";

    [Test]
    procedure M01_Seed_Default()
    begin
        Cells.Seed();
    end;

    [Test]
    procedure M02_Default_NoWriteInTest_RaisesRecordChanged()
    begin
        // CLAIM: a test with no write and no Commit of its own, rows committed by the test before: the write raises DB:RecordChanged.
        asserterror Cells.Source('get');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure M03_Seed_AutoCommit()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M04_AutoCommit_RaisesRecordChanged()
    begin
        // CLAIM: TransactionModel AutoCommit, rows committed by the test before: the write raises DB:RecordChanged.
        asserterror Cells.Source('get');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure M05_Seed_AutoRollback()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure M06_AutoRollback_RaisesRecordChanged()
    begin
        // CLAIM: TransactionModel AutoRollback, rows committed by the test before: the write raises DB:RecordChanged.
        asserterror Cells.Source('get');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure M07_Seed_AutoRollbackReinserted()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure M08_AutoRollback_RowReinserted_Written()
    var
        Row: Record "LT SW Row";
    begin
        // CLAIM: TransactionModel AutoRollback, the test deletes row A and inserts it again before the reads: the stale write is accepted, n=11 is then stored in row A.
        Row.Get('A');
        Row.Delete();
        Row.N := 1;
        Row.Insert();
        asserterror Cells.Source('get');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure M09_Seed_None()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure M10_None_RaisesNoTransaction()
    begin
        // CLAIM: TransactionModel None, where A's Modify itself has no transaction: the write raises DB:BWTMissing.
        asserterror Cells.Source('get');
        Assert.ExpectedErrorCode('DB:BWTMissing');
        Assert.ExpectedError('A transaction must be started before changes can be made to the database.');
    end;

    [Test]
    procedure M11_Seed_AutoCommitAfterNone()
    begin
        Cells.Seed();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure M12_None_Predecessor_RaisesNoTransaction()
    begin
        // CLAIM: TransactionModel None, run again as the predecessor of the next test: the write raises DB:BWTMissing.
        asserterror Cells.Source('get');
        Assert.ExpectedErrorCode('DB:BWTMissing');
        Assert.ExpectedError('A transaction must be started before changes can be made to the database.');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M13_AutoCommit_AfterNoneTest_Written()
    begin
        // CLAIM: TransactionModel AutoCommit, run right after a TransactionModel None test: the stale write is accepted, n=11 is then stored in row A.
        asserterror Cells.Source('get');
        Assert.ExpectedError('DONE n=11');
    end;
}
