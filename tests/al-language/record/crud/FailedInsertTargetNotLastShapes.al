// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 85724 and helper codeunit 85726 of FailedInsertTargetNotLast.al; own tables 85942 and
//   85943, helper codeunits 85942 and 85943, test codeunits 85824 to 85839 and 85944 to 85949
// local object: each cell needs a test codeunit of its own (see "One test" in FailedInsertTargetNotLast.al), and the Y cells need a table with
//   triggers and one with a secondary key
// Probe (AL Runner issue 10598): more cells of FailedInsertTargetNotLast.al, in shapes that application code often has. There a buffer takes a
//   source row, its key is moved to a row that exists, its guarded Insert fails and it is modified without a Find. When the target was sent in
//   one insert batch with a later row, the Modify raises DB:RecordChanged, unless the transaction holds a LockTable of the table. Question:
//   does the same hold for rows from Insert(true), without TransferFields, for a Modify whose result is used, for other reads of the source
//   row, for more than seven rows, for a table with triggers or a secondary key, and which locks count?
// The steps, the readings and the run of an R, U, V, W, X or Z cell are those of FailedInsertTargetNotLast.al.
// The Y cells run the steps of A1 (the target is the last row) and A3 (one row after it) on two other tables: "REC FailIns Trig" has OnInsert and
//   OnModify triggers that write nothing to the database, "REC FailIns Key" has a secondary key on Body. They and V3 read insert, modify,
//   stored and rows, not the versions.
//
// PREDICTED, not yet measured, every expected value: each cell follows the rule that FailedInsertTargetNotLast.al has as its reading.
//   Insert(true) waits in the batch as Insert() does. A batch is sent at every fifth row (RowVersionBulkFlush.al), so T/10000 is in the
//   second batch with the row after it in X1 and X2, and is the last row of the second batch in X3. Only a LockTable counts as the lock, not
//   ReadIsolation UpdLock or FindSet(true) (Z1, Z2). A Modify whose result is used raises as the statement does (U2).
//   The least certain are U2, Z1 and Z2.
//      sequence                                                                                          Modify
//   R1 S/10000! T/10000 T/20000 findset insert(true) transfer modify(true)                               raised, Sorry
//   R2 S/10000 T/10000! T/20000 findset insert(true) transfer modify(true)                               raised, Sorry
//   R3 S/10000 T/10000 T/20000! findset insert(true) transfer modify(true)                               raised, Sorry
//   R4 S/10000! T/10000! T/20000! findset insert(true) transfer modify(true)                             raised, Sorry
//   U1 S/10000 T/10000 T/20000 findset insert(true) assign modify(true)                                  raised, Sorry
//   U2 S/10000 T/10000 T/20000 findset insert(true) transfer modify?                                     raised, Sorry
//   U3 S/10000 T/10000 findset insert(true) transfer modify?                                             written
//   V1 S/10000 T/10000 T/20000 findfirst insert(true) transfer modify(true)                              raised, Sorry
//   V2 R/10000 S/10000 T/10000 T/20000 findnext insert(true) transfer modify(true)                       raised, Sorry
//   V3 S/10000 T/10000 T/20000 loadfields get insert(true) transfer modify(true)                         raised, Sorry
//   W1 S/10000 T/10000 T/20000 locktable get insert(true) transfer modify(true)                          written
//   W2 S/10000 T/10000 T/20000 locktable findset mod:T/20000 insert(true) transfer modify(true)          written
//   W3 S/10000 T/10000 T/20000 locktable locktable locktable findset insert(true) transfer modify(true)  written
//   X1 S/10000..S/60000 T/10000 T/20000 findset insert(true) transfer modify(true)                       raised, Sorry
//   X2 S/10000..S/80000 T/10000 T/20000 findset insert(true) transfer modify(true)                       raised, Sorry
//   X3 S/10000..S/90000 T/10000 T/20000 findset insert(true) transfer modify(true)                       written
//   Z1 S/10000 T/10000 T/20000 updlock findset insert(true) transfer modify(true)                        raised, Sorry
//   Z2 S/10000 T/10000 T/20000 findset(true) insert(true) transfer modify(true)                          raised, Sorry
//   Y1 the steps of A1 on REC FailIns Trig                                                               written
//   Y2 the steps of A3 on REC FailIns Trig                                                               raised, Sorry
//   Y3 the steps of A1 on REC FailIns Key                                                                written
//   Y4 the steps of A3 on REC FailIns Key                                                                raised, Sorry
//   S/10000..S/60000 in this table: the six rows S/10000, S/20000 and so on.
// Not measured: a rollback, a Rename, ModifyAll or DeleteAll between the steps, another company, a LockTable through a RecordRef or of another
//   table, triggers that write, subscribers, a second failed Insert, and what else FailedInsertTargetNotLast.al lists.
// BC versions: 27, 28, 29 by CI
table 85942 "REC FailIns Trig"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Calls += 1;
    end;

    trigger OnModify()
    begin
        Calls += 1;
    end;

    var
        Calls: Integer;
}

table 85943 "REC FailIns Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
        key(ByBody; Body) { }
    }
}

codeunit 85942 "REC FailIns Trig Cells"
{
    var
        NoErrorTxt: Label 'REC_FAILINS_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of A1, or with RowAfter those of A3, and observes insert, modify, stored and rows.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; RowAfter: Boolean)
    var
        Row: Record "REC FailIns Trig";
        NewRow: Record "REC FailIns Trig";
        Stored: Text;
        Rows: Text;
    begin
        InsertRow('S', 10000);
        InsertRow('T', 10000);
        if RowAfter then
            InsertRow('T', 20000);
        Row.SetRange(Grp, 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow.Grp := 'T';
        if NewRow.Insert(true) then
            Observer.Observe('insert', 'done')
        else
            Observer.Observe('insert', 'failed');
        NewRow.TransferFields(Row, false);
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredTarget();
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.ObserveError('modify');
            Stored := StoredTarget();
            Rows := RowCount();
        end else begin
            ClearLastError();
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end;
        Observer.Observe('stored', Stored);
        Observer.Observe('rows', Rows);
        Row.Reset();
        Row.DeleteAll();
    end;

    local procedure InsertRow(Grp: Code[10]; LineNo: Integer)
    var
        Row: Record "REC FailIns Trig";
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := CopyStr(Grp + '/' + Format(LineNo, 0, 9), 1, MaxStrLen(Row.Body));
        Row.Insert();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailIns Trig";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailIns Trig";
    begin
        exit(Format(Stored.Count()));
    end;
}

codeunit 85943 "REC FailIns Key Cells"
{
    var
        NoErrorTxt: Label 'REC_FAILINS_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of A1, or with RowAfter those of A3, and observes insert, modify, stored and rows.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; RowAfter: Boolean)
    var
        Row: Record "REC FailIns Key";
        NewRow: Record "REC FailIns Key";
        Stored: Text;
        Rows: Text;
    begin
        InsertRow('S', 10000);
        InsertRow('T', 10000);
        if RowAfter then
            InsertRow('T', 20000);
        Row.SetRange(Grp, 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow.Grp := 'T';
        if NewRow.Insert(true) then
            Observer.Observe('insert', 'done')
        else
            Observer.Observe('insert', 'failed');
        NewRow.TransferFields(Row, false);
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredTarget();
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.ObserveError('modify');
            Stored := StoredTarget();
            Rows := RowCount();
        end else begin
            ClearLastError();
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end;
        Observer.Observe('stored', Stored);
        Observer.Observe('rows', Rows);
        Row.Reset();
        Row.DeleteAll();
    end;

    local procedure InsertRow(Grp: Code[10]; LineNo: Integer)
    var
        Row: Record "REC FailIns Key";
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := CopyStr(Grp + '/' + Format(LineNo, 0, 9), 1, MaxStrLen(Row.Body));
        Row.Insert();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailIns Key";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailIns Key";
    begin
        exit(Format(Stored.Count()));
    end;
}

codeunit 85824 "REC FailIns R1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_R1_InsertTrue_Source()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000! T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85825 "REC FailIns R2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_R2_InsertTrue_Target()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000! T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85826 "REC FailIns R3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_R3_InsertTrue_RowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000! findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85827 "REC FailIns R4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_R4_InsertTrue_AllRows()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000! T/10000! T/20000! findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85828 "REC FailIns U1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_U1_FieldAssigned_NoTransferFields()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) assign modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85829 "REC FailIns U2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_U2_ModifyResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer modify?');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85830 "REC FailIns U3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_U3_ModifyResultUsed_TargetLast()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 findset insert(true) transfer modify?');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85831 "REC FailIns V1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_V1_SourceByFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findfirst insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85832 "REC FailIns V2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_V2_SourceByFindAndNext()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'R/10000 S/10000 T/10000 T/20000 findnext insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85833 "REC FailIns V3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_V3_SourceWithSetLoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 loadfields get insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 85834 "REC FailIns W1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_W1_GetUnderLock()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 locktable get insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85835 "REC FailIns W2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_W2_WriteAfterReadUnderLock()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 locktable findset mod:T/20000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85836 "REC FailIns W3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_W3_ThreeLockTables()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 locktable locktable locktable findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85837 "REC FailIns X1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_X1_SixSources_TargetInSecondBatch()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 S/40000 S/50000 S/60000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85838 "REC FailIns X2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_X2_EightSources_FullSecondBatch()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 S/40000 S/50000 S/60000 S/70000 S/80000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85839 "REC FailIns X3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_X3_NineSources_TargetLastOfSecondBatch()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 S/40000 S/50000 S/60000 S/70000 S/80000 S/90000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '11');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85944 "REC FailIns Z1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Z1_UpdLockRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 updlock findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85945 "REC FailIns Z2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Z2_FindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset(true) insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85946 "REC FailIns Y1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y1_Triggers_TargetLast()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Trig Cells";
    begin
        Cells.ObserveCell(Observer, false);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;
}

codeunit 85947 "REC FailIns Y2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y2_Triggers_RowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Trig Cells";
    begin
        Cells.ObserveCell(Observer, true);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 85948 "REC FailIns Y3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y3_SecondaryKey_TargetLast()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Key Cells";
    begin
        Cells.ObserveCell(Observer, false);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;
}

codeunit 85949 "REC FailIns Y4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_Y4_SecondaryKey_RowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Key Cells";
    begin
        Cells.ObserveCell(Observer, true);
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}
