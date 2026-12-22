// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-bulk-inserts
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 59260, 59261, 59263 and 59264, table extension 59260, helper codeunits
//   59263 to 59265, test codeunits 59260 to 59262
// local object: the cells need tables that nothing else reads or writes, because any access may send waiting rows, and triggers that write
// Probe (AL Runner issue 10598): the shapes around a failed Insert, and around a stale buffer with a LockTable in another company, that corpus pull requests
//   2275, 2285, 2293 and 2313 to 2316 do not have.
//
// FailedInsert cells. A buffer takes the source row S/10000, its key is moved to the row T/10000, which exists, its guarded Insert fails, and it is modified
//   without a Find. When T/10000 was sent in one insert batch with the later row T/20000 and was not modified since, the Modify raises
//   DB:RecordChanged; otherwise it writes (the cells and the reading are in FailedInsertTargetNotLast.al, on master since corpus pull request 2275). A cell is a sequence of steps:
//   S/10000           inserts that row, Body 'S/10000', as the statement Insert(), all by one variable; S/10000?: its result used, by another variable
//   refrow:X, idrow:X   inserts row X through a RecordRef, or with Insert(false, true) and a new SystemId
//   src:X             reads S/10000 into Row: findset (SetRange on Grp), get, descending (Ascending(false)), marked (MarkedOnly); next: Row.Next()
//   via:X             the buffer takes Row, and its Grp is set to 'T': assign (:=), twice (:= two times), chain (:= to another variable, and := from that),
//                     copy (Record.Copy), byvalue (the buffer is a parameter that got Row by value), ref (RecordRef.GetTable and SetTable), refbuffer (the
//                     RecordRef of GetTable is the buffer); own: := and the key is kept
//   findset           src:findset and via:assign
//   key:X             sets the key of the buffer; insert(true): Insert(true), its result used; transfer: TransferFields(Row, false); modify(true)
//   By variables of their own: readall (FindSet and Next to the end), mod:X (Modify of row X), modsame:X (Modify without a change), modifyall:X
//   (ModifyAll of Body over row X, or over both T rows), modifyallsame:X (with the value the row has), rename:X:Y, guarded:X (a guarded
//   Insert of row X, which exists), side (Insert into another table), lockside (LockTable of it), locktable, commit, rollback (an error under
//   asserterror); in the other company: otherread, otherrow (an Insert), lockother and reflockother (LockTable, by a RecordRef).
//   reflockside: lockside by a RecordRef.
//   Readings: insert, modify|text and modify|code ('none' when it returned), stored (the Body of the row with the key of the buffer) and rows, read inside
//   the asserterror when the Modify returned and after its rollback when it raised.
//   The E cells have the steps S/10000 T/10000 T/20000 findset insert(true) modify(true) on tables where a trigger writes: a trigger of a table
//   extension (ext: OnBeforeInsert, OnBeforeModify) or a subscriber (sub: OnBeforeInsertEvent, OnBeforeModifyEvent). It inserts into another table
//   (side), modifies T/20000 (row) or T/10000 (target). `side rows` is read after the Insert.
//   The ET cells take two tests: the first one commits the rows and keeps the buffer, the second one inserts and modifies.
//   Exception, on purpose: the b test of an ET cell reads what its a test left (the committed rows and the buffer kept in the helper codeunit),
//   because the cell asks what a buffer from an earlier test does. Run alone, a b test fails on the reading `kept`, before its claim. Run the
//   whole codeunit.
// StaleLock cells. A variable holds row 1, from its own Insert, its own Modify, a Get in the open transaction or a Get of the committed row; inother: from
//   its own Insert, in the other company. Another variable
//   modifies the row; Commit; the steps; then a write through the first variable, under asserterror. Steps as above; lock is LockTable of the table.
// One transaction per cell: each cell empties the tables and commits before its first step, and again at its end. That is why there is no
//   Initialize(): ObserveCell (and PrepareCell) do its work first, on purpose. The controls C1 to C4, Q2 and E0
//   repeat measured shapes and show that this start changes nothing.
// Names: <Shape>_<cell>_<steps>. The cell code ties a test to its row in the tables below, and each test's CLAIM line states the outcome (raises
//   or writes), so the names stay those of the cited run.
//
// MEASURED in the CI of corpus pull request 2325, the same on 27.5, 28.5 and 29.0: every cell, in run 49779614925 (head 475f374f). Five readings of the first
//   run were not as predicted and were corrected: a ModifyAll of the target is no change of it (M1, M3, M4 raise), and an access of the table in another
//   company sends the waiting rows of this company (O1, O2 write). That run passed with them, and with F4 to F6 and P1 to P3 as predicted.
// FailedInsert cells (89):
//   C2   S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                               raised
//   C3   S/10000 T/10000 readall T/20000 findset insert(true) transfer modify(true)                       written
//   C4   S/10000 T/10000 T/20000 commit findset insert(true) transfer modify(true)                        raised
//   FB1  S/10000 T/10000 T/20000 src:findset via:twice insert(true) transfer modify(true)                 raised
//   FB2  S/10000 T/10000 T/20000 src:findset via:chain insert(true) transfer modify(true)                 raised
//   FB3  S/10000 T/10000 T/20000 src:findset via:copy insert(true) transfer modify(true)                  raised
//   FB4  S/10000 T/10000 T/20000 src:findset via:byvalue insert(true) transfer modify(true)               raised
//   FB5  S/10000 T/10000 T/20000 src:findset via:ref insert(true) transfer modify(true)                   raised
//   FB6  S/10000 T/10000 T/20000 src:findset via:refbuffer insert(true) transfer modify(true)             raised
//   GB1  S/10000 T/10000 T/20000 src:get via:twice insert(true) transfer modify(true)                     raised
//   GB2  S/10000 T/10000 T/20000 src:get via:chain insert(true) transfer modify(true)                     raised
//   GB3  S/10000 T/10000 T/20000 src:get via:copy insert(true) transfer modify(true)                      raised
//   GB4  S/10000 T/10000 T/20000 src:get via:byvalue insert(true) transfer modify(true)                   raised
//   GB5  S/10000 T/10000 T/20000 src:get via:ref insert(true) transfer modify(true)                       raised
//   GB6  S/10000 T/10000 T/20000 src:get via:refbuffer insert(true) transfer modify(true)                 raised
//   FB1t S/10000 T/10000 src:findset via:twice insert(true) transfer modify(true)                         written
//   FB2t S/10000 T/10000 src:findset via:chain insert(true) transfer modify(true)                         written
//   FB3t S/10000 T/10000 src:findset via:copy insert(true) transfer modify(true)                          written
//   FB4t S/10000 T/10000 src:findset via:byvalue insert(true) transfer modify(true)                       written
//   FB5t S/10000 T/10000 src:findset via:ref insert(true) transfer modify(true)                           written
//   FB6t S/10000 T/10000 src:findset via:refbuffer insert(true) transfer modify(true)                     written
//   S1   S/10000 S/20000 T/10000 T/20000 src:findset via:assign key:T/10000 insert(true) transfer modify(true) raised
//   S1n  S/10000 S/20000 T/10000 T/20000 src:findset src:next via:assign key:T/10000 insert(true) transfer modify(true) raised
//   S2   S/10000 S/20000 T/10000 T/20000 src:descending via:assign key:T/10000 insert(true) transfer modify(true) raised
//   S2n  S/10000 S/20000 T/10000 T/20000 src:descending src:next via:assign key:T/10000 insert(true) transfer modify(true) raised
//   S3   S/10000 S/20000 T/10000 T/20000 src:marked via:assign key:T/10000 insert(true) transfer modify(true) raised
//   S3n  S/10000 S/20000 T/10000 T/20000 src:marked src:next via:assign key:T/10000 insert(true) transfer modify(true) raised
//   M1   S/10000 T/10000 T/20000 findset modifyall:T/10000 insert(true) transfer modify(true)             raised
//   M2   S/10000 T/10000 T/20000 findset modifyall:T/20000 insert(true) transfer modify(true)             raised
//   M3   S/10000 T/10000 T/20000 findset modifyall:T insert(true) transfer modify(true)                   raised
//   M4   S/10000 T/10000 T/20000 findset modifyallsame:T/10000 insert(true) transfer modify(true)         raised
//   M5   S/10000 T/10000 T/20000 findset rename:T/20000:T/25000 insert(true) transfer modify(true)        raised
//   M6   S/10000 T/10000 T/20000 findset modsame:T/10000 insert(true) transfer modify(true)               raised
//   M7   S/10000 T/10000 T/20000 findset modsame:T/20000 insert(true) transfer modify(true)               raised
//   M8   S/10000 T/11000 T/20000 findset rename:T/11000:T/10000 insert(true) transfer modify(true)        written
//   M9   S/10000 T/10000 T/20000 findset rename:S/10000:S/15000 insert(true) transfer modify(true)        raised
//   X1   S/10000 T/10000 T/20000 findset insert(true) insert(true) transfer modify(true)                  raised
//   X2   S/10000 T/10000 T/20000 findset insert(true) findset insert(true) transfer modify(true)          raised
//   X3   S/10000 T/10000 T/20000 findset insert(true) key:T/20000 insert(true) transfer modify(true)      written
//   X4   S/10000 T/10000 T/20000 findset key:T/20000 insert(true) key:T/10000 insert(true) transfer modify(true) raised
//   X5   S/10000 T/10000 T/20000 findset insert(true) guarded:T/20000 transfer modify(true)               raised
//   X6   S/10000 T/10000 T/20000 findset insert(true) guarded:T/10000 transfer modify(true)               raised
//   Y1   S/10000 T/10000 T/20000 findset insert(true) transfer key:T/20000 modify(true)                   written
//   Y2   S/10000 T/10000 T/20000 T/30000 findset insert(true) transfer key:T/20000 modify(true)           raised
//   Y3   S/10000 T/10000 T/20000 findset insert(true) transfer key:S/10000 modify(true)                   written
//   Y4   S/10000 T/10000 T/20000 findset key:T/20000 insert(true) transfer key:T/10000 modify(true)       raised
//   Y5   S/10000 T/10000 T/20000 src:findset via:own insert(true) transfer modify(true)                   written
//   Z1   S/10000 T/10000 T/20000 findset insert(true) side transfer modify(true)                          raised
//   Z2   S/10000 T/10000 T/20000 findset insert(true) commit transfer modify(true)                        raised
//   Z3   S/10000 T/10000 T/20000 findset insert(true) side commit transfer modify(true)                   raised
//   Z4   S/10000 T/10000 T/20000 findset insert(true) locktable commit transfer modify(true)              raised
//   Z5   S/10000 T/10000 T/20000 findset insert(true) lockside transfer modify(true)                      raised
//   Z6   S/10000 T/10000 T/20000 findset insert(true) lockother transfer modify(true)                     raised
//   Z7   S/10000 T/10000 T/20000 findset insert(true) otherrow transfer modify(true)                      raised
//   Z8   S/10000 T/10000 T/20000 findset insert(true) A/10000 transfer modify(true)                       raised
//   Z5b  S/10000 T/10000 T/20000 lockside findset insert(true) transfer modify(true)                      raised
//   Z6b  S/10000 T/10000 T/20000 lockother findset insert(true) transfer modify(true)                     raised
//   Z6r  S/10000 T/10000 T/20000 reflockother findset insert(true) transfer modify(true)                  raised
//   O1   S/10000 T/10000 otherread T/20000 findset insert(true) transfer modify(true)                     written
//   O2   S/10000 T/10000 otherrow T/20000 findset insert(true) transfer modify(true)                      written
//   RB1  S/10000 T/10000 T/20000 findset commit side rollback insert(true) transfer modify(true)          raised
//   RB2  S/10000 T/10000 T/20000 findset commit rollback insert(true) transfer modify(true)               raised
//   RB3  S/10000 T/10000 T/20000 findset commit mod:T/20000 rollback insert(true) transfer modify(true)   raised
//   RB4  S/10000 T/10000 T/20000 findset commit mod:T/10000 rollback insert(true) transfer modify(true)   raised
//   I1   refrow:S/10000 refrow:T/10000 refrow:T/20000 findset insert(true) transfer modify(true)          raised
//   I2   S/10000 T/10000 refrow:T/20000 findset insert(true) transfer modify(true)                        raised
//   I3   idrow:S/10000 idrow:T/10000 idrow:T/20000 findset insert(true) transfer modify(true)             raised
//   I4   S/10000 T/10000 idrow:T/20000 findset insert(true) transfer modify(true)                         raised
//   V1   S/10000 T/10000 readall mod:T/10000 T/20000? findset insert(true) transfer modify(true)          written
//   V2   S/10000 T/10000 readall mod:S/10000 T/20000? findset insert(true) transfer modify(true)          written
//   V3   S/10000 readall mod:S/10000 T/10000? findset insert(true) transfer modify(true)                  written
//   V4   S/10000 readall mod:S/10000 T/10000? T/20000 findset insert(true) transfer modify(true)          written
//   V5   S/10000 readall mod:S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)           raised
//   V6   S/10000 A/10000 readall mod:A/10000 T/10000 T/20000 findset insert(true) transfer modify(true)   raised
//   E0   table extension and subscriber: nothing writes (control)                                         raised
//   E1   table extension and subscriber: ext insert side                                                  raised
//   E2   table extension and subscriber: ext insert row                                                   raised
//   E3   table extension and subscriber: ext insert target                                                written
//   E4   table extension and subscriber: ext modify side                                                  raised
//   E5   table extension and subscriber: ext modify row                                                   raised
//   E6   table extension and subscriber: ext modify target                                                written
//   E7   table extension and subscriber: sub insert side                                                  raised
//   E8   table extension and subscriber: sub insert row                                                   raised
//   E9   table extension and subscriber: sub insert target                                                written
//   E10  table extension and subscriber: sub modify side                                                  raised
//   E11  table extension and subscriber: sub modify row                                                   raised
//   E12  table extension and subscriber: sub modify target                                                written
//   ET1  S/10000 T/10000 T/20000 findset commit | insert(true) transfer modify(true)                      raised
//   ET2  S/10000 T/10000 findset commit | insert(true) transfer modify(true)                              written
// StaleLock cells (58), the buffer, the steps and the write:
//   C1   insert: no step; modify                                                                          raised
//   C2   insert: lock; modify                                                                             written
//   Q2   insert: lockother; modify                                                                        raised
//   K1   insert: commit lockother; modify                                                                 raised
//   K2   insert: side commit lockother; modify                                                            raised
//   K3   insert: side commit side commit lockother; modify                                                raised
//   K3n  insert: side commit side commit; modify                                                          raised
//   K3w  insert: side commit side commit lock; modify                                                     written
//   R1   insert: lockother find; modify                                                                   raised
//   R2   insert: lockother count; modify                                                                  raised
//   R3   insert: lockother isempty; modify                                                                raised
//   R4   insert: lockother getnone; modify                                                                raised
//   R5   insert: lockother getrow2; modify                                                                raised
//   R6   insert: lockother getside; modify                                                                raised
//   R7   insert: lockother findfirst; modify                                                              raised
//   W1   insert: lockother get; modifytrue                                                                raised
//   W2   insert: lockother get; delete                                                                    raised
//   W3   insert: lockother get; deletetrue                                                                raised
//   W4   insert: lockother side; modifytrue                                                               raised
//   W5   insert: lockother side; delete                                                                   raised
//   W6   insert: lockother side; deletetrue                                                               raised
//   W7   insert: lockother lockside; modifytrue                                                           raised
//   W8   insert: lockother lockside; delete                                                               raised
//   W9   insert: lockother lockside; deletetrue                                                           raised
//   W10  insert: lockother; deletetrue                                                                    raised
//   W11  insert: lock; deletetrue                                                                         written
//   O1   insert: get lockother; modify                                                                    raised
//   O2   insert: count lockother; modify                                                                  raised
//   O3   insert: side lockother; modify                                                                   raised
//   O4   insert: lockside lockother; modify                                                               raised
//   O5   insert: insertrow3 lockother; modify                                                             written
//   O6   insert: modifyrow2 lockother; modify                                                             written
//   O7   insert: lock lockother; modify                                                                   written
//   O8   insert: lockother lock; modify                                                                   written
//   F1   insert: reflockother; modify                                                                     raised
//   F2   insert: lockside reflockother; modify                                                            raised
//   F3   insert: reflockother get; modify                                                                 raised
//   X1   insert: otherinsert; modify                                                                      raised
//   X2   insert: otherinsert othermodify; modify                                                          raised
//   X3   insert: lockother otherinsert; modify                                                            raised
//   X4   insert: otherread; modify                                                                        raised
//   X5   insert: otherinsert commit; modify                                                               raised
//   M1   modify: no step; modify                                                                          raised
//   M2   modify: lock; modify                                                                             written
//   M3   modify: lockother; modify                                                                        raised
//   M4   modify: lockother get; modify                                                                    raised
//   G1   get: no step; modify                                                                             raised
//   G2   get: lock; modify                                                                                written
//   G3   get: lockother; modify                                                                           raised
//   G4   get: lockother get; modify                                                                       raised
//   F4   insert: lockother reflockside; modify                                                            raised
//   F5   insert: reflockside lockother; modify                                                            raised
//   F6   insert: reflockside reflockother; modify                                                         raised
//   P1   inother: no step; modify                                                                         raised
//   P2   inother: lock; modify                                                                            raised
//   P3   inother: lockother; modify                                                                       written
//   H1   getcommitted: lockother; modify                                                                  raised
//   H2   getcommitted: lock; modify                                                                       raised
// Near Y71FailedInsertModify.al: Z2, M1 to M4 and X1 take the steps of FailedInsert_ThenModify_CommitBetween, FailedInsert_ThenModify_AfterModifyAll
//   and FailedInsertTwice_ThenModify with a row after the target (T/20000), so they are new cells, not repeats. The controls are C1 to C4, Q2 and E0.
// Not measured: the database triggers of GlobalTriggerManagement (FailedInsertDatabaseTriggers.al, corpus pull request 2334, not merged yet); more than
//   one of these shapes together; a temporary table; a trigger that commits; a Rename through a stale buffer.
// BC versions: 27, 28, 29 by CI

table 59260 "REC FailEd Row"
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

// Its table extension and the subscribers of codeunit 59263 write what Act says.
table 59261 "REC FailEd Event Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
        field(4; Act; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }
}

table 59263 "REC FailEd Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
        field(2; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 59264 "REC FailEd Stale Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Body; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 59260 "REC FailEd Event Row Ext" extends "REC FailEd Event Row"
{
    trigger OnBeforeInsert()
    var
        Writes: Codeunit "REC FailEd Writes";
    begin
        Writes.EventRow('ext insert', Act);
    end;

    trigger OnBeforeModify()
    var
        Writes: Codeunit "REC FailEd Writes";
    begin
        Writes.EventRow('ext modify', Act);
    end;
}

// What a trigger or subscriber writes: a row of another table, the row T/20000 or the row T/10000. Those rows have no Act.
codeunit 59263 "REC FailEd Writes"
{
    procedure EventRow(Place: Text; Act: Text)
    var
        Other: Record "REC FailEd Event Row";
    begin
        if not Act.StartsWith(Place) then
            exit;
        if Act.EndsWith('side') then begin
            WriteSide();
            exit;
        end;
        Other.Get('T', LineNoOf(Act));
        Other.Body := 'changed by trigger';
        Other.Modify();
    end;

    local procedure LineNoOf(Act: Text): Integer
    begin
        if Act.EndsWith('target') then
            exit(10000);
        exit(20000);
    end;

    local procedure WriteSide()
    var
        Side: Record "REC FailEd Side";
    begin
        Side.Insert();
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FailEd Event Row", OnBeforeInsertEvent, '', false, false)]
    local procedure BeforeInsert(var Rec: Record "REC FailEd Event Row"; RunTrigger: Boolean)
    begin
        EventRow('sub insert', Rec.Act);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FailEd Event Row", OnBeforeModifyEvent, '', false, false)]
    local procedure BeforeModify(var Rec: Record "REC FailEd Event Row"; var xRec: Record "REC FailEd Event Row"; RunTrigger: Boolean)
    begin
        EventRow('sub modify', Rec.Act);
    end;
}

codeunit 59264 "REC FailEd Cells"
{
    var
        Source: Record "REC FailEd Row";
        Kept: Record "REC FailEd Row";
        RefBuffer: RecordRef;
        InsertResult: Text;
        BufferIsRef: Boolean;
        NoErrorTxt: Label 'REC_FAILED_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of one cell in a transaction of its own and observes its readings. The last step is modify(true).</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    var
        Buffer: Record "REC FailEd Row";
    begin
        EmptyTables();
        RunFrom(Observer, Sequence.Split(' '), 1, Buffer);
        EmptyTables();
    end;

    /// <summary>The steps up to the failed Insert, in the first of two tests. The buffer stays in this codeunit.</summary>
    procedure PrepareCell(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    begin
        EmptyTables();
        Clear(Kept);
        RunFrom(Observer, Sequence.Split(' '), 1, Kept);
        Observer.Observe('rows', RowCount());
    end;

    /// <summary>The steps from the failed Insert on, in the second test.</summary>
    procedure FinishCell(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    begin
        Observer.Observe('kept', Kept.Grp + '/' + Format(Kept."Line No.", 0, 9));
        RunFrom(Observer, Sequence.Split(' '), 1, Kept);
        EmptyTables();
    end;

    local procedure RunFrom(var Observer: Codeunit "Probe Observer"; Steps: List of [Text]; First: Integer; var Buffer: Record "REC FailEd Row")
    var
        Inserted: Record "REC FailEd Row";
        Step: Text;
        Index: Integer;
    begin
        for Index := First to Steps.Count() do begin
            Step := Steps.Get(Index);
            case true of
                Step = 'via:byvalue':
                    begin
                        RunByValue(Observer, Steps, Index + 1, Source);
                        exit;
                    end;
                Step = 'findset':
                    begin
                        ReadSource('findset');
                        TakeSource('assign', Buffer);
                    end;
                Step.StartsWith('src:'):
                    ReadSource(CopyStr(Step, 5));
                Step.StartsWith('via:'):
                    TakeSource(CopyStr(Step, 5), Buffer);
                Step.StartsWith('key:'):
                    SetKey(Buffer, CopyStr(Step, 5));
                Step = 'insert(true)':
                    InsertBuffer(Buffer);
                Step = 'transfer':
                    if BufferIsRef then
                        RefBuffer.Field(3).Value := Source.Body
                    else
                        Buffer.TransferFields(Source, false);
                Step = 'modify(true)':
                    ObserveBuffer(Observer, Buffer);
                Step.Contains('/') and not Step.Contains(':') and not Step.EndsWith('?'):
                    begin
                        SetRow(Inserted, Step);
                        Inserted.Insert();
                    end;
                else
                    OtherStep(Step);
            end;
        end;
    end;

    // The buffer is the parameter itself.
    local procedure RunByValue(var Observer: Codeunit "Probe Observer"; Steps: List of [Text]; First: Integer; Buffer: Record "REC FailEd Row")
    begin
        Buffer.Grp := 'T';
        RunFrom(Observer, Steps, First, Buffer);
    end;

    local procedure ReadSource(How: Text)
    begin
        if How = 'next' then begin
            Source.Next();
            exit;
        end;
        Clear(Source);
        BufferIsRef := false;
        if How = 'get' then begin
            Source.Get('S', 10000);
            exit;
        end;
        if How = 'marked' then begin
            MarkSource(10000);
            MarkSource(20000);
            Source.MarkedOnly(true);
        end else
            Source.SetRange(Grp, 'S');
        if How = 'descending' then
            Source.Ascending(false);
        Source.FindSet();
    end;

    // Marks a key without a read of it.
    local procedure MarkSource(LineNo: Integer)
    begin
        Source.Grp := 'S';
        Source."Line No." := LineNo;
        Source.Mark(true);
    end;

    local procedure TakeSource(How: Text; var Buffer: Record "REC FailEd Row")
    var
        Between: Record "REC FailEd Row";
        Ref: RecordRef;
    begin
        case How of
            'assign', 'own':
                Buffer := Source;
            'twice':
                begin
                    Buffer := Source;
                    Buffer := Source;
                end;
            'chain':
                begin
                    Between := Source;
                    Buffer := Between;
                end;
            'copy':
                Buffer.Copy(Source);
            'ref':
                begin
                    Ref.GetTable(Source);
                    Ref.SetTable(Buffer);
                end;
            'refbuffer':
                begin
                    RefBuffer.GetTable(Source);
                    RefBuffer.Field(1).Value := 'T';
                    BufferIsRef := true;
                end;
            else
                Error('Unknown step via:%1.', How);
        end;
        if How <> 'own' then
            Buffer.Grp := 'T';
    end;

    local procedure InsertBuffer(var Buffer: Record "REC FailEd Row")
    var
        Inserted: Boolean;
    begin
        if BufferIsRef then
            Inserted := RefBuffer.Insert(true)
        else
            Inserted := Buffer.Insert(true);
        InsertResult := 'failed';
        if Inserted then
            InsertResult := 'done';
    end;

    local procedure ObserveBuffer(var Observer: Codeunit "Probe Observer"; var Buffer: Record "REC FailEd Row")
    var
        Target: Record "REC FailEd Row";
        Stored: Text;
        Rows: Text;
    begin
        Target.Grp := Buffer.Grp;
        Target."Line No." := Buffer."Line No.";
        if BufferIsRef then
            SetKey(Target, 'T/10000');
        Observer.Observe('insert', InsertResult);
        asserterror begin
            if BufferIsRef then
                RefBuffer.Modify(true)
            else
                Buffer.Modify(true);
            Stored := StoredBody(Target.Grp, Target."Line No.");
            Rows := RowCount();
            Error(NoErrorTxt);
        end;
        if ObserveModify(Observer) then begin
            Stored := StoredBody(Target.Grp, Target."Line No.");
            Rows := RowCount();
        end;
        Observer.Observe('stored', Stored);
        Observer.Observe('rows', Rows);
    end;

    // Whether the Modify raised, with its error.
    local procedure ObserveModify(var Observer: Codeunit "Probe Observer"): Boolean
    begin
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.ObserveError('modify');
            ClearLastError();
            exit(true);
        end;
        ClearLastError();
        Observer.Observe('modify|text', 'none');
        Observer.Observe('modify|code', 'none');
        exit(false);
    end;

    // A step by variables of its own.
    local procedure OtherStep(Step: Text)
    var
        Other: Record "REC FailEd Row";
        Renamed: Record "REC FailEd Row";
        Side: Record "REC FailEd Side";
        Ref: RecordRef;
        What: Text;
        RowKey: Text;
    begin
        What := Step.Split(':').Get(1);
        if Step.Contains(':') then
            RowKey := Step.Split(':').Get(2);
        case What of
            'commit':
                Commit();
            'rollback':
                begin
                    asserterror Error(NoErrorTxt);
                    ClearLastError();
                end;
            'readall':
                begin
                    Other.FindSet();
                    repeat
                    until Other.Next() = 0;
                end;
            'side':
                Side.Insert();
            'lockside':
                Side.LockTable();
            'locktable':
                Other.LockTable();
            'lockother':
                begin
                    Other.ChangeCompany(OtherCompany());
                    Other.LockTable();
                end;
            'reflockother':
                begin
                    Ref.Open(Database::"REC FailEd Row", false, OtherCompany());
                    Ref.LockTable();
                end;
            'otherread':
                begin
                    Other.ChangeCompany(OtherCompany());
                    if Other.FindSet() then;
                end;
            'otherrow':
                begin
                    Other.ChangeCompany(OtherCompany());
                    SetRow(Other, 'A/10000');
                    Other.Insert();
                end;
            'mod', 'modsame':
                begin
                    SetKey(Other, RowKey);
                    Other.Find();
                    if What = 'mod' then
                        Other.Body := CopyStr('mod ' + RowKey, 1, MaxStrLen(Other.Body));
                    Other.Modify();
                end;
            'modifyall', 'modifyallsame':
                begin
                    Other.SetRange(Grp, 'T');
                    if RowKey <> 'T' then begin
                        SetKey(Renamed, RowKey);
                        Other.SetRange("Line No.", Renamed."Line No.");
                    end;
                    if What = 'modifyall' then
                        Other.ModifyAll(Body, 'all')
                    else
                        Other.ModifyAll(Body, CopyStr(RowKey, 1, MaxStrLen(Other.Body)));
                end;
            'rename':
                begin
                    SetKey(Other, RowKey);
                    Other.Find();
                    SetKey(Renamed, Step.Split(':').Get(3));
                    Other.Rename(Renamed.Grp, Renamed."Line No.");
                end;
            'guarded':
                begin
                    SetRow(Other, RowKey);
                    if Other.Insert(true) then
                        Error('The Insert of %1 did not fail.', RowKey);
                end;
            'refrow':
                begin
                    SetRow(Other, RowKey);
                    Ref.GetTable(Other);
                    Ref.Insert();
                end;
            'idrow':
                begin
                    SetRow(Other, RowKey);
                    Other.SystemId := CreateGuid();
                    Other.Insert(false, true);
                end;
            else begin
                if not What.EndsWith('?') then
                    Error('Unknown step %1.', Step);
                SetRow(Other, DelStr(What, StrLen(What)));
                if not Other.Insert() then
                    Error('The Insert of %1 failed.', What);
            end;
        end;
    end;

    local procedure SetKey(var Row: Record "REC FailEd Row"; RowKey: Text)
    begin
        Row.Grp := CopyStr(RowKey.Split('/').Get(1), 1, MaxStrLen(Row.Grp));
        Evaluate(Row."Line No.", RowKey.Split('/').Get(2));
    end;

    local procedure SetRow(var Row: Record "REC FailEd Row"; RowKey: Text)
    begin
        SetKey(Row, RowKey);
        Row.Body := CopyStr(RowKey, 1, MaxStrLen(Row.Body));
    end;

    local procedure StoredBody(Grp: Code[10]; LineNo: Integer): Text
    var
        Stored: Record "REC FailEd Row";
    begin
        if not Stored.Get(Grp, LineNo) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailEd Row";
    begin
        exit(Format(Stored.Count(), 0, 9));
    end;

    local procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    // Empties the tables and ends the transaction.
    local procedure EmptyTables()
    var
        Row: Record "REC FailEd Row";
        OtherRow: Record "REC FailEd Row";
        EventRow: Record "REC FailEd Event Row";
        Side: Record "REC FailEd Side";
    begin
        Row.DeleteAll();
        OtherRow.ChangeCompany(OtherCompany());
        OtherRow.DeleteAll();
        EventRow.DeleteAll();
        Side.DeleteAll();
        Commit();
    end;

    /// <summary>Inserts S/10000, T/10000 and T/20000, takes S/10000 with :=, and runs Insert(true), its result used, and Modify(true).</summary>
    procedure ObserveEventCell(var Observer: Codeunit "Probe Observer"; Act: Text)
    var
        Inserted: Record "REC FailEd Event Row";
        Row: Record "REC FailEd Event Row";
        NewRow: Record "REC FailEd Event Row";
        Side: Record "REC FailEd Side";
        RowKey: Text;
        Stored: Text;
        Failed: Text;
    begin
        EmptyTables();
        foreach RowKey in 'S/10000 T/10000 T/20000'.Split(' ') do begin
            Inserted.Grp := CopyStr(RowKey, 1, 1);
            Evaluate(Inserted."Line No.", CopyStr(RowKey, 3));
            Inserted.Body := CopyStr(RowKey, 1, MaxStrLen(Inserted.Body));
            Inserted.Insert();
        end;
        Row.SetRange(Grp, 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow.Grp := 'T';
        NewRow.Act := CopyStr(Act, 1, MaxStrLen(NewRow.Act));
        Failed := 'done';
        if not NewRow.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Observer.Observe('side rows', Format(Side.Count(), 0, 9));
        asserterror begin
            NewRow.Modify(true);
            Stored := StoredEventTarget();
            Error(NoErrorTxt);
        end;
        if ObserveModify(Observer) then
            Stored := StoredEventTarget();
        Observer.Observe('stored', Stored);
        EmptyTables();
    end;

    local procedure StoredEventTarget(): Text
    var
        Stored: Record "REC FailEd Event Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;
}

codeunit 59260 "REC FailEd Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_C2_Control_RowAfter()
    // CLAIM: C2, the steps S/10000 T/10000 T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed Insert raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_C3_Control_ReadBetween()
    // CLAIM: C3, the steps S/10000 T/10000 readall T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 readall T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_C4_Control_Commit()
    // CLAIM: C4, the steps S/10000 T/10000 T/20000 commit findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 commit findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB1_AssignTwice_FindSet()
    // CLAIM: FB1, the steps S/10000 T/10000 T/20000 src:findset via:twice insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:twice insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB2_AssignChain_FindSet()
    // CLAIM: FB2, the steps S/10000 T/10000 T/20000 src:findset via:chain insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:chain insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB3_RecordCopy_FindSet()
    // CLAIM: FB3, the steps S/10000 T/10000 T/20000 src:findset via:copy insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:copy insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB4_ByValueParameter_FindSet()
    // CLAIM: FB4, the steps S/10000 T/10000 T/20000 src:findset via:byvalue insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:byvalue insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB5_GetTableSetTable_FindSet()
    // CLAIM: FB5, the steps S/10000 T/10000 T/20000 src:findset via:ref insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:ref insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB6_RecordRefIsBuffer_FindSet()
    // CLAIM: FB6, the steps S/10000 T/10000 T/20000 src:findset via:refbuffer insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:refbuffer insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_GB1_AssignTwice_Get()
    // CLAIM: GB1, the steps S/10000 T/10000 T/20000 src:get via:twice insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:get via:twice insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_GB2_AssignChain_Get()
    // CLAIM: GB2, the steps S/10000 T/10000 T/20000 src:get via:chain insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:get via:chain insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_GB3_RecordCopy_Get()
    // CLAIM: GB3, the steps S/10000 T/10000 T/20000 src:get via:copy insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:get via:copy insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_GB4_ByValueParameter_Get()
    // CLAIM: GB4, the steps S/10000 T/10000 T/20000 src:get via:byvalue insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:get via:byvalue insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_GB5_GetTableSetTable_Get()
    // CLAIM: GB5, the steps S/10000 T/10000 T/20000 src:get via:ref insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:get via:ref insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_GB6_RecordRefIsBuffer_Get()
    // CLAIM: GB6, the steps S/10000 T/10000 T/20000 src:get via:refbuffer insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:get via:refbuffer insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB1t_AssignTwice_TargetLast()
    // CLAIM: FB1t, the steps S/10000 T/10000 src:findset via:twice insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 src:findset via:twice insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB2t_AssignChain_TargetLast()
    // CLAIM: FB2t, the steps S/10000 T/10000 src:findset via:chain insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 src:findset via:chain insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB3t_RecordCopy_TargetLast()
    // CLAIM: FB3t, the steps S/10000 T/10000 src:findset via:copy insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 src:findset via:copy insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB4t_ByValueParameter_TargetLast()
    // CLAIM: FB4t, the steps S/10000 T/10000 src:findset via:byvalue insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 src:findset via:byvalue insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB5t_GetTableSetTable_TargetLast()
    // CLAIM: FB5t, the steps S/10000 T/10000 src:findset via:ref insert(true) transfer modify(true): the Modify(true) after the failed Insert writes
    //   the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 src:findset via:ref insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_FB6t_RecordRefIsBuffer_TargetLast()
    // CLAIM: FB6t, the steps S/10000 T/10000 src:findset via:refbuffer insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 src:findset via:refbuffer insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_S1_Ascending_FirstSend_TwoSourceRows()
    // CLAIM: S1, the steps S/10000 S/20000 T/10000 T/20000 src:findset via:assign key:T/10000 insert(true) transfer modify(true): the Modify(true)
    //   after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 src:findset via:assign key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_S1n_Ascending_FirstSend_SecondSourceRow()
    // CLAIM: S1n, the steps S/10000 S/20000 T/10000 T/20000 src:findset src:next via:assign key:T/10000 insert(true) transfer modify(true): the
    //   Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 src:findset src:next via:assign key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_S2_Descending_FirstSend_TwoSourceRows()
    // CLAIM: S2, the steps S/10000 S/20000 T/10000 T/20000 src:descending via:assign key:T/10000 insert(true) transfer modify(true): the
    //   Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 src:descending via:assign key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_S2n_Descending_FirstSend_SecondSourceRow()
    // CLAIM: S2n, the steps S/10000 S/20000 T/10000 T/20000 src:descending src:next via:assign key:T/10000 insert(true) transfer modify(true): the
    //   Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 src:descending src:next via:assign key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_S3_Marked_FirstSend_TwoSourceRows()
    // CLAIM: S3, the steps S/10000 S/20000 T/10000 T/20000 src:marked via:assign key:T/10000 insert(true) transfer modify(true): the Modify(true)
    //   after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 src:marked via:assign key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_S3n_Marked_FirstSend_SecondSourceRow()
    // CLAIM: S3n, the steps S/10000 S/20000 T/10000 T/20000 src:marked src:next via:assign key:T/10000 insert(true) transfer modify(true): the
    //   Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 S/20000 T/10000 T/20000 src:marked src:next via:assign key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M1_ModifyAll_Target()
    // CLAIM: M1, the steps S/10000 T/10000 T/20000 findset modifyall:T/10000 insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset modifyall:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M2_ModifyAll_OtherRow()
    // CLAIM: M2, the steps S/10000 T/10000 T/20000 findset modifyall:T/20000 insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset modifyall:T/20000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M3_ModifyAll_BothRows()
    // CLAIM: M3, the steps S/10000 T/10000 T/20000 findset modifyall:T insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset modifyall:T insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M4_ModifyAll_Target_SameValue()
    // CLAIM: M4, the steps S/10000 T/10000 T/20000 findset modifyallsame:T/10000 insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset modifyallsame:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M5_Rename_OtherRow()
    // CLAIM: M5, the steps S/10000 T/10000 T/20000 findset rename:T/20000:T/25000 insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset rename:T/20000:T/25000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M6_ModifyUnchanged_Target()
    // CLAIM: M6, the steps S/10000 T/10000 T/20000 findset modsame:T/10000 insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset modsame:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M7_ModifyUnchanged_OtherRow()
    // CLAIM: M7, the steps S/10000 T/10000 T/20000 findset modsame:T/20000 insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset modsame:T/20000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M8_Rename_OntoTargetKey()
    // CLAIM: M8, the steps S/10000 T/11000 T/20000 findset rename:T/11000:T/10000 insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/11000 T/20000 findset rename:T/11000:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_M9_Rename_SourceRow()
    // CLAIM: M9, the steps S/10000 T/10000 T/20000 findset rename:S/10000:S/15000 insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset rename:S/10000:S/15000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X1_SecondFailure_SameKey()
    // CLAIM: X1, the steps S/10000 T/10000 T/20000 findset insert(true) insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X2_SecondFailure_AfterNewRead()
    // CLAIM: X2, the steps S/10000 T/10000 T/20000 findset insert(true) findset insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X3_SecondFailure_LaterRow()
    // CLAIM: X3, the steps S/10000 T/10000 T/20000 findset insert(true) key:T/20000 insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) key:T/20000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X4_SecondFailure_EarlierRow()
    // CLAIM: X4, the steps S/10000 T/10000 T/20000 findset key:T/20000 insert(true) key:T/10000 insert(true) transfer modify(true): the Modify(true)
    //   after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset key:T/20000 insert(true) key:T/10000 insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X5_OtherVariableFails_LaterRow()
    // CLAIM: X5, the steps S/10000 T/10000 T/20000 findset insert(true) guarded:T/20000 transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) guarded:T/20000 transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_X6_OtherVariableFails_Target()
    // CLAIM: X6, the steps S/10000 T/10000 T/20000 findset insert(true) guarded:T/10000 transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) guarded:T/10000 transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Y1_KeyAtModify_LastRow()
    // CLAIM: Y1, the steps S/10000 T/10000 T/20000 findset insert(true) transfer key:T/20000 modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer key:T/20000 modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Y2_KeyAtModify_MiddleRow()
    // CLAIM: Y2, the steps S/10000 T/10000 T/20000 T/30000 findset insert(true) transfer key:T/20000 modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 T/30000 findset insert(true) transfer key:T/20000 modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Y3_KeyAtModify_SourceRow()
    // CLAIM: Y3, the steps S/10000 T/10000 T/20000 findset insert(true) transfer key:S/10000 modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer key:S/10000 modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Y4_KeyAtModify_EarlierRow()
    // CLAIM: Y4, the steps S/10000 T/10000 T/20000 findset key:T/20000 insert(true) transfer key:T/10000 modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset key:T/20000 insert(true) transfer key:T/10000 modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Y5_SourceKeyKept()
    // CLAIM: Y5, the steps S/10000 T/10000 T/20000 src:findset via:own insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 src:findset via:own insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z1_WriteOfOtherTable_AfterFailure()
    // CLAIM: Z1, the steps S/10000 T/10000 T/20000 findset insert(true) side transfer modify(true): the Modify(true) after the failed Insert raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) side transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z2_Commit_AfterFailure()
    // CLAIM: Z2, the steps S/10000 T/10000 T/20000 findset insert(true) commit transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) commit transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z3_WriteOfOtherTable_Commit_AfterFailure()
    // CLAIM: Z3, the steps S/10000 T/10000 T/20000 findset insert(true) side commit transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) side commit transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z4_LockTable_Commit_AfterFailure()
    // CLAIM: Z4, the steps S/10000 T/10000 T/20000 findset insert(true) locktable commit transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) locktable commit transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z5_LockOtherTable_AfterFailure()
    // CLAIM: Z5, the steps S/10000 T/10000 T/20000 findset insert(true) lockside transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) lockside transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z6_LockOtherCompany_AfterFailure()
    // CLAIM: Z6, the steps S/10000 T/10000 T/20000 findset insert(true) lockother transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) lockother transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z7_WriteInOtherCompany_AfterFailure()
    // CLAIM: Z7, the steps S/10000 T/10000 T/20000 findset insert(true) otherrow transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) otherrow transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z8_InsertOfAnotherRow_AfterFailure()
    // CLAIM: Z8, the steps S/10000 T/10000 T/20000 findset insert(true) A/10000 transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) A/10000 transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z5b_LockOtherTable_BeforeRead()
    // CLAIM: Z5b, the steps S/10000 T/10000 T/20000 lockside findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 lockside findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z6b_LockOtherCompany_BeforeRead()
    // CLAIM: Z6b, the steps S/10000 T/10000 T/20000 lockother findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 lockother findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_Z6r_LockOtherCompany_RecordRef()
    // CLAIM: Z6r, the steps S/10000 T/10000 T/20000 reflockother findset insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 reflockother findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_O1_ReadOtherCompany_Between()
    // CLAIM: O1, the steps S/10000 T/10000 otherread T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 otherread T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_O2_WriteInOtherCompany_Between()
    // CLAIM: O2, the steps S/10000 T/10000 otherrow T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 otherrow T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_RB1_BufferFromBeforeRollback()
    // CLAIM: RB1, the steps S/10000 T/10000 T/20000 findset commit side rollback insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset commit side rollback insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_RB2_BufferFromBeforeRollback_NoWrite()
    // CLAIM: RB2, the steps S/10000 T/10000 T/20000 findset commit rollback insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset commit rollback insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_RB3_BufferFromBeforeRollback_TableWritten()
    // CLAIM: RB3, the steps S/10000 T/10000 T/20000 findset commit mod:T/20000 rollback insert(true) transfer modify(true): the Modify(true) after
    //   the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset commit mod:T/20000 rollback insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_RB4_BufferFromBeforeRollback_TargetWritten()
    // CLAIM: RB4, the steps S/10000 T/10000 T/20000 findset commit mod:T/10000 rollback insert(true) transfer modify(true): the Modify(true) after
    //   the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset commit mod:T/10000 rollback insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_I1_RowsByRecordRef()
    // CLAIM: I1, the steps refrow:S/10000 refrow:T/10000 refrow:T/20000 findset insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'refrow:S/10000 refrow:T/10000 refrow:T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_I2_LaterRowByRecordRef()
    // CLAIM: I2, the steps S/10000 T/10000 refrow:T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 refrow:T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_I3_RowsWithGivenSystemId()
    // CLAIM: I3, the steps idrow:S/10000 idrow:T/10000 idrow:T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'idrow:S/10000 idrow:T/10000 idrow:T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_I4_LaterRowWithGivenSystemId()
    // CLAIM: I4, the steps S/10000 T/10000 idrow:T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed Insert raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 idrow:T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_V1_GuardedInsert_AfterTouchedTarget()
    // CLAIM: V1, the steps S/10000 T/10000 readall mod:T/10000 T/20000? findset insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 readall mod:T/10000 T/20000? findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_V2_GuardedInsert_AfterTouchedOtherRow()
    // CLAIM: V2, the steps S/10000 T/10000 readall mod:S/10000 T/20000? findset insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 readall mod:S/10000 T/20000? findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'mod S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_V3_GuardedTarget_AfterTouchedRow()
    // CLAIM: V3, the steps S/10000 readall mod:S/10000 T/10000? findset insert(true) transfer modify(true): the Modify(true) after the failed Insert
    //   writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 readall mod:S/10000 T/10000? findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'mod S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_V4_GuardedTarget_AfterTouchedRow_RowAfter()
    // CLAIM: V4, the steps S/10000 readall mod:S/10000 T/10000? T/20000 findset insert(true) transfer modify(true): the Modify(true) after the
    //   failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 readall mod:S/10000 T/10000? T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'mod S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_V5_PlainTarget_AfterTouchedRow_RowAfter()
    // CLAIM: V5, the steps S/10000 readall mod:S/10000 T/10000 T/20000 findset insert(true) transfer modify(true): the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 readall mod:S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_V6_PlainTarget_AfterTouchedOtherRow_RowAfter()
    // CLAIM: V6, the steps S/10000 A/10000 readall mod:A/10000 T/10000 T/20000 findset insert(true) transfer modify(true): the Modify(true) after
    //   the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 A/10000 readall mod:A/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E0_Control()
    // CLAIM: E0, table extension and subscriber: nothing writes (control): the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E1_ExtInsertSide()
    // CLAIM: E1, table extension and subscriber: ext insert side: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'ext insert side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '1');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E2_ExtInsertRow()
    // CLAIM: E2, table extension and subscriber: ext insert row: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'ext insert row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E3_ExtInsertTarget()
    // CLAIM: E3, table extension and subscriber: ext insert target: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'ext insert target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E4_ExtModifySide()
    // CLAIM: E4, table extension and subscriber: ext modify side: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'ext modify side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E5_ExtModifyRow()
    // CLAIM: E5, table extension and subscriber: ext modify row: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'ext modify row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E6_ExtModifyTarget()
    // CLAIM: E6, table extension and subscriber: ext modify target: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'ext modify target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E7_SubInsertSide()
    // CLAIM: E7, table extension and subscriber: sub insert side: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'sub insert side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '1');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E8_SubInsertRow()
    // CLAIM: E8, table extension and subscriber: sub insert row: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'sub insert row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E9_SubInsertTarget()
    // CLAIM: E9, table extension and subscriber: sub insert target: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'sub insert target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E10_SubModifySide()
    // CLAIM: E10, table extension and subscriber: sub modify side: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'sub modify side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E11_SubModifyRow()
    // CLAIM: E11, table extension and subscriber: sub modify row: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'sub modify row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E12_SubModifyTarget()
    // CLAIM: E12, table extension and subscriber: sub modify target: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Cells";
    begin
        Cells.ObserveEventCell(Observer, 'sub modify target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('side rows', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;
}

// The b test uses the rows and the buffer of the a test before it: run the whole codeunit. This is the exception, on purpose, that the file header
//   describes: the cell asks what a buffer from an earlier test does, so state is kept between the two tests of a cell and nowhere else.
codeunit 59261 "REC FailEd Two Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "REC FailEd Cells";

    [Test]
    procedure FailedInsert_ET1a_BufferFromEarlierTest_Prepare()
    // CLAIM: first test of the cell: it inserts the rows, reads S/10000 into the buffer and commits; the next test uses that buffer.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cells.PrepareCell(Observer, 'S/10000 T/10000 T/20000 findset commit');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_ET1b_BufferFromEarlierTest()
    // CLAIM: ET1, the steps S/10000 T/10000 T/20000 findset commit | insert(true) transfer modify(true) (the buffer of the test before): the
    //   Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cells.FinishCell(Observer, 'insert(true) transfer modify(true)');
        Observer.Expect('kept', 'T/10000');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'T/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_ET2a_BufferFromEarlierTest_TargetLast_Prepare()
    // CLAIM: first test of the cell: it inserts the rows, reads S/10000 into the buffer and commits; the next test uses that buffer.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cells.PrepareCell(Observer, 'S/10000 T/10000 findset commit');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_ET2b_BufferFromEarlierTest_TargetLast()
    // CLAIM: ET2, the steps S/10000 T/10000 findset commit | insert(true) transfer modify(true) (the buffer of the test before): the Modify(true)
    //   after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cells.FinishCell(Observer, 'insert(true) transfer modify(true)');
        Observer.Expect('kept', 'T/10000');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;
}

codeunit 59262 "REC FailEd Stale Lock Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure StaleLock_C1_Control_NothingBetween()
    // CLAIM: C1, the buffer from insert, then no step; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', '', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_C2_Control_LockTable()
    // CLAIM: C2, the buffer from insert, then lock; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lock', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_Q2_Control_LockOtherCompany()
    // CLAIM: Q2, the buffer from insert, then lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_K1_OneMoreCommit()
    // CLAIM: K1, the buffer from insert, then commit lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'commit lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_K2_TwoCommits()
    // CLAIM: K2, the buffer from insert, then side commit lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'side commit lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_K3_ThreeCommits()
    // CLAIM: K3, the buffer from insert, then side commit side commit lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'side commit side commit lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_K3n_ThreeCommits_NoLock()
    // CLAIM: K3n, the buffer from insert, then side commit side commit; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'side commit side commit', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_K3w_ThreeCommits_LockTable()
    // CLAIM: K3w, the buffer from insert, then side commit side commit lock; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'side commit side commit lock', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R1_LockOther_FindSet()
    // CLAIM: R1, the buffer from insert, then lockother find; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother find', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R2_LockOther_Count()
    // CLAIM: R2, the buffer from insert, then lockother count; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother count', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R3_LockOther_IsEmpty()
    // CLAIM: R3, the buffer from insert, then lockother isempty; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother isempty', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R4_LockOther_GetWithoutRow()
    // CLAIM: R4, the buffer from insert, then lockother getnone; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother getnone', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R5_LockOther_GetOtherRow()
    // CLAIM: R5, the buffer from insert, then lockother getrow2; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother getrow2', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R6_LockOther_GetOtherTable()
    // CLAIM: R6, the buffer from insert, then lockother getside; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother getside', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_R7_LockOther_FindFirst()
    // CLAIM: R7, the buffer from insert, then lockother findfirst; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother findfirst', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W1_LockOther_Get_ModifyTrue()
    // CLAIM: W1, the buffer from insert, then lockother get; modifytrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother get', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W2_LockOther_Get_Delete()
    // CLAIM: W2, the buffer from insert, then lockother get; delete: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother get', 'delete');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W3_LockOther_Get_DeleteTrue()
    // CLAIM: W3, the buffer from insert, then lockother get; deletetrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother get', 'deletetrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W4_LockOther_WriteOtherTable_ModifyTrue()
    // CLAIM: W4, the buffer from insert, then lockother side; modifytrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother side', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W5_LockOther_WriteOtherTable_Delete()
    // CLAIM: W5, the buffer from insert, then lockother side; delete: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother side', 'delete');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W6_LockOther_WriteOtherTable_DeleteTrue()
    // CLAIM: W6, the buffer from insert, then lockother side; deletetrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother side', 'deletetrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W7_LockOther_LockOtherTable_ModifyTrue()
    // CLAIM: W7, the buffer from insert, then lockother lockside; modifytrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother lockside', 'modifytrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W8_LockOther_LockOtherTable_Delete()
    // CLAIM: W8, the buffer from insert, then lockother lockside; delete: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother lockside', 'delete');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W9_LockOther_LockOtherTable_DeleteTrue()
    // CLAIM: W9, the buffer from insert, then lockother lockside; deletetrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother lockside', 'deletetrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W10_LockOther_DeleteTrue()
    // CLAIM: W10, the buffer from insert, then lockother; deletetrue: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother', 'deletetrue');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_W11_LockTable_DeleteTrue()
    // CLAIM: W11, the buffer from insert, then lock; deletetrue: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lock', 'deletetrue');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O1_Get_LockOther()
    // CLAIM: O1, the buffer from insert, then get lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'get lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O2_Count_LockOther()
    // CLAIM: O2, the buffer from insert, then count lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'count lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O3_WriteOtherTable_LockOther()
    // CLAIM: O3, the buffer from insert, then side lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'side lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O4_LockOtherTable_LockOther()
    // CLAIM: O4, the buffer from insert, then lockside lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockside lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O5_InsertOtherRow_LockOther()
    // CLAIM: O5, the buffer from insert, then insertrow3 lockother; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'insertrow3 lockother', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O6_ModifyOtherRow_LockOther()
    // CLAIM: O6, the buffer from insert, then modifyrow2 lockother; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'modifyrow2 lockother', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O7_LockTable_LockOther()
    // CLAIM: O7, the buffer from insert, then lock lockother; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lock lockother', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_O8_LockOther_LockTable()
    // CLAIM: O8, the buffer from insert, then lockother lock; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother lock', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_F1_RecordRefLockOther()
    // CLAIM: F1, the buffer from insert, then reflockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'reflockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_F2_LockOtherTable_RecordRefLockOther()
    // CLAIM: F2, the buffer from insert, then lockside reflockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockside reflockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_F3_RecordRefLockOther_Get()
    // CLAIM: F3, the buffer from insert, then reflockother get; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'reflockother get', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_X1_WriteInOther()
    // CLAIM: X1, the buffer from insert, then otherinsert; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'otherinsert', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_X2_WriteAndModifyInOther()
    // CLAIM: X2, the buffer from insert, then otherinsert othermodify; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'otherinsert othermodify', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_X3_LockOther_WriteInOther()
    // CLAIM: X3, the buffer from insert, then lockother otherinsert; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother otherinsert', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_X4_ReadInOther()
    // CLAIM: X4, the buffer from insert, then otherread; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'otherread', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_X5_WriteInOther_Commit()
    // CLAIM: X5, the buffer from insert, then otherinsert commit; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'otherinsert commit', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_M1_BufferOfModify_NothingBetween()
    // CLAIM: M1, the buffer from modify, then no step; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'modify', '', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_M2_BufferOfModify_LockTable()
    // CLAIM: M2, the buffer from modify, then lock; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'modify', 'lock', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_M3_BufferOfModify_LockOther()
    // CLAIM: M3, the buffer from modify, then lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'modify', 'lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_M4_BufferOfModify_LockOther_Get()
    // CLAIM: M4, the buffer from modify, then lockother get; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'modify', 'lockother get', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_G1_BufferOfGet_NothingBetween()
    // CLAIM: G1, the buffer from get, then no step; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'get', '', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_G2_BufferOfGet_LockTable()
    // CLAIM: G2, the buffer from get, then lock; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'get', 'lock', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_G3_BufferOfGet_LockOther()
    // CLAIM: G3, the buffer from get, then lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'get', 'lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_G4_BufferOfGet_LockOther_Get()
    // CLAIM: G4, the buffer from get, then lockother get; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'get', 'lockother get', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_F4_LockOther_RecordRefLockOtherTable()
    // CLAIM: F4, the buffer from insert, then lockother reflockside; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'lockother reflockside', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_F5_RecordRefLockOtherTable_LockOther()
    // CLAIM: F5, the buffer from insert, then reflockside lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'reflockside lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_F6_RecordRefLockOtherTable_RecordRefLockOther()
    // CLAIM: F6, the buffer from insert, then reflockside reflockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'insert', 'reflockside reflockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_P1_BufferInOther_NothingBetween()
    // CLAIM: P1, the buffer from inother, then no step; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'inother', '', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_P2_BufferInOther_LockTable()
    // CLAIM: P2, the buffer from inother, then lock; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'inother', 'lock', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_P3_BufferInOther_LockOther()
    // CLAIM: P3, the buffer from inother, then lockother; modify: the write through the stale buffer goes through.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'inother', 'lockother', 'modify');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_H1_BufferOfCommittedGet_LockOther()
    // CLAIM: H1, the buffer from getcommitted, then lockother; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'getcommitted', 'lockother', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleLock_H2_BufferOfCommittedGet_LockTable()
    // CLAIM: H2, the buffer from getcommitted, then lock; modify: the write through the stale buffer raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailEd Stale Lock Cells";
    begin
        Cells.ObserveCell(Observer, 'getcommitted', 'lock', 'modify');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;
}

codeunit 59265 "REC FailEd Stale Lock Cells"
{
    var
        RowsInOther: Boolean;
        NoErrorTxt: Label 'REC_FAILED_NO_ERROR', Locked = true;

    /// <summary>A buffer of row 1, a Modify of that row by another variable, a Commit, the steps, and a write through the buffer.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; BufferOf: Text; Steps: Text; Write: Text)
    var
        Buffer: Record "REC FailEd Stale Row";
        Step: Text;
        Stored: Text;
    begin
        EmptyTables();
        RowsInOther := BufferOf = 'inother';
        FillBuffer(Buffer, BufferOf);
        ModifyRow(1, 'other');
        Commit();
        foreach Step in Steps.Split(' ') do
            if Step <> '' then
                RunStep(Step);
        Buffer.Body := 'stale';
        asserterror begin
            case Write of
                'modify':
                    Buffer.Modify(false);
                'modifytrue':
                    Buffer.Modify(true);
                'delete':
                    Buffer.Delete(false);
                'deletetrue':
                    Buffer.Delete(true);
            end;
            Stored := StoredBody();
            Error(NoErrorTxt);
        end;
        if GetLastErrorText() <> NoErrorTxt then begin
            Observer.Observe('write|code', GetLastErrorCode());
            Stored := StoredBody();
        end else
            Observer.Observe('write|code', 'none');
        ClearLastError();
        Observer.Observe('stored', Stored);
        EmptyTables();
    end;

    local procedure FillBuffer(var Buffer: Record "REC FailEd Stale Row"; BufferOf: Text)
    var
        Other: Record "REC FailEd Stale Row";
    begin
        if RowsInOther then begin
            Other.ChangeCompany(OtherCompany());
            Buffer.ChangeCompany(OtherCompany());
        end;
        InsertRow(Other, 2);
        if BufferOf in ['insert', 'inother'] then begin
            InsertRow(Buffer, 1);
            exit;
        end;
        InsertRow(Other, 1);
        if BufferOf = 'getcommitted' then
            Commit();
        Buffer.Get(1);
        if BufferOf = 'modify' then begin
            Buffer.Body := 'own';
            Buffer.Modify(false);
        end;
    end;

    local procedure InsertRow(var Row: Record "REC FailEd Stale Row"; RowNo: Integer)
    begin
        Row."No." := RowNo;
        Row.Body := 'start';
        Row.Insert(false);
    end;

    local procedure ModifyRow(RowNo: Integer; NewBody: Text[30])
    var
        Writer: Record "REC FailEd Stale Row";
    begin
        if RowsInOther then
            Writer.ChangeCompany(OtherCompany());
        Writer.Get(RowNo);
        Writer.Body := NewBody;
        Writer.Modify(false);
    end;

    // A step by variables of its own. The names that end with other, and those that start with it, are of the other company.
    local procedure RunStep(Step: Text)
    var
        Any: Record "REC FailEd Stale Row";
        Side: Record "REC FailEd Side";
        Ref: RecordRef;
    begin
        if Step in ['lockother', 'otherinsert', 'othermodify', 'otherread'] then
            Any.ChangeCompany(OtherCompany());
        case Step of
            'commit':
                Commit();
            'lock', 'lockother':
                Any.LockTable();
            'reflockother':
                begin
                    Ref.Open(Database::"REC FailEd Stale Row", false, OtherCompany());
                    Ref.LockTable();
                end;
            'reflockside':
                begin
                    Ref.Open(Database::"REC FailEd Side");
                    Ref.LockTable();
                end;
            'get':
                Any.Get(1);
            'getrow2':
                Any.Get(2);
            'getnone':
                if Any.Get(9) then;
            'find', 'otherread':
                if Any.FindSet() then;
            'findfirst':
                Any.FindFirst();
            'count':
                if Any.Count() = 0 then;
            'isempty':
                if Any.IsEmpty() then;
            'insertrow3':
                InsertRow(Any, 3);
            'modifyrow2':
                ModifyRow(2, 'other');
            'otherinsert':
                InsertRow(Any, 1);
            'othermodify':
                begin
                    Any.Get(1);
                    Any.Body := 'changed';
                    Any.Modify(false);
                end;
            'side':
                Side.Insert(false);
            'lockside':
                Side.LockTable();
            'getside':
                if Side.Get(1) then;
            else
                Error('Unknown step %1.', Step);
        end;
    end;

    local procedure StoredBody(): Text
    var
        Stored: Record "REC FailEd Stale Row";
    begin
        if RowsInOther then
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

    local procedure EmptyTables()
    var
        Row: Record "REC FailEd Stale Row";
        OtherRow: Record "REC FailEd Stale Row";
        Side: Record "REC FailEd Side";
    begin
        Row.DeleteAll();
        OtherRow.ChangeCompany(OtherCompany());
        OtherRow.DeleteAll();
        Side.DeleteAll();
        Commit();
    end;
}
