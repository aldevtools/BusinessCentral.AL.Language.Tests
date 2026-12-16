// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 59516 and 59517, helper codeunit 59519
// local object: the cells need a table that nothing else writes or locks
// Probe (AL Runner issue 10598): is a RecordRef.LockTable the same as a Record.LockTable for a write through an old buffer, whatever the buffer, the write and
//   the number of Commits are? Corpus pull request 2315 (StaleModifyRecordRefLock.al) measures it for one shape: the buffer of an Insert, one Commit,
//   Modify(false). Each cell here with a RecordRef lock has the same steps with a Record lock as its control, and the first four groups one without a lock.
// Every cell: the buffer of one variable, another variable modifies the row (Body 'other'), Commit, the lock step, then the write through the first
//   variable (Body 'stale').
//   Buffer: InsertBuffer, the variable inserted the row, in the transaction that the Commit closes; with TwoCommits there is a Commit after the Insert too.
//           GetBuffer, the variable read the committed row by Get before the other one modified it.
//   Write:  ModifyTrue, Modify(true); ModifyFalse, Modify(false); Delete, Delete(false).
//   Lock:   NoLock, RecordLock, RecordRefLock: of the table that is written.
//           OtherTable: of another table only. OtherTable_ThenThis: of another table and then of this one, both in the same way.
//           ThenCommit: of this table and then a Commit, which ends the lock.
//   write|text and write|code: the error of the write, 'none' without one. stored: Body of the row after the write, 'no row' without one.
// PREDICTED, not confirmed by a green run: the cell with the RecordRef lock reads as the one with the Record lock in every pair. Without a lock, with a lock of
//   another table only and after the Commit the write raises DB:RecordChanged. Under a lock of the table it passes, but not through a GetBuffer
//   (RU_Stale_GetBuffer_OtherLockTableGet of TestRecordStaleBufferWrite.al has that with a Get under the lock).
// Not measured: a RecordRef from GetTable or in another company, RecordRef.LockTable with arguments, a lock after a failed write, Delete(true), a Rename,
//   table triggers and events.
// Object ids 59516 and 59517 (tables), 59518 and 59519 (codeunits).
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

codeunit 59518 "REC RefLm Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure InsertBuffer_ModifyTrue_NoLock()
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
}

codeunit 59519 "REC RefLm Cells"
{
    var
        NoErrorTxt: Label 'REC_REFLM_NO_ERROR', Locked = true;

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

    local procedure MakeBuffer(var Row: Record "REC RefLm Row"; Buffer: Text)
    begin
        case Buffer of
            'insert':
                InsertRow(Row);
            'insert2':
                begin
                    InsertRow(Row);
                    Commit();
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
            'commit':
                Commit();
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
