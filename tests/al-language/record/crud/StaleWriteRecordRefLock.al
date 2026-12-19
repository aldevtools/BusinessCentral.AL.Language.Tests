// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 59516, 59517 and 59520, helper codeunit 59519; another company of the database
// local object: the cells need a table that nothing else writes or locks
// Probe (AL Runner issue 10598): is a RecordRef.LockTable the same as a Record.LockTable for a write through an old buffer, whatever the buffer, the write and
//   the number of Commits are? Corpus pull request 2315 (StaleModifyRecordRefLock.al, not merged yet) measures it for one shape: the buffer of an Insert, one Commit,
//   Modify(false). Each cell here with a RecordRef lock has the same steps with a Record lock as its control, and the first four groups one without a lock.
// Every cell: the buffer of one variable, another variable modifies the row (Body 'other'), Commit, the lock step, then the write through the first
//   variable (Body 'stale').
//   Buffer: InsertBuffer, the variable inserted the row, in the transaction that the Commit closes; with TwoCommits there is a Commit after the Insert too.
//           GetBuffer, the variable read the committed row by Get before the other one modified it.
//   Write:  ModifyTrue, Modify(true); ModifyFalse, Modify(false); Delete, Delete(false); DeleteTrue, Delete(true).
//   Lock:   NoLock, RecordLock, RecordRefLock: of the table that is written.
//           OtherTable: of another table only. OtherTable_ThenThis: of another table and then of this one, both in the same way.
//           ThenCommit: of this table and then a Commit, which ends the lock.
//   write|text and write|code: the error of the write, 'none' without one. stored: Body of the row after the write, 'no row' without one.
//   Other buffers: OwnModifyBuffer, the variable inserted the row and then modified it in the same transaction.
//           GetInTransactionBuffer, it read by Get the row that another variable had inserted and not committed yet.
//   Other locks: GetTableLock, through a RecordRef from GetTable. ThenGet, ThenFindFirst: another variable reads the row after the lock.
//           This.. and OtherTable.. with Record or RecordRef name the table and the kind of each of two locks, in their order.
//           ThenCount, ThenFindSet (with Next to the end), ThenModifyOtherRow (row 2), ThenModifyTheRow (row 1, by another variable).
//   Trigger: the same on a table with an OnModify and an OnDelete of its own. trigger runs: how often one ran, read from the buffer after the write.
//   OtherCompanyBuffer: the rows, the buffer and the other variable are in another company; the lock is in that company or in the one of the session.
// MEASURED, all tests except the 14 partial-load and Company-read cells, the same on 27.5, 28.5 and 29.0 (the run is cited in the pull request). Every cell with a RecordRef lock reads as its control with a Record lock. With a
//   lock of the table the write passes, whatever the other lock, the order of the two or the read beside them is.
//   Without a lock, with a lock of another table only, also with a Get of the row after it, and after the Commit it raises DB:RecordChanged. Through a GetBuffer it raises under a lock of the table too (RU_Stale_GetBuffer_OtherLockTableGet of
//   TestRecordStaleBufferWrite.al has that with a Get under the lock).
//   A Modify of the row or of another row of the table lets the write pass beside a lock of another table too, an Insert into another table does not.
//   The trigger runs once, also before the error. A buffer of another company needs the lock in that company.
// The cells with a Record lock repeat on purpose what RU_Stale_InsertBuffer_OtherLockTableGet and RU_Stale_GetBuffer_OtherLockTableGet of
//   TestRecordStaleBufferWrite.al pin for a Get under the lock: each is the control of its RecordRef pair, with the same steps on the same table.
// LockInOtherCompany (measured; the 18 tests after OtherCompanyBuffer, not the LockInOtherCompany_* cells of partial loads and Company reads): the buffer of an Insert in the session's company, a lock of the
//   table in another company by a Record or a RecordRef, then a Get of the row, a FindFirst, a Count, an Insert into another table, a Record.LockTable of
//   another table, or all three, before Modify(false); the lock alone before Modify(true) or Delete(false); and the lock after a second Commit. The Record
//   cells repeat on purpose corpus pull request 2325 (FailedInsertEdgeShapes.al, Q3 to Q8 of StaleModifyLockOtherCompany.al, K1, W1, W-Delete) as the control
//   of each RecordRef pair. Each raises DB:RecordChanged, as its control.
// Commits and a current row (measured; the 9 tests after LockInOtherCompany): the buffer of an Insert with three and with five Commits
//   after it, then a lock of the table by a Record or a RecordRef; and a lock by a variable that read the row first, by Get or FindFirst, a Record
//   (the control) or a RecordRef. The RecordRef Get comes twice: after a Get of a Record (AfterRecordGetThenRefGet, the steps of its Record
//   control and then the RecordRef) and alone (AfterRefGetOnly). Each write goes through, as with the lock alone.
// Partial loads and Company reads (NOT MEASURED YET; review of AL Runner PR 10874, round 5): beside a lock of the table in another company by a Record
//   (the control) or a RecordRef, the load of a partial record's missing fields (a partial Get by another variable before the Commit, then a read of
//   Body or LoadFields(Body); a partial Get after the lock, then a read of Body), and a read of the Company table other than the one filtered FindFirst
//   of the lock step: a Get, a Count, two FindFirst. And a buffer of another company with a filtered Company.FindFirst before the lock in the company of
//   the session. Predicted: each raises DB:RecordChanged, as its control. The six partial-load cells also note AreFieldsLoaded(Body) of the partial
//   record right before and right after the load ('body loaded'). Predicted: not loaded before, loaded after, as a partial Get after the session's own
//   Insert leaves a field out of the buffer (TestRecPartialLoadNarrow.Codeunit.al:108-111). If Body is loaded before, the cell measures no load.
// Not measured: RecordRef.LockTable with arguments, a lock after a failed write, a Rename, triggers of a table extension, events.
// Object ids 59516, 59517 and 59520 (tables), 59518 and 59519 (codeunits).
// BC versions: 27, 28, 29 by CI
table 59516 "REC RefLm Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The other table of the OtherTable cells.
table 59517 "REC RefLm Side"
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
}

// The table with triggers of its own. Runs counts them in the buffer.
table 59520 "REC RefLm Trig"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Body; Text[30]) { }
        field(3; Runs; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    begin
        Rec.Runs += 1;
    end;

    trigger OnDelete()
    begin
        Rec.Runs += 1;
    end;
}

codeunit 59518 "REC RefLm Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure InsertBuffer_ModifyTrue_NoLock()
    // CLAIM: The buffer of the variable's own Insert, no lock: Modify(true) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', '', 'modifytrue');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyTrue_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table: Modify(true) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock', 'modifytrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyTrue_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table: Modify(true) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref', 'modifytrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_NoLock()
    // CLAIM: The buffer of the variable's own Insert, no lock: Delete(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', '', 'delete');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure GetBuffer_ModifyFalse_NoLock()
    // CLAIM: A buffer read by Get of the committed row, no lock: Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'get', '', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure GetBuffer_ModifyFalse_RecordLock()
    // CLAIM: A buffer read by Get of the committed row, Record.LockTable of the table: Modify(false) raises DB:RecordChanged, and stored reads
    //   'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'get', 'lock', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure GetBuffer_ModifyFalse_RecordRefLock()
    // CLAIM: A buffer read by Get of the committed row, RecordRef.LockTable of the table: Modify(false) raises DB:RecordChanged, and stored reads
    //   'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'get', 'lockref', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_TwoCommits_ModifyFalse_NoLock()
    // CLAIM: The buffer of the variable's own Insert with a Commit after the Insert, no lock: Modify(false) raises DB:RecordChanged, and stored
    //   reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert2', '', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_TwoCommits_ModifyFalse_RecordLock()
    // CLAIM: The buffer of the variable's own Insert with a Commit after the Insert, Record.LockTable of the table: Modify(false) goes through, and
    //   stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert2', 'lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_TwoCommits_ModifyFalse_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert with a Commit after the Insert, RecordRef.LockTable of the table: Modify(false) goes through,
    //   and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert2', 'lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table only: Modify(false) raises DB:RecordChanged, and stored
    //   reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockside', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table only: Modify(false) raises DB:RecordChanged, and stored
    //   reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefside', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_ThenCommit()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then a Commit: Modify(false) raises DB:RecordChanged, and
    //   stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock commit', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_ThenCommit()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then a Commit: Modify(false) raises DB:RecordChanged, and
    //   stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref commit', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_ThenThis_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table, then Record.LockTable of the table: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockside lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_ThenThis_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table, then RecordRef.LockTable of the table: Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefside lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_DeleteTrue_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table: Delete(true) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock', 'deletetrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_DeleteTrue_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table: Delete(true) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref', 'deletetrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_GetTableLock()
    // CLAIM: The buffer of the variable's own Insert, LockTable of the table through a RecordRef from GetTable: Modify(false) goes through, and
    //   stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockgettable', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure OwnModifyBuffer_ModifyFalse_RecordLock()
    // CLAIM: The buffer of the variable's own Insert and Modify, Record.LockTable of the table: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'ownmodify', 'lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure OwnModifyBuffer_ModifyFalse_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert and Modify, RecordRef.LockTable of the table: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'ownmodify', 'lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure GetInTransactionBuffer_ModifyFalse_RecordLock()
    // CLAIM: A buffer read by Get of a row not committed yet, Record.LockTable of the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'getuncommitted', 'lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure GetInTransactionBuffer_ModifyFalse_RecordRefLock()
    // CLAIM: A buffer read by Get of a row not committed yet, RecordRef.LockTable of the table: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'getuncommitted', 'lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_ThenGet()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then a Get of the row: Modify(false) goes through, and stored
    //   reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock get', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_ThenGet()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then a Get of the row: Modify(false) goes through, and
    //   stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref get', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_ThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then a FindFirst: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock find', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_ThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then a FindFirst: Modify(false) goes through, and stored
    //   reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref find', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordLock_ThenGet()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table only, then a Get of the row: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockside get', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordRefLock_ThenGet()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table only, then a Get of the row: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefside get', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTableRecord_ThenThisRecordRef()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table, then RecordRef.LockTable of the table: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockside lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTableRecordRef_ThenThisRecord()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table, then Record.LockTable of the table: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefside lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_ThisRecord_ThenOtherTableRecord()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then Record.LockTable of another table: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock lockside', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_ThisRecord_ThenOtherTableRecordRef()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then RecordRef.LockTable of another table: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock lockrefside', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_ThisRecordRef_ThenOtherTableRecord()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then Record.LockTable of another table: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref lockside', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_ThisRecordRef_ThenOtherTableRecordRef()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then RecordRef.LockTable of another table: Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref lockrefside', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_ThenCount()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then a Count: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock count', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_ThenCount()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then a Count: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref count', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_ThenFindSet()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then a FindSet to the end: Modify(false) goes through, and
    //   stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lock findset', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_ThenFindSet()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then a FindSet to the end: Modify(false) goes through, and
    //   stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockref findset', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_ThenModifyOtherRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table, then a Modify of row 2: Modify(false) goes through, and stored
    //   reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertbeside', 'lock modother', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_ThenModifyOtherRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table, then a Modify of row 2: Modify(false) goes through, and
    //   stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertbeside', 'lockref modother', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordLock_ThenModifyOtherRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table only, then a Modify of row 2: Modify(false) goes through,
    //   and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertbeside', 'lockside modother', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordRefLock_ThenModifyOtherRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table only, then a Modify of row 2: Modify(false) goes through,
    //   and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertbeside', 'lockrefside modother', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordLock_ThenModifyTheRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table only, then a Modify of the row by another variable:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockside modrow', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordRefLock_ThenModifyTheRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table only, then a Modify of the row by another variable:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefside modrow', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordLock_ThenInsertOfOtherTable()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table only, then an Insert into another table: Modify(false)
    //   raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockside side', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordRefLock_ThenInsertOfOtherTable()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table only, then an Insert into another table: Modify(false)
    //   raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefside side', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_ModifyTrue_RecordLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, Record.LockTable of the table: Modify(true) goes
    //   through, and stored reads 'stale', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lock', 'modifytrue');
        Observer.Expect('write|code', 'none');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_ModifyTrue_RecordRefLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, RecordRef.LockTable of the table: Modify(true) goes
    //   through, and stored reads 'stale', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lockref', 'modifytrue');
        Observer.Expect('write|code', 'none');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_ModifyTrue_OtherTable_RecordLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, Record.LockTable of another table only: Modify(true)
    //   raises DB:RecordChanged, and stored reads 'other', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lockside', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_ModifyTrue_OtherTable_RecordRefLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, RecordRef.LockTable of another table only: Modify(true)
    //   raises DB:RecordChanged, and stored reads 'other', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lockrefside', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_GetBuffer_ModifyTrue_RecordLock()
    // CLAIM: On the table with triggers of its own: a buffer read by Get of the committed row, Record.LockTable of the table: Modify(true) raises
    //   DB:RecordChanged, and stored reads 'other', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'get', 'lock', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_GetBuffer_ModifyTrue_RecordRefLock()
    // CLAIM: On the table with triggers of its own: a buffer read by Get of the committed row, RecordRef.LockTable of the table: Modify(true) raises
    //   DB:RecordChanged, and stored reads 'other', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'get', 'lockref', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_DeleteTrue_RecordLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, Record.LockTable of the table: Delete(true) goes
    //   through, and stored reads 'no row', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lock', 'deletetrue');
        Observer.Expect('write|code', 'none');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_DeleteTrue_RecordRefLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, RecordRef.LockTable of the table: Delete(true) goes
    //   through, and stored reads 'no row', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lockref', 'deletetrue');
        Observer.Expect('write|code', 'none');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_DeleteTrue_OtherTable_RecordLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, Record.LockTable of another table only: Delete(true)
    //   raises DB:RecordChanged, and stored reads 'other', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lockside', 'deletetrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_InsertBuffer_DeleteTrue_OtherTable_RecordRefLock()
    // CLAIM: On the table with triggers of its own: the buffer of the variable's own Insert, RecordRef.LockTable of another table only: Delete(true)
    //   raises DB:RecordChanged, and stored reads 'other', the trigger ran 1 time(s).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveTriggerWrite(Observer, 'insert', 'lockrefside', 'deletetrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('trigger runs', '1');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCompanyBuffer_ModifyFalse_BufferCompany_RecordLock()
    // CLAIM: A buffer of another company, Record.LockTable of the table in the company of the buffer: Modify(false) goes through, and stored reads
    //   'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveOtherCompanyWrite(Observer, 'lockother');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCompanyBuffer_ModifyFalse_BufferCompany_RecordRefLock()
    // CLAIM: A buffer of another company, RecordRef.LockTable of the table in the company of the buffer: Modify(false) goes through, and stored
    //   reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveOtherCompanyWrite(Observer, 'lockrefother');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCompanyBuffer_ModifyFalse_SessionCompany_RecordLock()
    // CLAIM: A buffer of another company, Record.LockTable of the table in the company of the session: Modify(false) raises DB:RecordChanged, and
    //   stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveOtherCompanyWrite(Observer, 'lock');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCompanyBuffer_ModifyFalse_SessionCompany_RecordRefLock()
    // CLAIM: A buffer of another company, RecordRef.LockTable of the table in the company of the session: Modify(false) raises DB:RecordChanged, and
    //   stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveOtherCompanyWrite(Observer, 'lockref');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenGet()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then a Get of the row: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother get', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenGet()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then a Get of the row: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother get', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then a FindFirst of the row: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother find', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then a FindFirst of the row: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother find', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenCount()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then a Count: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother count', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenCount()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then a Count: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother count', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenInsertSide()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then an Insert into another table: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother side', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenInsertSide()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then an Insert into another table: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother side', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenLockSide()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then a Record.LockTable of another table: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother lockside', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenLockSide()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then a Record.LockTable of another table: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother lockside', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenGetInsertSideLockSide()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then a Get of the row, an Insert into another table and a Record.LockTable of it: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother get side lockside', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenGetInsertSideLockSide()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then a Get of the row, an Insert into another table and a Record.LockTable of it: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother get side lockside', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyTrue_RecordLock_ThenAlone()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then nothing else: Modify(true) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother', 'modifytrue');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyTrue_RecordRefLock_ThenAlone()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then nothing else: Modify(true) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother', 'modifytrue');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_Delete_RecordLock_ThenAlone()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then nothing else: Delete(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother', 'delete');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_Delete_RecordRefLock_ThenAlone()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then nothing else: Delete(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother', 'delete');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_AfterASecondCommit()
    // CLAIM: The buffer of the variable's own Insert, a second Commit, Record.LockTable of the table in another company: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'commit lockother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_AfterASecondCommit()
    // CLAIM: The buffer of the variable's own Insert, a second Commit, RecordRef.LockTable of the table in another company: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'commit lockrefother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_PartialGetBeforeTheCommit_ThenFieldRead()
    // CLAIM: The buffer of the variable's own Insert, a partial Get of the row (SetLoadFields(Id)) by another variable before the Commit, Record.LockTable of the
    //   table in another company, then a read of Body of the partial record (Body not loaded before the read, loaded after it): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertpartial', 'lockother loadbody', 'modify');
        Observer.Expect('body loaded', 'before not loaded, after loaded');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_PartialGetBeforeTheCommit_ThenFieldRead()
    // CLAIM: The buffer of the variable's own Insert, a partial Get of the row (SetLoadFields(Id)) by another variable before the Commit, RecordRef.LockTable of
    //   the table in another company, then a read of Body of the partial record (Body not loaded before the read, loaded after it): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertpartial', 'lockrefother loadbody', 'modify');
        Observer.Expect('body loaded', 'before not loaded, after loaded');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_PartialGetBeforeTheCommit_ThenLoadFields()
    // CLAIM: The buffer of the variable's own Insert, a partial Get of the row (SetLoadFields(Id)) by another variable before the Commit, Record.LockTable of the
    //   table in another company, then LoadFields(Body) of the partial record (Body not loaded before it, loaded after it): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertpartial', 'lockother loadfields', 'modify');
        Observer.Expect('body loaded', 'before not loaded, after loaded');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_PartialGetBeforeTheCommit_ThenLoadFields()
    // CLAIM: The buffer of the variable's own Insert, a partial Get of the row (SetLoadFields(Id)) by another variable before the Commit, RecordRef.LockTable of
    //   the table in another company, then LoadFields(Body) of the partial record (Body not loaded before it, loaded after it): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertpartial', 'lockrefother loadfields', 'modify');
        Observer.Expect('body loaded', 'before not loaded, after loaded');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_ThenPartialGetThenFieldRead()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of the table in another company, then a partial Get of the row (SetLoadFields(Id)) and a
    //   read of Body (Body not loaded before the read, loaded after it): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockother partialget loadbody', 'modify');
        Observer.Expect('body loaded', 'before not loaded, after loaded');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_ThenPartialGetThenFieldRead()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of the table in another company, then a partial Get of the row (SetLoadFields(Id)) and a
    //   read of Body (Body not loaded before the read, loaded after it): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'lockrefother partialget loadbody', 'modify');
        Observer.Expect('body loaded', 'before not loaded, after loaded');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_AfterCompanyGet()
    // CLAIM: The buffer of the variable's own Insert, Company.Get of the other company, then Record.LockTable of the table in another company: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'companyget lockother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_AfterCompanyGet()
    // CLAIM: The buffer of the variable's own Insert, Company.Get of the other company, then RecordRef.LockTable of the table in another company: Modify(false)
    //   raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'companyget lockrefother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_AfterCompanyCount()
    // CLAIM: The buffer of the variable's own Insert, Company.Count, then Record.LockTable of the table in another company: Modify(false) raises DB:RecordChanged,
    //   and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'companycount lockother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_AfterCompanyCount()
    // CLAIM: The buffer of the variable's own Insert, Company.Count, then RecordRef.LockTable of the table in another company: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'companycount lockrefother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordLock_AfterTwoCompanyReads()
    // CLAIM: The buffer of the variable's own Insert, two filtered Company.FindFirst, then Record.LockTable of the table in another company: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'companyread companyread lockother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure LockInOtherCompany_ModifyFalse_RecordRefLock_AfterTwoCompanyReads()
    // CLAIM: The buffer of the variable's own Insert, two filtered Company.FindFirst, then RecordRef.LockTable of the table in another company: Modify(false)
    //   raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'companyread companyread lockrefother', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLm Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCompanyBuffer_ModifyFalse_SessionCompany_RecordLock_AfterCompanyRead()
    // CLAIM: A buffer of another company, a filtered Company.FindFirst, then Record.LockTable of the table in the company of the session: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveOtherCompanyWrite(Observer, 'companyread lock');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCompanyBuffer_ModifyFalse_SessionCompany_RecordRefLock_AfterCompanyRead()
    // CLAIM: A buffer of another company, a filtered Company.FindFirst, then RecordRef.LockTable of the table in the company of the session: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveOtherCompanyWrite(Observer, 'companyread lockref');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ThreeCommits_ModifyFalse_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, three Commits after it, Record.LockTable of the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert3', 'lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ThreeCommits_ModifyFalse_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, three Commits after it, RecordRef.LockTable of the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert3', 'lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_FiveCommits_ModifyFalse_RecordLock()
    // CLAIM: The buffer of the variable's own Insert, five Commits after it, Record.LockTable of the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert5', 'lock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_FiveCommits_ModifyFalse_RecordRefLock()
    // CLAIM: The buffer of the variable's own Insert, five Commits after it, RecordRef.LockTable of the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert5', 'lockref', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_AfterGetOnIt()
    // CLAIM: The buffer of the variable's own Insert, another Record variable reads the row by Get and then locks the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'getlock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_AfterRecordGetThenRefGet()
    // CLAIM: The buffer of the variable's own Insert, another Record variable reads the row by Get, then a RecordRef reads it by Get of that
    //   RecordId and locks the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'getreflock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_AfterRefGetOnly()
    // CLAIM: The buffer of the variable's own Insert, a RecordRef alone reads the row by Get (of a RecordId no read made) and then locks the
    //   table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'refgetlock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_AfterFindFirstOnIt()
    // CLAIM: The buffer of the variable's own Insert, another Record variable reads the row by FindFirst and then locks the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'findlock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_AfterFindFirstOnIt()
    // CLAIM: The buffer of the variable's own Insert, a RecordRef reads the row by FindFirst and then locks the table: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLm Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'findreflock', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;
}

codeunit 59519 "REC RefLm Cells"
{
    var
        NoErrorTxt: Label 'REC_REFLM_NO_ERROR', Locked = true;
        Partial: Record "REC RefLm Row";
        LoadedBody: Text;
        BodyLoaded: Text;

    /// <summary>One cell: the buffer of Row, the other variable's committed Modify, the steps, then the write through Row.</summary>
    procedure ObserveWrite(var Observer: Codeunit "Probe Observer"; Buffer: Text; Steps: Text; Write: Text)
    var
        Row: Record "REC RefLm Row";
        Other: Record "REC RefLm Row";
        Step: Text;
        Stored: Text;
    begin
        Row.DeleteAll();
        Commit();
        MakeBuffer(Row, Buffer);
        Other.Get(1);
        Other.Body := 'other';
        Other.Modify(false);
        Commit();
        foreach Step in Steps.Split(' ') do
            RunStep(Step);
        if BodyLoaded <> '' then
            Observer.Observe('body loaded', BodyLoaded);
        Row.Body := 'stale';
        asserterror begin
            RunWrite(Row, Write);
            Stored := StoredBody();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then begin
            Observer.Observe('write|text', 'none');
            Observer.Observe('write|code', 'none');
            ClearLastError();
        end else begin
            Observer.ObserveError('write');
            Stored := StoredBody();
        end;
        Observer.Observe('stored', Stored);
        Other.DeleteAll();
        Commit();
    end;

    /// <summary>A cell on the table with triggers.</summary>
    procedure ObserveTriggerWrite(var Observer: Codeunit "Probe Observer"; Buffer: Text; Lock: Text; Write: Text)
    var
        Row: Record "REC RefLm Trig";
        Other: Record "REC RefLm Trig";
        Stored: Text;
    begin
        Row.DeleteAll();
        Commit();
        if Buffer = 'get' then begin
            InsertTriggerRow(Other);
            Commit();
            Row.Get(1);
        end else
            InsertTriggerRow(Row);
        Clear(Other);
        Other.Get(1);
        Other.Body := 'other';
        Other.Modify(false);
        Commit();
        LockForTriggerRow(Lock);
        Row.Body := 'stale';
        asserterror begin
            if Write = 'deletetrue' then
                Row.Delete(true)
            else
                Row.Modify(true);
            Stored := StoredTriggerBody();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then
            Observer.Observe('write|code', 'none')
        else begin
            Observer.Observe('write|code', GetLastErrorCode());
            Stored := StoredTriggerBody();
        end;
        ClearLastError();
        Observer.Observe('trigger runs', Format(Row.Runs, 0, 9));
        Observer.Observe('stored', Stored);
        Other.DeleteAll();
        Commit();
    end;

    local procedure InsertTriggerRow(var Row: Record "REC RefLm Trig")
    begin
        Row.Id := 1;
        Row.Body := 'start';
        Row.Insert(false);
    end;

    local procedure LockForTriggerRow(Lock: Text)
    var
        Any: Record "REC RefLm Trig";
        Ref: RecordRef;
    begin
        case Lock of
            'lock':
                Any.LockTable();
            'lockref':
                begin
                    Ref.Open(Database::"REC RefLm Trig");
                    Ref.LockTable();
                end;
            else
                RunStep(Lock);
        end;
    end;

    local procedure StoredTriggerBody(): Text
    var
        Stored: Record "REC RefLm Trig";
    begin
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;

    /// <summary>A cell whose rows are in another company: the buffer of an Insert, the Modify of another variable, the lock, Modify(false).</summary>
    procedure ObserveOtherCompanyWrite(var Observer: Codeunit "Probe Observer"; Lock: Text)
    var
        Row: Record "REC RefLm Row";
        Other: Record "REC RefLm Row";
        Ref: RecordRef;
        Step: Text;
        Stored: Text;
    begin
        Row.ChangeCompany(OtherCompany());
        Other.ChangeCompany(OtherCompany());
        Row.DeleteAll();
        Commit();
        InsertRow(Row);
        Other.Get(1);
        Other.Body := 'other';
        Other.Modify(false);
        Commit();
        case Lock of
            'lockother':
                Other.LockTable();
            'lockrefother':
                begin
                    Ref.Open(Database::"REC RefLm Row", false, OtherCompany());
                    Ref.LockTable();
                end;
            else
                foreach Step in Lock.Split(' ') do
                    RunStep(Step);
        end;
        Row.Body := 'stale';
        asserterror begin
            Row.Modify(false);
            Stored := StoredBodyInOtherCompany();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() = NoErrorTxt then
            Observer.Observe('write|code', 'none')
        else begin
            Observer.Observe('write|code', GetLastErrorCode());
            Stored := StoredBodyInOtherCompany();
        end;
        ClearLastError();
        Observer.Observe('stored', Stored);
        Other.DeleteAll();
        Commit();
    end;

    local procedure StoredBodyInOtherCompany(): Text
    var
        Stored: Record "REC RefLm Row";
    begin
        Stored.ChangeCompany(OtherCompany());
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    /// <summary>Whether the partial record holds Body (AreFieldsLoaded), as a text that does not depend on the language.</summary>
    local procedure BodyState(): Text
    begin
        if Partial.AreFieldsLoaded(Body) then
            exit('loaded');
        exit('not loaded');
    end;

    local procedure MakeBuffer(var Row: Record "REC RefLm Row"; Buffer: Text)
    begin
        case Buffer of
            'insert':
                InsertRow(Row);
            'insertbeside':
                begin
                    InsertOtherRow();
                    InsertRow(Row);
                end;
            'insertpartial':
                begin
                    InsertRow(Row);
                    Partial.SetLoadFields(Id);
                    Partial.Get(1);
                end;
            'insert2':
                begin
                    InsertRow(Row);
                    Commit();
                end;
            'insert3':
                begin
                    InsertRow(Row);
                    Commit();
                    Commit();
                end;
            'insert5':
                begin
                    InsertRow(Row);
                    Commit();
                    Commit();
                    Commit();
                    Commit();
                end;
            'ownmodify':
                begin
                    InsertRow(Row);
                    Row.Body := 'own';
                    Row.Modify(false);
                end;
            'getuncommitted':
                begin
                    InsertRowOfAnotherVariable();
                    Row.Get(1);
                end;
            'get':
                begin
                    InsertRowOfAnotherVariable();
                    Commit();
                    Row.Get(1);
                end;
            else
                Error('Unknown buffer %1.', Buffer);
        end;
    end;

    local procedure InsertRow(var Row: Record "REC RefLm Row")
    begin
        Row.Id := 1;
        Row.Body := 'start';
        Row.Insert(false);
    end;

    local procedure InsertOtherRow()
    var
        Row: Record "REC RefLm Row";
    begin
        Row.Id := 2;
        Row.Body := 'start';
        Row.Insert(false);
    end;

    local procedure InsertRowOfAnotherVariable()
    var
        Row: Record "REC RefLm Row";
    begin
        InsertRow(Row);
    end;

    local procedure RunStep(Step: Text)
    var
        Any: Record "REC RefLm Row";
        Side: Record "REC RefLm Side";
        Company: Record Company;
        Ref: RecordRef;
    begin
        case Step of
            '':
                exit;
            'lock':
                Any.LockTable();
            'lockside':
                Side.LockTable();
            'lockref':
                begin
                    Ref.Open(Database::"REC RefLm Row");
                    Ref.LockTable();
                end;
            'lockrefside':
                begin
                    Ref.Open(Database::"REC RefLm Side");
                    Ref.LockTable();
                end;
            'lockother':
                begin
                    Any.ChangeCompany(OtherCompany());
                    Any.LockTable();
                end;
            'lockrefother':
                begin
                    Ref.Open(Database::"REC RefLm Row", false, OtherCompany());
                    Ref.LockTable();
                end;
            'getlock':
                begin
                    Any.Get(1);
                    Any.LockTable();
                end;
            'getreflock':
                begin
                    Any.Get(1);
                    Ref.Open(Database::"REC RefLm Row");
                    Ref.Get(Any.RecordId());
                    Ref.LockTable();
                end;
            'refgetlock':
                begin
                    // Init and the key give the RecordId of row 1 without a read: only the RecordRef reads the row.
                    Any.Init();
                    Any.Id := 1;
                    Ref.Open(Database::"REC RefLm Row");
                    Ref.Get(Any.RecordId());
                    Ref.LockTable();
                end;
            'findlock':
                begin
                    Any.FindFirst();
                    Any.LockTable();
                end;
            'findreflock':
                begin
                    Ref.Open(Database::"REC RefLm Row");
                    Ref.FindFirst();
                    Ref.LockTable();
                end;
            'lockgettable':
                begin
                    Ref.GetTable(Any);
                    Ref.LockTable();
                end;
            'get':
                Any.Get(1);
            'count':
                if Any.Count() <> 1 then
                    Error('Not one row.');
            'findset':
                if Any.FindSet() then
                    repeat
                    until Any.Next() = 0;
            'modother':
                begin
                    Any.Get(2);
                    Any.Body := 'changed';
                    Any.Modify(false);
                end;
            'modrow':
                begin
                    Any.Get(1);
                    Any.Body := 'changed';
                    Any.Modify(false);
                end;
            'side':
                begin
                    Side.Id := 1;
                    Side.Insert(false);
                end;
            'find':
                begin
                    Any.SetRange(Id, 1);
                    Any.FindFirst();
                end;
            'commit':
                Commit();
            'partialget':
                begin
                    Partial.SetLoadFields(Id);
                    Partial.Get(1);
                end;
            'loadbody':
                begin
                    BodyLoaded := 'before ' + BodyState();
                    LoadedBody := Partial.Body;
                    BodyLoaded += ', after ' + BodyState();
                end;
            'loadfields':
                begin
                    BodyLoaded := 'before ' + BodyState();
                    Partial.LoadFields(Body);
                    BodyLoaded += ', after ' + BodyState();
                end;
            'companyget':
                Company.Get(OtherCompany());
            'companycount':
                if Company.Count() = 0 then
                    Error('No company.');
            'companyread':
                begin
                    Company.SetFilter(Name, '<>%1', CompanyName());
                    Company.FindFirst();
                end;
            else
                Error('Unknown step %1.', Step);
        end;
    end;

    local procedure RunWrite(var Row: Record "REC RefLm Row"; Write: Text)
    begin
        case Write of
            'modify':
                Row.Modify(false);
            'modifytrue':
                Row.Modify(true);
            'delete':
                Row.Delete(false);
            'deletetrue':
                Row.Delete(true);
            else
                Error('Unknown write %1.', Write);
        end;
    end;

    local procedure StoredBody(): Text
    var
        Stored: Record "REC RefLm Row";
    begin
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;
}
