// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 85724 and 85725, helper codeunit 85726, test codeunits 85727 to 85779,
//   85783 to 85797 and 85813 to 85816
// local object: the tests commit (cells I1 to I8, L1 to L3, O3, M12 and M13), and each cell needs a test codeunit of its own (see "One test" below)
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
//   S/10000!          the same as Insert(true)
//   side              inserts a row of another table
//   getside, modside  gets that row; gets it and modifies it
//   mod:X, del:X      another variable gets row X and modifies it (Body 'mod X') or deletes it
//   get:X             another variable gets row X
//   isempty, count    IsEmpty() or Count() of the table by another variable
//   findall           FindSet() and Next() to the end of the table by another variable
//   locktable         LockTable() by another variable, a new one at each step
//   locksource        LockTable() by the variable that reads the source row; lockbuffer: by the variable that is inserted and modified
//   commit            Commit(); deleteall: DeleteAll() of the table by another variable
//   run               `if Codeunit.Run` of a codeunit that inserts S/10000, T/10000 and T/20000; the Commit at its end ends their transaction
//   findset, get      reads S/10000 into Row (SetRange on Grp and FindSet, or Get), then NewRow := Row and NewRow.Grp := 'T'
//   getown            reads S/10000 into NewRow itself by Get, then NewRow.Grp := 'T'; no transfer follows
//   findfirst         as findset, with FindFirst; findset(true): with FindSet(true)
//   findnext          reads S/10000 into Row as the second row of Find('-') and Next, after a row with Grp R; then as findset
//   loadfields        Row.SetLoadFields(Body), before the read; updlock: Row.ReadIsolation := IsolationLevel::UpdLock, before the read
//   fresh             clears NewRow and sets Grp 'T', Line No. 10000 and Body 'fresh': a buffer that was never read. It takes the place of
//                     findset and transfer
//   insert(true)      NewRow.Insert(true), its result used; insert(false) is Insert(false)
//   find              NewRow.Find()
//   transfer          NewRow.TransferFields(Row, false); assign: NewRow.Body := Row.Body
//   modify(true)      NewRow.Modify(true); modify(false) is Modify(false); modify? is Modify(true) with its result used, and the error
//                     'Modify returned false.' when it returns false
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
//   same steps run a second time, up to the transfer, and the versions are read in place of the Modify. A cell with loadfields has
//   no such run.
// One test: each test codeunit has one test, so each cell starts in a transaction of its own under every test isolation. No cell
//   writes before its first step. Every test empties its tables after each of the two runs (the cells with a Commit or run with one more
//   Commit) and before it compares, so a test that passes leaves no row. A step that raises outside the asserterror can leave
//   committed rows in a cell with a Commit. The codeunit isolation of the test runner rolls them back. Without it the next cell fails
//   at its own Inserts and does not give a wrong reading.
//
// READINGS. written = no error, `stored` is the Body of the source row, or 'fresh'. Both errors have the code DB:RecordChanged:
//   "raised, Sorry"   'Sorry, we just updated this page. Reopen it, and try again.'
//   "raised, long"    'The changes to the REC FailIns Row record cannot be saved because some information on the page is not up-to-date.
//                     ...', the text that TestRecordFailedInsertMovedKey.al has
//       sequence                                                                                            Modify         buffer newest other row
//   A1  S/10000 T/10000 findset insert(true) transfer modify(true)                                          written        below  below
//   A2  S/10000 S/20000 T/10000 findset insert(true) transfer modify(true)                                  written        below  below
//   A3  S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                                  raised, Sorry  below  above
//   A4  S/10000 S/20000 T/10000 T/20000 findset insert(true) transfer modify(true)                          raised, Sorry  below  above
//   B1  S/10000 T/10000 T/20000 T/30000 findset insert(true) transfer modify(true)                          raised, Sorry  below  above
//   B2  S/10000 T/10000 T/20000 T/30000 T/40000 findset insert(true) transfer modify(true)                  raised, Sorry  below  above
//   B3  S/10000 T/10000 T/5000 findset insert(true) transfer modify(true)                                   raised, Sorry  below  above
//   B4  S/10000 T/5000 T/10000 findset insert(true) transfer modify(true)                                   written        below  below
//   B5  S/10000 T/20000 T/10000 findset insert(true) transfer modify(true)                                  written        below  below
//   B6  S/10000 T/10000 A/10000 findset insert(true) transfer modify(true)                                  raised, Sorry  below  above
//   B7  S/10000 T/10000 Z/10000 findset insert(true) transfer modify(true)                                  raised, Sorry  below  above
//   C1  S/10000 T/10000 side findset insert(true) transfer modify(true)                                     written        below  below
//   C2  S/10000 T/10000 T/20000 side findset insert(true) transfer modify(true)                             raised, Sorry  below  above
//   D1  S/10000 T/10000 T/20000 mod:T/10000 findset insert(true) transfer modify(true)                      written        below  below
//   D2  S/10000 T/10000 T/20000 findset mod:T/10000 insert(true) transfer modify(true)                      written        below  below
//   D3  S/10000 T/10000 T/20000 mod:S/10000 findset insert(true) transfer modify(true)                      written        above  above
//   D4  S/10000 T/10000 T/20000 findset mod:S/10000 insert(true) transfer modify(true)                      raised, Sorry  below  above
//   D5  S/10000 T/10000 T/20000 mod:T/20000 findset insert(true) transfer modify(true)                      raised, Sorry  below  above
//   D6  S/10000 T/10000 T/20000 findset mod:T/20000 insert(true) transfer modify(true)                      raised, Sorry  below  above
//   D7  S/10000 T/10000 T/20000 del:T/20000 findset insert(true) transfer modify(true)                      raised, Sorry  below  below
//   D8  S/10000 T/10000 T/20000 findset del:T/20000 insert(true) transfer modify(true)                      raised, Sorry  below  below
//   D9  S/10000 T/10000 mod:T/10000 T/20000 findset insert(true) transfer modify(true)                      written        below  above
//   D10 S/10000 T/10000 get:S/10000 T/20000 findset insert(true) transfer modify(true)                      written        below  above
//   E1  S/10000 T/10000 T/20000 findset insert(false) transfer modify(false)                                raised, Sorry  below  above
//   E2  S/10000 T/10000 T/20000 findset insert(false) transfer modify(true)                                 raised, Sorry  below  above
//   E3  S/10000 T/10000 T/20000 findset insert(true) transfer modify(false)                                 raised, Sorry  below  above
//   E4  S/10000 T/10000 findset insert(false) transfer modify(false)                                        written        below  below
//   F1  T/10000 S/10000 findset insert(true) transfer modify(true)                                          written        above  above
//   F2  T/10000 S/10000 S/20000 findset insert(true) transfer modify(true)                                  written        above  above
//   F3  S/10000 T/10000 S/20000 findset insert(true) transfer modify(true)                                  raised, Sorry  below  above
//   G1  S/10000 T/10000 T/20000 get insert(true) transfer modify(true)                                      raised, Sorry  below  above
//   G2  S/10000 T/10000 get insert(true) transfer modify(true)                                              written        below  below
//   G3  S/10000 get T/10000 T/20000 insert(true) transfer modify(true)                                      raised, Sorry  below  above
//   H1  S/10000 T/10000 T/20000 findset insert(true) find transfer modify(true)                             written        equal  above
//   H2  S/10000 T/10000 T/20000 findset insert(true) get:T/10000 transfer modify(true)                      raised, Sorry  below  above
//   I1  S/10000 T/10000 T/20000 commit findset insert(true) transfer modify(true)                           raised, Sorry  below  above
//   I2  S/10000 T/10000 commit findset insert(true) transfer modify(true)                                   raised, long   below  below
//   I3  S/10000 T/10000 T/20000 findset commit insert(true) transfer modify(true)                           raised, Sorry  below  above
//   I4  S/10000 T/10000 findset commit insert(true) transfer modify(true)                                   written        below  below
//   I5  S/10000 T/10000 commit T/20000 findset insert(true) transfer modify(true)                           written        below  above
//   I6  S/10000 get commit T/10000 T/20000 insert(true) transfer modify(true)                               raised, Sorry  below  above
//   I7  S/10000 T/10000 T/20000 commit get insert(true) transfer modify(true)                               raised, Sorry  below  above
//   I8  S/10000 T/10000 commit T/20000 get insert(true) transfer modify(true)                               written        below  above
//   J1  S/10000? T/10000? T/20000? findset insert(true) transfer modify(true)                               written        below  above
//   J2  S/10000? T/10000? findset insert(true) transfer modify(true)                                        written        below  below
//   K1  S/10000 S/20000 S/30000 S/40000 T/10000 T/20000 findset insert(true) transfer modify(true)          written        below  above
//   K2  S/10000 S/20000 S/30000 T/10000 T/20000 findset insert(true) transfer modify(true)                  raised, Sorry  below  above
//   K3  S/10000 S/20000 S/30000 S/40000 S/50000 T/10000 T/20000 findset insert(true) transfer modify(true)  raised, Sorry  below  above
//   K4  S/10000 S/20000 S/30000 S/40000 S/50000 T/10000 findset insert(true) transfer modify(true)          written        below  below
//   M1  S/10000 T/10000 isempty T/20000 findset insert(true) transfer modify(true)                          written        below  above
//   M2  S/10000 T/10000 count T/20000 findset insert(true) transfer modify(true)                            written        below  above
//   M3  S/10000 T/10000 findall T/20000 findset insert(true) transfer modify(true)                          written        below  above
//   M4  S/10000 T/10000 locktable T/20000 findset insert(true) transfer modify(true)                        written        below  above
//   M5  S/10000 T/10000 side T/20000 findset insert(true) transfer modify(true)                             raised, Sorry  below  above
//   M6  side S/10000 T/10000 getside T/20000 findset insert(true) transfer modify(true)                     raised, Sorry  below  above
//   M7  side S/10000 T/10000 modside T/20000 findset insert(true) transfer modify(true)                     raised, Sorry  below  above
//   M8  S/10000 S/20000 T/10000 mod:S/20000 T/20000 findset insert(true) transfer modify(true)              written        below  above
//   M9  S/10000 S/20000 T/10000 del:S/20000 T/20000 findset insert(true) transfer modify(true)              written        below  above
//   N1  S/10000 T/10000? T/20000 findset insert(true) transfer modify(true)                                 written        below  above
//   N2  S/10000 T/10000 T/20000? findset insert(true) transfer modify(true)                                 written        below  above
//   N3  S/10000? T/10000 T/20000 findset insert(true) transfer modify(true)                                 raised, Sorry  below  above
//   L1  S/10000 T/10000 T/20000 commit A/10000 findset insert(true) transfer modify(true)                   raised, Sorry  below  above
//   L2  S/10000 T/10000 commit A/10000 findset insert(true) transfer modify(true)                           written        below  above
//   L3  S/10000 T/10000 T/20000 commit A/10000 commit findset insert(true) transfer modify(true)            raised, Sorry  below  above
//   O1  S/10000 T/10000 T/20000 fresh insert(true) modify(true)                                             written        below  above
//   O2  S/10000 T/10000 fresh insert(true) modify(true)                                                     written        below  below
//   O3  S/10000 T/10000 T/20000 commit fresh insert(true) modify(true)                                      written        below  above
//   O4  S/10000 T/10000 T/20000 fresh insert(false) modify(false)                                           written        below  above
//   M10 locktable S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                        written        below  above
//   M11 S/10000 T/10000 T/20000 locktable findset insert(true) transfer modify(true)                        written        below  above
//   M12 S/10000 T/10000 locktable T/20000 commit findset insert(true) transfer modify(true)                 raised, Sorry  below  above
//   M13 S/10000 T/10000 T/20000 commit locktable findset insert(true) transfer modify(true)                 written        below  above
//
// OUR READING of these cells, not a fact that they prove. BC holds the plain Inserts of a table back and sends them together, as one
//   batch: at the fifth waiting row (RowVersionBulkFlush.al:39-43), at a read of the table or a Modify of one of its rows
//   (RowVersionCommitSend.al:40-44 and 49-53), at a Delete (RowVersionWrites.al:14-15), at an Insert whose result is used
//   (RowVersionSendOrder.al:22-24) and at a Commit (RowVersionCommitSend.al:29-31). A buffer that is not older than the target row is
//   written (D3, F1, F2, H1), and so is a buffer that was never read and has no version (O1 to O4). When the buffer is older,
//   the first step that applies decides:
//   0. the transaction holds a LockTable of the table at the Modify: written (M4, M10, M11, M13; M14, M16 and M18 to
//      M20 of FailedInsertTargetNotLastLock.al). A Commit ends this (M12, and M15 and M17 of that file). The LockTable
//      does not split a batch: M12 raises although it is between the target and the row after it, and RowVersionBulkFlush.al:23 has
//      that a LockTable sends nothing. A write before the read does not do what the lock does: A3 is raised and M11 is written
//   1. the target was sent in one batch with a row inserted after it, and it was not modified since: raised, Sorry. The order of the
//      writes alone does not decide: D9, D10, I5, I8 and J1 have a row written after the target, but in a later batch, and are
//      written. D7 and D8 raise although the row after the target is deleted. A Commit does not change it (I1, I3, I7, L1 and L3)
//   2. the source row was read before the transaction wrote to the table: raised, long (I2, and the cells P1 to P5, P7, P8 and Q3 of
//      TestRecordFailedInsertMovedKey.al)
//   3. otherwise: written
//   What splits a batch, with the target and the row after it on two sides:
//   K1 to K4   the fifth waiting row: the target is the last row of the first batch (K1), its fourth (K2), or in the second (K3, K4)
//   M1 to M3   a read of the table between the two rows; M8 and M9: a Modify or Delete of another row
//   N1, N2     an Insert with its result used, for the target or the row after it. N3, for the source row, leaves the two together
//   M5 to M7   an Insert, a read or a Modify of another table does not split it
//   In the cells of this file the LockTable is before the read of the source row, and so also before the Modify: they alone do not tell
//   which of the two counts, M14 to M16 do. RECStaleMxOps.Codeunit.al (lk_ki, datatypes/record/modify) has a LockTable after the buffer got its version, without a
//   failed Insert, and is written. R1 and R1b of TestRecordFailedInsertMovedKey.al, a LockTable and then a Get, fit step 0 too.
//   Three cells of that file have a target that was first sent in one batch with a later row, and they fit: S2a (the buffer is newer:
//   written), P7 (the target was modified since: raised, long) and S8 (the target was deleted and inserted again, alone in its batch:
//   written).
//
// Not measured in this file (FailedInsertTargetNotLastLock.al and FailedInsertTargetNotLastShapes.al have some of it): a Rename,
//   ModifyAll, DeleteAll or Truncate between the inserts; more than seven rows; rows inserted through a RecordRef or with Insert(true);
//   for a target sent with a later row: a lock by ReadIsolation or FindSet(true), a LockTable through a RecordRef, a
//   LockTable of another table; the copy by Record.Copy, a by-value parameter or RecordRef.GetTable; a version from the buffer's own
//   Insert, Modify or Rename; the key kept instead of moved; a second failed Insert; a Modify whose result is used; tables with triggers,
//   subscribers, Blob or AutoIncrement fields or more keys; rows of another company; a target row that was committed before the test;
//   temporary tables.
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

// The other table of the steps `side`, `getside` and `modside`.
table 85725 "REC FailIns Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Body; Text[30]) { }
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
        EmptyTables(Steps.Contains('commit') or Steps.Contains('run'));

        // A read of SystemRowVersion from a buffer that did not load it reads the row again, which raises for a moved key.
        if Steps.Contains('loadfields') then
            exit;
        ObserveVersions(Observer, Steps);
        EmptyTables(Steps.Contains('commit') or Steps.Contains('run'));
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
                Step = 'getside':
                    Side.Get('SIDE');
                Step = 'modside':
                    begin
                        Side.Get('SIDE');
                        Side.Body := 'mod';
                        Side.Modify();
                    end;
                Step = 'commit':
                    Commit();
                Step = 'run':
                    if not Codeunit.Run(Codeunit::"REC FailIns Run") then
                        Error('The codeunit of step run failed: %1', GetLastErrorText());
                Step in ['isempty', 'count', 'findall', 'locktable', 'deleteall']:
                    RunTableStep(Step);
                Step = 'locksource':
                    Row.LockTable();
                Step = 'lockbuffer':
                    NewRow.LockTable();
                Step = 'loadfields':
                    Row.SetLoadFields(Body);
                Step = 'updlock':
                    Row.ReadIsolation := IsolationLevel::UpdLock;
                Step = 'findset':
                    begin
                        Row.SetRange(Grp, 'S');
                        Row.FindSet();
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'findset(true)':
                    begin
                        Row.SetRange(Grp, 'S');
                        Row.FindSet(true);
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'findfirst':
                    begin
                        Row.SetRange(Grp, 'S');
                        Row.FindFirst();
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'findnext':
                    begin
                        Row.SetFilter(Grp, 'R|S');
                        Row.Find('-');
                        Row.Next();
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'get':
                    begin
                        Row.Get('S', 10000);
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step = 'getown':
                    begin
                        NewRow.Get('S', 10000);
                        NewRow.Grp := 'T';
                    end;
                Step = 'fresh':
                    begin
                        Clear(NewRow);
                        SetRow(NewRow, 'T/10000');
                        NewRow.Body := 'fresh';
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
                Step = 'assign':
                    NewRow.Body := Row.Body;
                Step.StartsWith('mod:'), Step.StartsWith('del:'), Step.StartsWith('get:'):
                    RunOtherVariable(CopyStr(Step, 1, 3), CopyStr(Step, 5));
                Step.EndsWith('?'):
                    begin
                        SetRow(Inserted, CopyStr(Step, 1, StrLen(Step) - 1));
                        if not Inserted.Insert() then
                            Error('The row of step %1 exists.', Step);
                    end;
                Step.EndsWith('!'):
                    begin
                        SetRow(Inserted, CopyStr(Step, 1, StrLen(Step) - 1));
                        Inserted.Insert(true);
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
            'modify?':
                if not NewRow.Modify(true) then
                    Error('Modify returned false.');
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

    // The steps of another variable on the whole table.
    local procedure RunTableStep(Step: Text)
    var
        Other: Record "REC FailIns Row";
    begin
        case Step of
            'isempty':
                if Other.IsEmpty() then
                    Error('The table is empty at step %1.', Step);
            'count':
                if Other.Count() = 0 then
                    Error('The table is empty at step %1.', Step);
            'findall':
                begin
                    Other.FindSet();
                    repeat
                    until Other.Next() = 0;
                end;
            'locktable':
                Other.LockTable();
            'deleteall':
                Other.DeleteAll();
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

codeunit 85772 "REC FailIns K1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_K1_TargetFifthRow_OneRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 S/40000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '6');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85773 "REC FailIns K2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_K2_TargetFourthRow_OneRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85774 "REC FailIns K3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_K3_TargetSixthRow_OneRowAfter()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 S/40000 S/50000 T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85775 "REC FailIns K4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_K4_TargetSixthRow_TargetLast()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 S/30000 S/40000 S/50000 T/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '6');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85776 "REC FailIns M1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M1_IsEmptyBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 isempty T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85777 "REC FailIns M2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M2_CountBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 count T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85778 "REC FailIns M3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M3_FindSetBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 findall T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85779 "REC FailIns M4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M4_LockTableBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 locktable T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85783 "REC FailIns M5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M5_OtherTableInsertBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 side T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85784 "REC FailIns M6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M6_OtherTableReadBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'side S/10000 T/10000 getside T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85785 "REC FailIns M7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M7_OtherTableModifyBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'side S/10000 T/10000 modside T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85786 "REC FailIns M8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M8_OtherRowModifiedBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 mod:S/20000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '4');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85787 "REC FailIns M9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M9_OtherRowDeletedBetween()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 del:S/20000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85788 "REC FailIns N1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_N1_TargetInsertResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000? T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85789 "REC FailIns N2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_N2_RowAfterInsertResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000? findset insert(true) transfer modify(true)');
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

codeunit 85790 "REC FailIns N3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_N3_SourceInsertResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000? T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85791 "REC FailIns L1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_L1_RowAfter_Commit_ThenTableWritten()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit A/10000 findset insert(true) transfer modify(true)');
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

codeunit 85792 "REC FailIns L2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_L2_TargetLast_Commit_ThenTableWritten()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 commit A/10000 findset insert(true) transfer modify(true)');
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

codeunit 85793 "REC FailIns L3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_L3_RowAfter_TwoCommits()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit A/10000 commit findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '4');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85794 "REC FailIns O1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_O1_RowAfter_NeverReadBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 fresh insert(true) modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'fresh');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85795 "REC FailIns O2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_O2_TargetLast_NeverReadBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 fresh insert(true) modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'fresh');
        Observer.Expect('rows', '2');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 85796 "REC FailIns O3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_O3_RowAfter_Commit_NeverReadBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit fresh insert(true) modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'fresh');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85797 "REC FailIns O4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_O4_RowAfter_NeverReadBuffer_InsertFalse_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 fresh insert(false) modify(false)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'fresh');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 85813 "REC FailIns M10"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M10_LockTableFirst()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'locktable S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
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

codeunit 85814 "REC FailIns M11"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M11_LockTableAfterInserts()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 locktable findset insert(true) transfer modify(true)');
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

codeunit 85815 "REC FailIns M12"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M12_LockTableBetween_Commit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 locktable T/20000 commit findset insert(true) transfer modify(true)');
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

codeunit 85816 "REC FailIns M13"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_M13_RowAfter_Commit_ThenLockTable()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailIns Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit locktable findset insert(true) transfer modify(true)');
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
