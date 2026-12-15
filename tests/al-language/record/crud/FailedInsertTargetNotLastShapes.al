// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 85724 and helper codeunit 85726 of FailedInsertTargetNotLast.al; own tables 85942 and
//   85943, helper codeunits 85942, 85943 and 85991, test codeunits 85824 to 85839 and 85944 to 85959, 85992 and 85993
// local object: each cell needs a test codeunit of its own (see "One test" in FailedInsertTargetNotLast.al), and the Y cells need a table with
//   triggers and one with a secondary key
// Probe (AL Runner issue 10598): more cells of FailedInsertTargetNotLast.al, in shapes that application code often has. There a buffer takes a
//   source row, its key is moved to a row that exists, its guarded Insert fails and it is modified without a Find. When the target was sent in
//   one insert batch with a later row, the Modify raises DB:RecordChanged, unless the transaction holds a LockTable of the table. Question:
//   does the same hold for rows from Insert(true), without TransferFields, for a Modify whose result is used, for other reads of the source
//   row, for more than seven rows, for a table with triggers or a secondary key, and which locks count? And does it depend on how many Commits
//   (L) or Modifies of other rows (D) come after the batch was sent, on the place of TransferFields (U4, U5), on a
//   DeleteAll before the Inserts, on a write of another table after them, or on a Commit that comes from an `if Codeunit.Run` (P1 to P3), or on the copy of the
//   source row, when its key is moved in the buffer that read it (P4)?
// The steps, the readings and the run of a D, L, P, R, U, V, W, X or Z cell are those of FailedInsertTargetNotLast.al.
// The Y cells run the steps of A1 (the target is the last row) and A3 (one row after it) on two other tables: "REC FailIns Trig" has OnInsert and
//   OnModify triggers that write nothing to the database, "REC FailIns Key" has a secondary key on Body. They and V3 read insert, modify,
//   stored and rows, not the versions.
//
// MEASURED in run 49547031508 (head d7af21c8) on BC 27.5, 28.5 and 29.0, the same on the three: R, U1 to U3, V, W, X, Y and Z. Every prediction held.
// MEASURED in run 49583105378 (head 3ad3ebd7), the same on the three: D11 to D13, L4 to L6, P1 to P4, U4 and U5. Every prediction held. The rule behind all of them, which FailedInsertTargetNotLast.al has as its reading:
//   with a LockTable of the table held at the Modify it is written; otherwise a target that was sent in one batch with a later row, and not modified since,
//   raises. Insert(true) waits in the batch as Insert() does. A batch is sent at every fifth row (RowVersionBulkFlush.al), so T/10000 is in the
//   second batch with the row after it in X1 and X2, and is the last row of the second batch in X3. ReadIsolation UpdLock and FindSet(true) do not
//   count as the lock (Z1, Z2).
//   L6 has two Commits with nothing between them. D11 and D12 modify each row once, as a second Modify with the same Body may write nothing.
//   D13 has five rows, sent together at the fifth as in B2.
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
//   L4 S/10000 T/10000 T/20000 commit A/10000 commit A/20000 commit findset insert(true) transfer modify(true)  raised, Sorry
//   L5 S/10000 T/10000 T/20000 commit A/10000 commit A/20000 commit A/30000 commit A/40000 commit findset insert(true) transfer modify(true)  raised, Sorry
//   L6 S/10000 T/10000 T/20000 commit commit findset insert(true) transfer modify(true)                    raised, Sorry
//   D11 S/10000 T/10000 T/20000 T/30000 mod:T/20000 mod:T/30000 findset insert(true) transfer modify(true)  raised, Sorry
//   D12 S/10000 T/10000 T/20000 T/30000 findset mod:T/20000 mod:T/30000 insert(true) transfer modify(true)  raised, Sorry
//   D13 S/10000 T/10000 T/20000 T/30000 T/40000 findset mod:T/20000 mod:T/30000 mod:T/40000 mod:S/10000 insert(true) transfer modify(true)  raised, Sorry
//   U4 S/10000 T/10000 T/20000 findset insert(true) modify(true)                                           raised, Sorry
//   U5 S/10000 T/10000 T/20000 findset transfer insert(true) modify(true)                                  raised, Sorry
//   P1 R/10000 deleteall S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                raised, Sorry
//   P2 S/10000 T/10000 T/20000 findset side modside insert(true) transfer modify(true)                     raised, Sorry
//   P3 run findset insert(true) transfer modify(true)                                                      raised, Sorry
//   P4 S/10000 T/10000 T/20000 getown insert(true) modify(true)                                            raised, Sorry
//   S/10000..S/60000 in this table: the six rows S/10000, S/20000 and so on.
// Not measured: a Rename through the buffer after the failed Insert, where these cells have a Modify; a temporary record as the buffer that the
//   target row is copied to; a temporary table that holds the target row; a rollback, a Rename, ModifyAll or DeleteAll between the steps, another company, a LockTable through a RecordRef or of another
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

codeunit 85950 "REC FailIns L4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_L4_RowAfter_ThreeCommits()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit A/10000 commit A/20000 commit findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '5');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85951 "REC FailIns L5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_L5_RowAfter_FiveCommits()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit A/10000 commit A/20000 commit A/30000 commit A/40000 commit findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '7');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85952 "REC FailIns L6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_L6_RowAfter_TwoCommitsWithNothingBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit commit findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85953 "REC FailIns D11"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D11_TwoRowsAfterModified_BeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 T/30000 mod:T/20000 mod:T/30000 findset insert(true) transfer modify(true)');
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

codeunit 85954 "REC FailIns D12"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D12_TwoRowsAfterModified_AfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 T/30000 findset mod:T/20000 mod:T/30000 insert(true) transfer modify(true)');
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

codeunit 85955 "REC FailIns D13"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D13_FourRowsModified_AfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 T/30000 T/40000 findset mod:T/20000 mod:T/30000 mod:T/40000 mod:S/10000 insert(true) transfer modify(true)');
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

codeunit 85956 "REC FailIns U4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_U4_RowAfter_NoTransferFields()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) modify(true)');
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

codeunit 85957 "REC FailIns U5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_U5_RowAfter_TransferFieldsBeforeInsert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset transfer insert(true) modify(true)');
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

codeunit 85958 "REC FailIns P1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_P1_RowAfter_DeleteAllFirst()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'R/10000 deleteall S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85959 "REC FailIns P2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_P2_RowAfter_OtherTableWrittenAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset side modside insert(true) transfer modify(true)');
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

codeunit 85992 "REC FailIns P3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_P3_RowAfter_CommitOfCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'run findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85993 "REC FailIns P4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_P4_RowAfter_KeyMovedInTheReadBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 getown insert(true) modify(true)');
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

// Step run of "REC FailIns Cells": the three rows of A3. The Commit at its end ends their transaction.
codeunit 85991 "REC FailIns Run"
{
    trigger OnRun()
    var
        Row: Record "REC FailIns Row";
    begin
        InsertRow(Row, 'S', 10000);
        InsertRow(Row, 'T', 10000);
        InsertRow(Row, 'T', 20000);
    end;

    local procedure InsertRow(var Row: Record "REC FailIns Row"; Grp: Code[10]; LineNo: Integer)
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := CopyStr(Grp + '/' + Format(LineNo, 0, 9), 1, MaxStrLen(Row.Body));
        Row.Insert();
    end;
}
