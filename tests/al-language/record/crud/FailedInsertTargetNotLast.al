// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 85724 and 85725, helper codeunit 85726, test codeunits 85727 to 85771
// local object: the tests commit (cells I1 to I8), and each cell needs a test codeunit of its own (see "One test" below)
// Probe (AL Runner issue 10598): a buffer takes a source row (`NewRow := Row`), its key is moved to a row that exists (T/10000), its
//   guarded Insert fails, and it is modified without a Find (`TransferFields(Row, false)`, `Modify(true)`). All rows are inserted in
//   the open transaction, except in the cells with a Commit. Question: when does BC write the row, and when does it raise
//   DB:RecordChanged, if the target row is not the last row that the transaction inserted. Neighbor of
//   TestRecordFailedInsertMovedKey.al, where no cell inserts a row after the target row.
// Measured on BC 27.5, 28.5 and 29.0 by the CI of corpus pull request 2275: the same readings on all three, and every test asserts
//   all of them.
//
// A cell is a sequence of steps, run from left to right:
//   S/10000           inserts the row with Grp S, Line No. 10000 and Body 'S/10000', as the statement Insert(). S rows are the source
//                     rows, T/10000 is the target row. All these steps use one record variable
//   S/10000?          the same with the result of the Insert used
//   side              inserts a row of another table
//   mod:X, del:X      another variable gets row X and modifies it (Body 'mod X') or deletes it
//   get:X             another variable gets row X
//   commit            Commit()
//   findset, get      reads S/10000 into Row (SetRange on Grp and FindSet, or Get), then NewRow := Row and NewRow.Grp := 'T'
//   insert(true)      NewRow.Insert(true), its result used; insert(false) is Insert(false)
//   find              NewRow.Find()
//   transfer          NewRow.TransferFields(Row, false)
//   modify(true)      NewRow.Modify(true); modify(false) is Modify(false)
//
// Readings of a cell:
//   insert            'failed' or 'done'
//   modify|text, modify|code   the error of the Modify; 'none' for both when it returned
//   stored, rows      the Body of T/10000 ('no row' without one) and the number of rows of the table, read by another variable
//   buffer version    SystemRowVersion of NewRow just before the Modify against that of the stored T/10000: below, equal or above
//   newest other row  the highest SystemRowVersion of the other rows of the table against that of T/10000: below, equal or above
//
// asserterror: the Modify runs inside asserterror, as in TestRecordFailedInsertMovedKey.al. A TryFunction cannot be used: a write
//   inside one is not allowed (DisableWriteInsideTryFunctions). When the Modify returns, `stored` and `rows` are read inside the
//   asserterror, before its rollback, so they show what the Modify wrote. When it raises, the rollback takes all rows that were not
//   committed, and they are read after it: 'no row' and 0 rows, and in the cells with a Commit the committed rows.
// The two versions are not read before that Modify, because a read of the target row could change the answer. After the rollback the
//   same steps run a second time, up to the transfer, and the versions are read in place of the Modify.
// One test: each test codeunit has one test, so each cell starts in a transaction of its own under every test isolation. No cell
//   writes before its first step. Every test empties its tables after each of the two runs (the cells with a Commit with one more
//   Commit) and before it compares, so a test that passes leaves no row. A step that raises outside the asserterror can leave
//   committed rows in a cell with a Commit. The codeunit isolation of the test runner rolls them back. Without it the next cell fails
//   at its own Inserts and does not give a wrong reading.
//
// READINGS. written = no error, `stored` is the Body of the source row. Both errors have the code DB:RecordChanged:
//   "raised, Sorry"   'Sorry, we just updated this page. Reopen it, and try again.'
//   "raised, long"    'The changes to the REC FailIns Row record cannot be saved because some information on the page is not up-to-date.
//                     ...', the text that TestRecordFailedInsertMovedKey.al has
//       sequence                                                                            Modify         buffer newest other row
//   A1  S/10000 T/10000 findset insert(true) transfer modify(true)                          written        below  below
//   A2  S/10000 S/20000 T/10000 findset insert(true) transfer modify(true)                  written        below  below
//   A3  S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                  raised, Sorry  below  above
//   A4  S/10000 S/20000 T/10000 T/20000 findset insert(true) transfer modify(true)          raised, Sorry  below  above
//   B1  S/10000 T/10000 T/20000 T/30000 findset insert(true) transfer modify(true)          raised, Sorry  below  above
//   B2  S/10000 T/10000 T/20000 T/30000 T/40000 findset insert(true) transfer modify(true)  raised, Sorry  below  above
//   B3  S/10000 T/10000 T/5000 findset insert(true) transfer modify(true)                   raised, Sorry  below  above
//   B4  S/10000 T/5000 T/10000 findset insert(true) transfer modify(true)                   written        below  below
//   B5  S/10000 T/20000 T/10000 findset insert(true) transfer modify(true)                  written        below  below
//   B6  S/10000 T/10000 A/10000 findset insert(true) transfer modify(true)                  raised, Sorry  below  above
//   B7  S/10000 T/10000 Z/10000 findset insert(true) transfer modify(true)                  raised, Sorry  below  above
//   C1  S/10000 T/10000 side findset insert(true) transfer modify(true)                     written        below  below
//   C2  S/10000 T/10000 T/20000 side findset insert(true) transfer modify(true)             raised, Sorry  below  above
//   D1  S/10000 T/10000 T/20000 mod:T/10000 findset insert(true) transfer modify(true)      written        below  below
//   D2  S/10000 T/10000 T/20000 findset mod:T/10000 insert(true) transfer modify(true)      written        below  below
//   D3  S/10000 T/10000 T/20000 mod:S/10000 findset insert(true) transfer modify(true)      written        above  above
//   D4  S/10000 T/10000 T/20000 findset mod:S/10000 insert(true) transfer modify(true)      raised, Sorry  below  above
//   D5  S/10000 T/10000 T/20000 mod:T/20000 findset insert(true) transfer modify(true)      raised, Sorry  below  above
//   D6  S/10000 T/10000 T/20000 findset mod:T/20000 insert(true) transfer modify(true)      raised, Sorry  below  above
//   D7  S/10000 T/10000 T/20000 del:T/20000 findset insert(true) transfer modify(true)      raised, Sorry  below  below
//   D8  S/10000 T/10000 T/20000 findset del:T/20000 insert(true) transfer modify(true)      raised, Sorry  below  below
//   D9  S/10000 T/10000 mod:T/10000 T/20000 findset insert(true) transfer modify(true)      written        below  above
//   D10 S/10000 T/10000 get:S/10000 T/20000 findset insert(true) transfer modify(true)      written        below  above
//   E1  S/10000 T/10000 T/20000 findset insert(false) transfer modify(false)                raised, Sorry  below  above
//   E2  S/10000 T/10000 T/20000 findset insert(false) transfer modify(true)                 raised, Sorry  below  above
//   E3  S/10000 T/10000 T/20000 findset insert(true) transfer modify(false)                 raised, Sorry  below  above
//   E4  S/10000 T/10000 findset insert(false) transfer modify(false)                        written        below  below
//   F1  T/10000 S/10000 findset insert(true) transfer modify(true)                          written        above  above
//   F2  T/10000 S/10000 S/20000 findset insert(true) transfer modify(true)                  written        above  above
//   F3  S/10000 T/10000 S/20000 findset insert(true) transfer modify(true)                  raised, Sorry  below  above
//   G1  S/10000 T/10000 T/20000 get insert(true) transfer modify(true)                      raised, Sorry  below  above
//   G2  S/10000 T/10000 get insert(true) transfer modify(true)                              written        below  below
//   G3  S/10000 get T/10000 T/20000 insert(true) transfer modify(true)                      raised, Sorry  below  above
//   H1  S/10000 T/10000 T/20000 findset insert(true) find transfer modify(true)             written        equal  above
//   H2  S/10000 T/10000 T/20000 findset insert(true) get:T/10000 transfer modify(true)      raised, Sorry  below  above
//   I1  S/10000 T/10000 T/20000 commit findset insert(true) transfer modify(true)           raised, Sorry  below  above
//   I2  S/10000 T/10000 commit findset insert(true) transfer modify(true)                   raised, long   below  below
//   I3  S/10000 T/10000 T/20000 findset commit insert(true) transfer modify(true)           raised, Sorry  below  above
//   I4  S/10000 T/10000 findset commit insert(true) transfer modify(true)                   written        below  below
//   I5  S/10000 T/10000 commit T/20000 findset insert(true) transfer modify(true)           written        below  above
//   I6  S/10000 get commit T/10000 T/20000 insert(true) transfer modify(true)               raised, Sorry  below  above
//   I7  S/10000 T/10000 T/20000 commit get insert(true) transfer modify(true)               raised, Sorry  below  above
//   I8  S/10000 T/10000 commit T/20000 get insert(true) transfer modify(true)               written        below  above
//   J1  S/10000? T/10000? T/20000? findset insert(true) transfer modify(true)               written        below  above
//   J2  S/10000? T/10000? findset insert(true) transfer modify(true)                        written        below  below
//
// OUR READING of these cells, not a fact that they prove. BC holds the plain Inserts of a table back and sends them together, as one
//   batch: at the fifth waiting row (RowVersionBulkFlush.al:39-43), at a read of the table or a Modify of one of its rows
//   (RowVersionCommitSend.al:40-44 and 49-53), at a Delete (RowVersionWrites.al:14-15), at an Insert whose result is used
//   (RowVersionSendOrder.al:22-24) and at a Commit (RowVersionCommitSend.al:29-31). When the buffer is older than the target row:
//   1. the target was sent in one batch with a row inserted after it, and it was not modified since: raised, Sorry. The order of the
//      writes alone does not decide: D9, D10, I5, I8 and J1 have a row written after the target, but in a later batch, and are
//      written. D7 and D8 raise although the row after the target is deleted. A Commit does not change it (I1, I3 and I7)
//   2. otherwise, the source row was read before the transaction wrote to the table or locked it: raised, long (I2, and the cells P1 to
//      P5, P7, P8, Q3 and, for the lock, R1 of TestRecordFailedInsertMovedKey.al)
//   3. otherwise: written
//   A buffer that is not older than the target is written (D3, F1, F2, H1).
//   Three cells of TestRecordFailedInsertMovedKey.al have a target that was first sent in one batch with a later row, and they fit too:
//   S2a (the buffer is newer: written), P7 (the target was modified since: raised, long) and S8 (the target was deleted and inserted
//   again, alone in its batch: written).
// Not measured: a Rename, ModifyAll, DeleteAll, Truncate or LockTable between the inserts; more than five rows; rows inserted through a
//   RecordRef or with Insert(true); a buffer that was never read (SystemRowVersion 0); the copy by Record.Copy, a by-value parameter or
//   RecordRef.GetTable; a version from the buffer's own Insert, Modify or Rename; the key kept instead of moved; a second failed
//   Insert; a Modify whose result is used; tables with triggers, subscribers, Blob or AutoIncrement fields or more keys; rows of
//   another company; a target row that was committed before the test; temporary tables.
// BC versions: 27, 28, 29 by CI

table 85724 "REC FailIns Row"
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
}

// The other table of the step `side`.
table 85725 "REC FailIns Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 85726 "REC FailIns Cells"
{
    var
        InsertResult: Text;
        NoErrorTxt: Label 'REC_FAILINS_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of one cell and observes its readings. The last step is the Modify.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    var
        Row: Record "REC FailIns Row";
        NewRow: Record "REC FailIns Row";
        Steps: List of [Text];
        ModifyStep: Text;
        Stored: Text;
        Rows: Text;
        Raised: Boolean;
    begin
        Steps := Sequence.Split(' ');
        ModifyStep := Steps.Get(Steps.Count());
        Steps.RemoveAt(Steps.Count());

        RunSteps(Steps, Row, NewRow);
        Observer.Observe('insert', InsertResult);
        asserterror begin
            RunModify(ModifyStep, NewRow);
            Stored := StoredTarget();
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        Raised := GetLastErrorText() <> NoErrorTxt;
        if Raised then begin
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
        EmptyTables(Steps.Contains('commit'));

        ObserveVersions(Observer, Steps);
        EmptyTables(Steps.Contains('commit'));
    end;

    // The second run of the steps, with new variables: the versions at the point where the first run called Modify.
    local procedure ObserveVersions(var Observer: Codeunit "Probe Observer"; Steps: List of [Text])
    var
        Row: Record "REC FailIns Row";
        NewRow: Record "REC FailIns Row";
        Target: Record "REC FailIns Row";
        Other: Record "REC FailIns Row";
        NewestOther: BigInteger;
    begin
        RunSteps(Steps, Row, NewRow);
        Target.Get('T', 10000);
        Other.FindSet();
        repeat
            if (Other.Grp <> Target.Grp) or (Other."Line No." <> Target."Line No.") then
                if Other.SystemRowVersion > NewestOther then
                    NewestOther := Other.SystemRowVersion;
        until Other.Next() = 0;
        Observer.Observe('buffer version', Compare(NewRow.SystemRowVersion, Target.SystemRowVersion));
        Observer.Observe('newest other row', Compare(NewestOther, Target.SystemRowVersion));
    end;

    local procedure Compare(Version: BigInteger; TargetVersion: BigInteger): Text
    begin
        if Version < TargetVersion then
            exit('below');
        if Version > TargetVersion then
            exit('above');
        exit('equal');
    end;

    local procedure RunSteps(Steps: List of [Text]; var Row: Record "REC FailIns Row"; var NewRow: Record "REC FailIns Row")
    var
        Inserted: Record "REC FailIns Row";
        Side: Record "REC FailIns Side";
        Step: Text;
    begin
        InsertResult := '';
        foreach Step in Steps do
            case true of
                Step = 'side':
                    begin
                        Side.Code := 'SIDE';
                        Side.Insert();
                    end;
                Step = 'commit':
                    Commit();
                Step = 'findset':
                    begin
                        Row.SetRange(Grp, 'S');
                        Row.FindSet();
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'get':
                    begin
                        Row.Get('S', 10000);
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'insert(true)':
                    if NewRow.Insert(true) then
                        InsertResult := 'done'
                    else
                        InsertResult := 'failed';
                Step = 'insert(false)':
                    if NewRow.Insert(false) then
                        InsertResult := 'done'
                    else
                        InsertResult := 'failed';
                Step = 'find':
                    NewRow.Find();
                Step = 'transfer':
                    NewRow.TransferFields(Row, false);
                Step.StartsWith('mod:'), Step.StartsWith('del:'), Step.StartsWith('get:'):
                    RunOtherVariable(CopyStr(Step, 1, 3), CopyStr(Step, 5));
                Step.EndsWith('?'):
                    begin
                        SetRow(Inserted, CopyStr(Step, 1, StrLen(Step) - 1));
                        if not Inserted.Insert() then
                            Error('The row of step %1 exists.', Step);
                    end;
                else begin
                    SetRow(Inserted, Step);
                    Inserted.Insert();
                end;
            end;
    end;

    local procedure RunModify(ModifyStep: Text; var NewRow: Record "REC FailIns Row")
    begin
        case ModifyStep of
            'modify(true)':
                NewRow.Modify(true);
            'modify(false)':
                NewRow.Modify(false);
            else
                Error('The last step of a cell is a Modify, not %1.', ModifyStep);
        end;
    end;

    local procedure RunOtherVariable(Action: Text; RowKey: Text)
    var
        Other: Record "REC FailIns Row";
    begin
        Other.Get(GrpOf(RowKey), LineNoOf(RowKey));
        case Action of
            'mod':
                begin
                    Other.Body := CopyStr('mod ' + RowKey, 1, MaxStrLen(Other.Body));
                    Other.Modify();
                end;
            'del':
                Other.Delete();
        end;
    end;

    local procedure SetRow(var Row: Record "REC FailIns Row"; RowKey: Text)
    begin
        Row.Grp := GrpOf(RowKey);
        Row."Line No." := LineNoOf(RowKey);
        Row.Body := CopyStr(RowKey, 1, MaxStrLen(Row.Body));
    end;

    local procedure GrpOf(RowKey: Text): Code[10]
    begin
        exit(CopyStr(RowKey.Split('/').Get(1), 1, 10));
    end;

    local procedure LineNoOf(RowKey: Text) LineNo: Integer
    begin
        Evaluate(LineNo, RowKey.Split('/').Get(2));
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailIns Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailIns Row";
    begin
        exit(Format(Stored.Count()));
    end;

    local procedure EmptyTables(Committed: Boolean)
    var
        Row: Record "REC FailIns Row";
        Side: Record "REC FailIns Side";
    begin
        Row.DeleteAll();
        Side.DeleteAll();
        if Committed then
            Commit();
    end;
}

codeunit 85727 "REC FailIns A1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_A1_OneSource_TargetLast()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 findset insert(true) transfer modify(true)');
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

codeunit 85728 "REC FailIns A2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_A2_TwoSources_TargetLast()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85729 "REC FailIns A3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_A3_OneSource_OneRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85730 "REC FailIns A4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_A4_TwoSources_OneRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85731 "REC FailIns B1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B1_TwoRowsAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 T/30000 findset insert(true) transfer modify(true)');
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

codeunit 85732 "REC FailIns B2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B2_ThreeRowsAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 T/30000 T/40000 findset insert(true) transfer modify(true)');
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

codeunit 85733 "REC FailIns B3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B3_RowAfter_LowerKeyInGroup()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/5000 findset insert(true) transfer modify(true)');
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

codeunit 85734 "REC FailIns B4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B4_RowBefore_LowerKeyInGroup()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/5000 T/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85735 "REC FailIns B5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B5_RowBefore_HigherKeyInGroup()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/20000 T/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85736 "REC FailIns B6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B6_RowAfter_FirstGroup()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 A/10000 findset insert(true) transfer modify(true)');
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

codeunit 85737 "REC FailIns B7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_B7_RowAfter_LastGroup()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 Z/10000 findset insert(true) transfer modify(true)');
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

codeunit 85738 "REC FailIns C1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_C1_OtherTableAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 side findset insert(true) transfer modify(true)');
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

codeunit 85739 "REC FailIns C2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_C2_RowAfter_ThenOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 side findset insert(true) transfer modify(true)');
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

codeunit 85740 "REC FailIns D1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D1_TargetModified_BeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 mod:T/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85741 "REC FailIns D2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D2_TargetModified_AfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset mod:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85742 "REC FailIns D3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D3_SourceModified_BeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 mod:S/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'mod S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'above');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85743 "REC FailIns D4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D4_SourceModified_AfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset mod:S/10000 insert(true) transfer modify(true)');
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

codeunit 85744 "REC FailIns D5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D5_RowAfterModified_BeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 mod:T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85745 "REC FailIns D6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D6_RowAfterModified_AfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset mod:T/20000 insert(true) transfer modify(true)');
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

codeunit 85746 "REC FailIns D7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D7_RowAfterDeleted_BeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 del:T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85747 "REC FailIns D8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D8_RowAfterDeleted_AfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset del:T/20000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85748 "REC FailIns D9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D9_TargetModified_ThenRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 mod:T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85749 "REC FailIns D10"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_D10_ReadBetween_ThenRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 get:S/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85750 "REC FailIns E1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_E1_RowAfter_InsertFalse_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(false) transfer modify(false)');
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

codeunit 85751 "REC FailIns E2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_E2_RowAfter_InsertFalse_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(false) transfer modify(true)');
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

codeunit 85752 "REC FailIns E3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_E3_RowAfter_InsertTrue_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer modify(false)');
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

codeunit 85753 "REC FailIns E4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_E4_TargetLast_InsertFalse_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 findset insert(false) transfer modify(false)');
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

codeunit 85754 "REC FailIns F1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_F1_TargetFirst_OneSource()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'T/10000 S/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Expect('buffer version', 'above');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85755 "REC FailIns F2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_F2_TargetFirst_TwoSources()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'T/10000 S/10000 S/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'above');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85756 "REC FailIns F3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_F3_TargetBetweenSources()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 S/20000 findset insert(true) transfer modify(true)');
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

codeunit 85757 "REC FailIns G1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_G1_RowAfter_SourceByGet()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 get insert(true) transfer modify(true)');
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

codeunit 85758 "REC FailIns G2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_G2_TargetLast_SourceByGet()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 get insert(true) transfer modify(true)');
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

codeunit 85759 "REC FailIns G3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_G3_SourceByGet_ThenTargetAndRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 get T/10000 T/20000 insert(true) transfer modify(true)');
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

codeunit 85760 "REC FailIns H1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_H1_RowAfter_BufferFind()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) find transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'equal');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85761 "REC FailIns H2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_H2_RowAfter_OtherVariableGet()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) get:T/10000 transfer modify(true)');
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

codeunit 85762 "REC FailIns I1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I1_RowAfter_CommitBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit findset insert(true) transfer modify(true)');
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

codeunit 85763 "REC FailIns I2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I2_TargetLast_CommitBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 commit findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'The changes to the REC FailIns Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Grp=''T'',Line No.=''10000''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '2');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85764 "REC FailIns I3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I3_RowAfter_CommitAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset commit insert(true) transfer modify(true)');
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

codeunit 85765 "REC FailIns I4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I4_TargetLast_CommitAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 findset commit insert(true) transfer modify(true)');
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

codeunit 85766 "REC FailIns I5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I5_CommitBetweenTargetAndRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 commit T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85767 "REC FailIns I6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I6_CommitAfterGet_ThenTargetAndRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 get commit T/10000 T/20000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '1');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85768 "REC FailIns I7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I7_RowAfter_CommitBeforeGet()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit get insert(true) transfer modify(true)');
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

codeunit 85769 "REC FailIns I8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_I8_CommitBetweenTargetAndRowAfter_SourceByGet()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 commit T/20000 get insert(true) transfer modify(true)');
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

codeunit 85770 "REC FailIns J1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_J1_RowAfter_InsertResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000? T/10000? T/20000? findset insert(true) transfer modify(true)');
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

codeunit 85771 "REC FailIns J2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_J2_TargetLast_InsertResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000? T/10000? findset insert(true) transfer modify(true)');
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
