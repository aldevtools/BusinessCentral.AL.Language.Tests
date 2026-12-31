// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 76814 and 76815, helper codeunit 76817
// local object: the cells need a table that nothing else writes or locks
// Probe (AL Runner issue 10598): does a filter on the variable, or the Wait argument, change what a LockTable does for a write through an old buffer?
//   StaleWriteRecordRefLock.al measures the lock of a variable without a filter and without an argument: the write of an Insert buffer goes through.
// Every cell: the buffer of one variable, another variable modifies the row (Body 'other'), Commit, the lock step, then the write through the first
//   variable (Body 'stale'). The names are those of StaleWriteRecordRefLock.al; each cell with a RecordRef lock has the same steps with a Record lock.
//   ChangedThroughRef: the other variable is a RecordRef with a filter on the key, which locks, reads by FindSet and modifies the row.
//   Lock: FilterOnTheRow, a filter on the key that holds the row; FilterOnNoRow, one that holds no row; FilterOnBody, on Body; FilterOnTwoFields, on
//           both; FilterByView, by SetView; FilterThenFindFirst, the variable reads the row by its filter before it locks; WaitTrue,
//           LockTable(true) without a filter. OtherTable: a filtered lock of another table only.
//   write|text and write|code: the error of the write, 'none' without one. stored: Body of the row after the write, 'no row' without one.
// Not measured: LockTable(false), which raises an error of its own; the VersionCheck argument; marks; a filter group other than 0; a lock of a
//   RecordRef from GetTable with a filter; a lock taken through the variable that writes (every lock here is taken through a variable of its own).
// No Initialize(): the helper cleans on purpose. ObserveWrite deletes every row and commits before the cell's rows are written and again after the
//   write, so no cell sees a row of another.
// Measured by CI run 52909911497 on BC 27.5, 28.5 and 29.0: every cell reads as expected, alike on each version.
// BC versions: 27, 28, 29 by CI
table 76814 "REC RefLf Row"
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
table 76815 "REC RefLf Side"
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

codeunit 76816 "REC RefLf Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds the row:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keyrow', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds the row:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keyrow', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds the row:
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keyrow', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds the row:
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keyrow', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyTrue_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds the row: Modify(true)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keyrow', 'modifytrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyTrue_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds the row:
    //   Modify(true) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keyrow', 'modifytrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_DeleteTrue_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds the row: Delete(true)
    //   goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keyrow', 'deletetrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_DeleteTrue_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds the row:
    //   Delete(true) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keyrow', 'deletetrue');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterOnNoRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds no row: Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keynone', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterOnNoRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds no row:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keynone', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_FilterOnNoRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds no row: Delete(false)
    //   goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keynone', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_FilterOnNoRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds no row:
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keynone', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterOnBody()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on Body that holds the row: Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:body', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterOnBody()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on Body that holds the row:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:body', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_FilterOnBody()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on Body that holds the row: Delete(false)
    //   goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:body', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_FilterOnBody()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on Body that holds the row:
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:body', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterOnTwoFields()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key and one on Body: Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:two', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterOnTwoFields()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key and one on Body:
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:two', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_FilterOnTwoFields()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key and one on Body: Delete(false)
    //   goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:two', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_FilterOnTwoFields()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key and one on Body:
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:two', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterByView()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a view with a filter on the key: Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:view', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterByView()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a view with a filter on the key: Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:view', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_FilterByView()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a view with a filter on the key: Delete(false) goes
    //   through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:view', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_FilterByView()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a view with a filter on the key: Delete(false)
    //   goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:view', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key, and a FindFirst before the
    //   lock: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:found', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key, and a FindFirst before the
    //   lock: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:found', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_FilterThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key, and a FindFirst before the
    //   lock: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:found', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_FilterThenFindFirst()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key, and a FindFirst before the
    //   lock: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:found', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_WaitTrue()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with no filter, LockTable(true): Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:waittrue', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_WaitTrue()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with no filter, LockTable(true): Modify(false) goes
    //   through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:waittrue', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordLock_WaitTrue()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with no filter, LockTable(true): Delete(false) goes
    //   through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:waittrue', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_Delete_RecordRefLock_WaitTrue()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with no filter, LockTable(true): Delete(false) goes
    //   through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:waittrue', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure GetBuffer_ModifyFalse_RecordLock_FilterOnTheRow()
    // CLAIM: A buffer read by Get of the committed row, Record.LockTable with a filter on the key that holds the row:
    //   Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'get', 'rec:keyrow', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable of another table with a filter on its key: Modify(false)
    //   raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'recside:keyrow', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordLock_FilterOnTheRow_ThenCommit()
    // CLAIM: The buffer of the variable's own Insert, Record.LockTable with a filter on the key that holds the row, then a
    //   Commit: Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'rec:keyrow commit', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure GetBuffer_ModifyFalse_RecordRefLock_FilterOnTheRow()
    // CLAIM: A buffer read by Get of the committed row, RecordRef.LockTable with a filter on the key that holds the row:
    //   Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'get', 'ref:keyrow', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_OtherTable_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable of another table with a filter on its key:
    //   Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'refside:keyrow', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_RecordRefLock_FilterOnTheRow_ThenCommit()
    // CLAIM: The buffer of the variable's own Insert, RecordRef.LockTable with a filter on the key that holds the row, then a
    //   Commit: Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', 'ref:keyrow commit', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ChangedThroughRef_ModifyFalse_NoLock()
    // CLAIM: The buffer of the variable's own Insert; a filtered and locked RecordRef changed the row and committed; no second
    //   lock: Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertref', '', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ChangedThroughRef_ModifyFalse_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert; a filtered and locked RecordRef changed the row and committed; a second
    //   Record.LockTable with a filter on the key that holds the row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertref', 'rec:keyrow', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ChangedThroughRef_ModifyFalse_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert; a filtered and locked RecordRef changed the row and committed; a second
    //   RecordRef.LockTable with a filter on the key that holds the row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertref', 'ref:keyrow', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ChangedThroughRef_Delete_NoLock()
    // CLAIM: The buffer of the variable's own Insert; a filtered and locked RecordRef changed the row and committed; no second
    //   lock: Delete(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertref', '', 'delete');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ChangedThroughRef_Delete_RecordLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert; a filtered and locked RecordRef changed the row and committed; a second
    //   Record.LockTable with a filter on the key that holds the row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertref', 'rec:keyrow', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ChangedThroughRef_Delete_RecordRefLock_FilterOnTheRow()
    // CLAIM: The buffer of the variable's own Insert; a filtered and locked RecordRef changed the row and committed; a second
    //   RecordRef.LockTable with a filter on the key that holds the row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insertref', 'ref:keyrow', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure InsertBuffer_ModifyFalse_NoLock()
    // Kept as the control of this file's cells: "REC RefLk Stale Tests"/StaleInsertBuffer_S0_NothingBetween (StaleModifyRecordRefLock.al) already pins it.
    // CLAIM: The buffer of the variable's own Insert, no lock: Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLf Cells";
    begin
        Cells.ObserveWrite(Observer, 'insert', '', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLf Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;
}

codeunit 76817 "REC RefLf Cells"
{
    var
        NoErrorTxt: Label 'REC_REFLF_NO_ERROR', Locked = true;

    /// <summary>One cell: the buffer of Row, the other variable's committed Modify, the steps, then the write through Row.</summary>
    procedure ObserveWrite(var Observer: Codeunit "Probe Observer"; Buffer: Text; Steps: Text; Write: Text)
    var
        Row: Record "REC RefLf Row";
        Other: Record "REC RefLf Row";
        Step: Text;
        Stored: Text;
    begin
        Row.DeleteAll();
        Commit();
        MakeBuffer(Row, Buffer);
        foreach Step in Steps.Split(' ') do
            RunStep(Step);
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

    /// <summary>Row holds the row as it was inserted or read; the stored row has Body 'other', committed.</summary>
    local procedure MakeBuffer(var Row: Record "REC RefLf Row"; Buffer: Text)
    var
        Other: Record "REC RefLf Row";
    begin
        case Buffer of
            'insert', 'insertref':
                InsertRow(Row);
            'get':
                begin
                    InsertRow(Other);
                    Commit();
                    Row.Get(1);
                end;
            else
                Error('Unknown buffer %1.', Buffer);
        end;
        if Buffer = 'insertref' then begin
            Commit();
            ChangeThroughRef();
        end else begin
            Clear(Other);
            Other.Get(1);
            Other.Body := 'other';
            Other.Modify(false);
        end;
        Commit();
    end;

    local procedure InsertRow(var Row: Record "REC RefLf Row")
    begin
        Row.Id := 1;
        Row.Body := 'start';
        Row.Insert(false);
    end;

    local procedure ChangeThroughRef()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"REC RefLf Row");
        Ref.Field(1).SetRange(1);
        Ref.LockTable();
        Ref.FindSet();
        Ref.Field(2).Value := 'other';
        Ref.Modify(false);
        Ref.Close();
    end;

    local procedure RunStep(Step: Text)
    var
        Row: Record "REC RefLf Row";
        Side: Record "REC RefLf Side";
        Ref: RecordRef;
        Form: Text;
    begin
        if Step = '' then
            exit;
        if Step = 'commit' then begin
            Commit();
            exit;
        end;
        Form := Step.Split(':').Get(2);
        case Step.Split(':').Get(1) of
            'rec':
                LockRecord(Row, Form);
            'ref':
                begin
                    Ref.Open(Database::"REC RefLf Row");
                    LockRef(Ref, Form);
                end;
            'recside':
                begin
                    Side.SetRange(Id, 1);
                    Side.LockTable();
                end;
            'refside':
                begin
                    Ref.Open(Database::"REC RefLf Side");
                    LockRef(Ref, Form);
                end;
            else
                Error('Unknown step %1.', Step);
        end;
    end;

    local procedure LockRecord(var Row: Record "REC RefLf Row"; Form: Text)
    begin
        case Form of
            'keyrow':
                Row.SetRange(Id, 1);
            'keynone':
                Row.SetRange(Id, 99);
            'body':
                Row.SetRange(Body, 'other');
            'two':
                begin
                    Row.SetRange(Id, 1);
                    Row.SetRange(Body, 'other');
                end;
            'view':
                Row.SetView('WHERE(Field1=FILTER(1))');
            'found':
                begin
                    Row.SetRange(Id, 1);
                    Row.FindFirst();
                end;
            'waittrue':
                begin
                    Row.LockTable(true);
                    exit;
                end;
            else
                Error('Unknown form %1.', Form);
        end;
        Row.LockTable();
    end;

    local procedure LockRef(var Ref: RecordRef; Form: Text)
    begin
        case Form of
            'keyrow':
                Ref.Field(1).SetRange(1);
            'keynone':
                Ref.Field(1).SetRange(99);
            'body':
                Ref.Field(2).SetRange('other');
            'two':
                begin
                    Ref.Field(1).SetRange(1);
                    Ref.Field(2).SetRange('other');
                end;
            'view':
                Ref.SetView('WHERE(Field1=FILTER(1))');
            'found':
                begin
                    Ref.Field(1).SetRange(1);
                    Ref.FindFirst();
                end;
            'waittrue':
                begin
                    Ref.LockTable(true);
                    exit;
                end;
            else
                Error('Unknown form %1.', Form);
        end;
        Ref.LockTable();
    end;

    local procedure RunWrite(var Row: Record "REC RefLf Row"; Write: Text)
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
        Stored: Record "REC RefLf Row";
    begin
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;
}
