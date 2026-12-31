// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 76826, helper codeunit 76828
// local object: the cells need a table that nothing else writes or locks
// Probe (AL Runner issue 10598): does what the variable holds when it locks change what a LockTable does for a write through an old buffer?
//   StaleWriteRecordRefLock.al has the lock of a fresh variable, and after its Get or FindFirst: the write of an Insert buffer goes through. Here the
//   variable has read a row another way, comes from GetTable, or has a filter group, marks, a sort direction, load fields or more arguments.
// Every cell: row 2 is there, one variable inserts row 1, another variable modifies it (Body 'other'), Commit, the lock step, then the write
//   through the first variable (Body 'stale'). Each cell with a RecordRef lock has the same steps with a Record lock.
//   OtherCompany: the lock is of the table in another company alone, with a filter or an argument.
//   write|text and write|code: the error of the write, 'none' without one. stored: Body of the row after the write, 'no row' without one.
// Not measured: LockTable(false) and RecordRef.LockTable(true, true), which raise an error of their own; a lock taken through the variable that
//   writes (every lock here is taken through a variable of its own); a variable that wrote a row before it locks.
// No Initialize(): the helper cleans on purpose. ObserveWrite deletes every row and commits before the cell's rows are written and again after the
//   write, so no cell sees a row of another.
// Measured by CI run 52922461916 on BC 27.5, 28.5 and 29.0: every cell reads as expected, alike on each version.
// BC versions: 27, 28, 29 by CI
table 76826 "REC RefLs Row"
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

codeunit 76827 "REC RefLs Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ModifyFalse_RecordLock_AfterFindSet()
    // CLAIM: Record.LockTable after FindSet: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:findset', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterFindSet()
    // CLAIM: RecordRef.LockTable after FindSet: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:findset', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterFindSet()
    // CLAIM: Record.LockTable after FindSet: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:findset', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterFindSet()
    // CLAIM: RecordRef.LockTable after FindSet: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:findset', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_AfterLoop()
    // CLAIM: Record.LockTable after a FindSet and Next to the last row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:loop', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterLoop()
    // CLAIM: RecordRef.LockTable after a FindSet and Next to the last row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:loop', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterLoop()
    // CLAIM: Record.LockTable after a FindSet and Next to the last row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:loop', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterLoop()
    // CLAIM: RecordRef.LockTable after a FindSet and Next to the last row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:loop', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_AfterFindLast()
    // CLAIM: Record.LockTable after FindLast, which reads row 2: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:findlast', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterFindLast()
    // CLAIM: RecordRef.LockTable after FindLast, which reads row 2: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:findlast', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterFindLast()
    // CLAIM: Record.LockTable after FindLast, which reads row 2: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:findlast', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterFindLast()
    // CLAIM: RecordRef.LockTable after FindLast, which reads row 2: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:findlast', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_AfterFind()
    // CLAIM: Record.LockTable after Find('-'): Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:find', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterFind()
    // CLAIM: RecordRef.LockTable after Find('-'): Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:find', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterFind()
    // CLAIM: Record.LockTable after Find('-'): Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:find', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterFind()
    // CLAIM: RecordRef.LockTable after Find('-'): Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:find', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_AfterNext()
    // CLAIM: Record.LockTable after FindSet and one Next, which reads row 2: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:next', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterNext()
    // CLAIM: RecordRef.LockTable after FindSet and one Next, which reads row 2: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:next', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterNext()
    // CLAIM: Record.LockTable after FindSet and one Next, which reads row 2: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:next', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterNext()
    // CLAIM: RecordRef.LockTable after FindSet and one Next, which reads row 2: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:next', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_AfterGetBySystemId()
    // CLAIM: Record.LockTable after GetBySystemId of the row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:sysid', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterGetBySystemId()
    // CLAIM: RecordRef.LockTable after GetBySystemId of the row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:sysid', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterGetBySystemId()
    // CLAIM: Record.LockTable after GetBySystemId of the row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:sysid', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterGetBySystemId()
    // CLAIM: RecordRef.LockTable after GetBySystemId of the row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:sysid', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_OfAReadRecord()
    // CLAIM: Record.LockTable (the RecordRef: from GetTable of a record that read the row by Get; the Record: that record):
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:ofread', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_OfAReadRecord()
    // CLAIM: RecordRef.LockTable (the RecordRef: from GetTable of a record that read the row by Get; the Record: that record):
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:ofread', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_OfAReadRecord()
    // CLAIM: Record.LockTable (the RecordRef: from GetTable of a record that read the row by Get; the Record: that record):
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:ofread', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_OfAReadRecord()
    // CLAIM: RecordRef.LockTable (the RecordRef: from GetTable of a record that read the row by Get; the Record: that record):
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:ofread', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_OfAFilteredRecord()
    // CLAIM: Record.LockTable (the RecordRef: from GetTable of a record with a filter; the Record: that record): Modify(false)
    //   goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:offiltered', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_OfAFilteredRecord()
    // CLAIM: RecordRef.LockTable (the RecordRef: from GetTable of a record with a filter; the Record: that record):
    //   Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:offiltered', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_OfAFilteredRecord()
    // CLAIM: Record.LockTable (the RecordRef: from GetTable of a record with a filter; the Record: that record): Delete(false)
    //   goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:offiltered', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_OfAFilteredRecord()
    // CLAIM: RecordRef.LockTable (the RecordRef: from GetTable of a record with a filter; the Record: that record):
    //   Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:offiltered', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_FilterGroupTwo()
    // CLAIM: Record.LockTable with a filter on the key in filter group 2: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:grouptwo', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_FilterGroupTwo()
    // CLAIM: RecordRef.LockTable with a filter on the key in filter group 2: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:grouptwo', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_FilterGroupTwo()
    // CLAIM: Record.LockTable with a filter on the key in filter group 2: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:grouptwo', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_FilterGroupTwo()
    // CLAIM: RecordRef.LockTable with a filter on the key in filter group 2: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:grouptwo', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_AfterSetRecFilter()
    // CLAIM: Record.LockTable after Get and SetRecFilter: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:recfilter', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_AfterSetRecFilter()
    // CLAIM: RecordRef.LockTable after Get and SetRecFilter: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:recfilter', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_AfterSetRecFilter()
    // CLAIM: Record.LockTable after Get and SetRecFilter: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:recfilter', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_AfterSetRecFilter()
    // CLAIM: RecordRef.LockTable after Get and SetRecFilter: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:recfilter', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_MarkedOnly()
    // CLAIM: Record.LockTable with the row marked and MarkedOnly set: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:marked', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_MarkedOnly()
    // CLAIM: RecordRef.LockTable with the row marked and MarkedOnly set: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:marked', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_MarkedOnly()
    // CLAIM: Record.LockTable with the row marked and MarkedOnly set: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:marked', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_MarkedOnly()
    // CLAIM: RecordRef.LockTable with the row marked and MarkedOnly set: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:marked', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_Descending()
    // CLAIM: Record.LockTable with Ascending(false): Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:descending', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_Descending()
    // CLAIM: RecordRef.LockTable with Ascending(false): Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:descending', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_Descending()
    // CLAIM: Record.LockTable with Ascending(false): Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:descending', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_Descending()
    // CLAIM: RecordRef.LockTable with Ascending(false): Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:descending', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_LoadFields()
    // CLAIM: Record.LockTable after SetLoadFields and Get of the row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:loadfields', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_LoadFields()
    // CLAIM: RecordRef.LockTable after SetLoadFields and Get of the row: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:loadfields', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_LoadFields()
    // CLAIM: Record.LockTable after SetLoadFields and Get of the row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:loadfields', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_LoadFields()
    // CLAIM: RecordRef.LockTable after SetLoadFields and Get of the row: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:loadfields', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_WaitTrueVersionFalse()
    // CLAIM: Record.LockTable as LockTable(true, false): Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:truefalse', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_WaitTrueVersionFalse()
    // CLAIM: RecordRef.LockTable as LockTable(true, false): Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:truefalse', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_WaitTrueVersionFalse()
    // CLAIM: Record.LockTable as LockTable(true, false): Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:truefalse', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_WaitTrueVersionFalse()
    // CLAIM: RecordRef.LockTable as LockTable(true, false): Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:truefalse', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_FilterWaitTrue()
    // CLAIM: Record.LockTable as LockTable(true) with a filter on the key: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:filtertrue', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_FilterWaitTrue()
    // CLAIM: RecordRef.LockTable as LockTable(true) with a filter on the key: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:filtertrue', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_FilterWaitTrue()
    // CLAIM: Record.LockTable as LockTable(true) with a filter on the key: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:filtertrue', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_FilterWaitTrue()
    // CLAIM: RecordRef.LockTable as LockTable(true) with a filter on the key: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:filtertrue', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordLock_FilterFindSetWaitTrue()
    // CLAIM: Record.LockTable as LockTable(true) with a filter on the key, after FindSet: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:filterreadtrue', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_RecordRefLock_FilterFindSetWaitTrue()
    // CLAIM: RecordRef.LockTable as LockTable(true) with a filter on the key, after FindSet: Modify(false) goes through, and stored reads 'stale'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:filterreadtrue', 'modify');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordLock_FilterFindSetWaitTrue()
    // CLAIM: Record.LockTable as LockTable(true) with a filter on the key, after FindSet: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'rec:filterreadtrue', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_RecordRefLock_FilterFindSetWaitTrue()
    // CLAIM: RecordRef.LockTable as LockTable(true) with a filter on the key, after FindSet: Delete(false) goes through, and stored reads 'no row'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'ref:filterreadtrue', 'delete');
        Observer.Expect('write|text', 'none');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_OtherCompany_RecordLock_Filter()
    // CLAIM: Record.LockTable of the table in another company alone, with a filter on the key: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'recother:keyrow', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_OtherCompany_RecordRefLock_Filter()
    // CLAIM: RecordRef.LockTable of the table in another company alone, with a filter on the key: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'refother:keyrow', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_OtherCompany_RecordLock_WaitTrue()
    // CLAIM: Record.LockTable of the table in another company alone, as LockTable(true): Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'recother:true', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_OtherCompany_RecordRefLock_WaitTrue()
    // CLAIM: RecordRef.LockTable of the table in another company alone, as LockTable(true): Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'refother:true', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_OtherCompany_RecordLock_FilterGroupTwo()
    // CLAIM: Record.LockTable of the table in another company alone, with a filter in filter group 2: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'recother:grouptwo', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_OtherCompany_RecordRefLock_FilterGroupTwo()
    // CLAIM: RecordRef.LockTable of the table in another company alone, with a filter in filter group 2: Modify(false) raises
    //   DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, 'refother:grouptwo', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFalse_NoLock()
    // Kept as the control of this file's cells: "REC RefLk Stale Tests"/StaleInsertBuffer_S0_NothingBetween (StaleModifyRecordRefLock.al) already pins it.
    // CLAIM: No lock: Modify(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, '', 'modify');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_NoLock()
    // Kept as the control of this file's cells: "REC RefLm Tests"/InsertBuffer_Delete_NoLock (StaleWriteRecordRefLock.al) already pins it.
    // CLAIM: No lock: Delete(false) raises DB:RecordChanged, and stored reads 'other'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLs Cells";
    begin
        Cells.ObserveWrite(Observer, '', 'delete');
        Observer.Expect('write|text', 'The changes to the REC RefLs Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;
}

codeunit 76828 "REC RefLs Cells"
{
    var
        NoErrorTxt: Label 'REC_REFLS_NO_ERROR', Locked = true;
        RowSystemId: Guid;

    /// <summary>One cell: the Insert buffer of Row, the other variable's committed Modify, the lock step, then the write through Row.</summary>
    procedure ObserveWrite(var Observer: Codeunit "Probe Observer"; LockStep: Text; Write: Text)
    var
        Row: Record "REC RefLs Row";
        Stored: Text;
    begin
        Row.DeleteAll();
        InsertRowTwo();
        Commit();
        Row.Id := 1;
        Row.Body := 'start';
        Row.Insert(false);
        RowSystemId := Row.SystemId;
        ModifyRowOne();
        Commit();
        RunLock(LockStep);
        Row.Body := 'stale';
        asserterror begin
            if Write = 'delete' then
                Row.Delete(false)
            else
                Row.Modify(false);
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
        DeleteRows();
        Commit();
    end;

    local procedure InsertRowTwo()
    var
        Row: Record "REC RefLs Row";
    begin
        Row.Id := 2;
        Row.Body := 'two';
        Row.Insert(false);
    end;

    local procedure ModifyRowOne()
    var
        Row: Record "REC RefLs Row";
    begin
        Row.Get(1);
        Row.Body := 'other';
        Row.Modify(false);
    end;

    local procedure DeleteRows()
    var
        Row: Record "REC RefLs Row";
    begin
        Row.DeleteAll();
    end;

    local procedure RunLock(LockStep: Text)
    var
        Row: Record "REC RefLs Row";
        Ref: RecordRef;
        Form: Text;
    begin
        if LockStep = '' then
            exit;
        Form := LockStep.Split(':').Get(2);
        case LockStep.Split(':').Get(1) of
            'rec':
                LockRecord(Row, Form);
            'recother':
                begin
                    Row.ChangeCompany(OtherCompany());
                    LockRecord(Row, Form);
                end;
            'ref':
                begin
                    // GetTable opens the RecordRef itself.
                    if not (Form in ['ofread', 'offiltered']) then
                        Ref.Open(Database::"REC RefLs Row");
                    LockRef(Ref, Form);
                end;
            'refother':
                begin
                    Ref.Open(Database::"REC RefLs Row", false, OtherCompany());
                    LockRef(Ref, Form);
                end;
            else
                Error('Unknown lock %1.', LockStep);
        end;
    end;

    local procedure LockRecord(var Row: Record "REC RefLs Row"; Form: Text)
    begin
        case Form of
            'findset':
                Row.FindSet();
            'loop':
                begin
                    if Row.FindSet() then
                        repeat
                        until Row.Next() = 0;
                end;
            'findlast':
                Row.FindLast();
            'find':
                Row.Find('-');
            'next':
                begin
                    Row.FindSet();
                    Row.Next();
                end;
            'sysid':
                Row.GetBySystemId(RowSystemId);
            'ofread':
                Row.Get(1);
            'offiltered':
                Row.SetRange(Id, 1);
            'grouptwo':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 1);
                    Row.FilterGroup(0);
                end;
            'recfilter':
                begin
                    Row.Get(1);
                    Row.SetRecFilter();
                end;
            'marked':
                begin
                    Row.Get(1);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'descending':
                Row.Ascending(false);
            'loadfields':
                begin
                    Row.SetLoadFields(Id);
                    Row.Get(1);
                end;
            'keyrow':
                Row.SetRange(Id, 1);
            'true':
                begin
                    Row.LockTable(true);
                    exit;
                end;
            'truefalse':
                begin
                    Row.LockTable(true, false);
                    exit;
                end;
            'filtertrue':
                begin
                    Row.SetRange(Id, 1);
                    Row.LockTable(true);
                    exit;
                end;
            'filterreadtrue':
                begin
                    Row.SetRange(Id, 1);
                    Row.FindSet();
                    Row.LockTable(true);
                    exit;
                end;
            else
                Error('Unknown form %1.', Form);
        end;
        Row.LockTable();
    end;

    local procedure LockRef(var Ref: RecordRef; Form: Text)
    var
        Source: Record "REC RefLs Row";
    begin
        case Form of
            'findset':
                Ref.FindSet();
            'loop':
                begin
                    if Ref.FindSet() then
                        repeat
                        until Ref.Next() = 0;
                end;
            'findlast':
                Ref.FindLast();
            'find':
                Ref.Find('-');
            'next':
                begin
                    Ref.FindSet();
                    Ref.Next();
                end;
            'sysid':
                Ref.GetBySystemId(RowSystemId);
            'ofread':
                begin
                    Source.Get(1);
                    Ref.GetTable(Source);
                end;
            'offiltered':
                begin
                    Source.SetRange(Id, 1);
                    Ref.GetTable(Source);
                end;
            'grouptwo':
                begin
                    Ref.FilterGroup(2);
                    Ref.Field(1).SetRange(1);
                    Ref.FilterGroup(0);
                end;
            'recfilter':
                begin
                    Ref.Get(RowId());
                    Ref.SetRecFilter();
                end;
            'marked':
                begin
                    Ref.Get(RowId());
                    Ref.Mark(true);
                    Ref.MarkedOnly(true);
                end;
            'descending':
                Ref.Ascending(false);
            'loadfields':
                begin
                    Ref.SetLoadFields(1);
                    Ref.Get(RowId());
                end;
            'keyrow':
                Ref.Field(1).SetRange(1);
            'true':
                begin
                    Ref.LockTable(true);
                    exit;
                end;
            'truefalse':
                begin
                    Ref.LockTable(true, false);
                    exit;
                end;
            'filtertrue':
                begin
                    Ref.Field(1).SetRange(1);
                    Ref.LockTable(true);
                    exit;
                end;
            'filterreadtrue':
                begin
                    Ref.Field(1).SetRange(1);
                    Ref.FindSet();
                    Ref.LockTable(true);
                    exit;
                end;
            else
                Error('Unknown form %1.', Form);
        end;
        Ref.LockTable();
    end;

    /// <summary>The RecordId of row 1, without a read.</summary>
    local procedure RowId(): RecordId
    var
        Row: Record "REC RefLs Row";
    begin
        Row.Id := 1;
        exit(Row.RecordId());
    end;

    local procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    local procedure StoredBody(): Text
    var
        Stored: Record "REC RefLs Row";
    begin
        if not Stored.Get(1) then
            exit('no row');
        exit(Stored.Body);
    end;
}
