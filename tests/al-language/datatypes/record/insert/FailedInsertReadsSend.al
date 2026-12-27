// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-bulk-inserts
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 64632 and 64633, query 64632, helper codeunit 64633
// local object: the cells need a table that nothing else reads or writes, because any access to it may send its waiting rows
// Probe (AL Runner issue 10598): which reads send the waiting Inserts? It adds to FailedInsertWaitingRowsSent.al of corpus pull request 2314 the reads that
//   file does not have: a Get, a Find method or a TableRelation check that finds no row, a FlowField, a Query and CountApprox over no row, reads
//   through a RecordRef, and SetAscending.
//
// As there, a buffer takes the source row S/10000 (NewRow := Row), its key is moved to the row T/10000, which exists, its guarded Insert fails, and it is
//   modified without a Find. When T/10000 was sent in one insert batch with the later row T/20000, the Modify raises DB:RecordChanged; when it was the last
//   row of its batch, the Modify writes. So a read between the two shows whether it sends: written when it does, raised when it does not.
//
// A cell is a sequence of steps, run from left to right:
//   S/10000           inserts the row with Grp S, Line No. 10000 and Body 'S/10000', as the statement Insert(). All these steps use one record variable
//   upsert:S/10000    if not Rec.Get('S', 10000) then Rec.Insert(), by the same variable: the usual way to fill a table
//   findset           reads S/10000 into Row (SetRange on Grp, FindSet), then NewRow := Row and NewRow.Grp := 'T'
//   source:setascending   the same with SetAscending("Line No.", false) before the FindSet
//   insert(true)      NewRow.Insert(true), its result used
//   transfer          NewRow.TransferFields(Row, false)
//   modify(true)      NewRow.Modify(true)
//   read:X            a read by another variable, whose result is the reading `read`:
//     all                 FindSet() and Next() to the end
//     getnone             Get of a key that does not exist, its result used
//     findsetnone, findfirstnone   FindSet() and FindFirst() with a filter that no row matches, their results used
//     findlastnone, findnone, nextnone   FindLast(), Find('-') and Next() with that filter
//     relationnone        Validate of a field whose TableRelation is the table, with a value that no row has, in a TryFunction
//     flowfieldnone       CalcFields of a Count FlowField over a Grp without rows
//     querynone           a Query over a Grp without rows
//     countapproxnone     CountApprox() with a filter that no row matches; its number is not asserted
//     refget, reffindset  RecordRef.Get of the RecordId of S/10000, and RecordRef.FindSet()
//     refisemptynone      RecordRef.IsEmpty() with a filter that no row matches
//     refdeleteallnone, refdeleteall   RecordRef.DeleteAll() with that filter, and with one that matches only the row Z/10000
//     setascending        SetAscending("Line No.", false) and FindSet()
// Readings: insert, read, modify|text and modify|code ('none' when it returned), stored (the Body of T/10000) and rows. They are read inside the
//   asserterror when the Modify returned and after its rollback when it raised; the rollback takes the rows of the cell.
// One transaction per cell: each cell empties the tables and commits before its first step, and again after its last reading. C2 and C3 repeat two
//   cells of corpus pull request 2314 that have a test codeunit and a first transaction of their own, and show that this start changes nothing.
//
// MEASURED in run 49735004662 (head 7693af7c) on BC 27.5, 28.5 and 29.0, identical on all three; every value was predicted before its run: each of these
//   reads sends the waiting rows, and the order of the source read does not matter. The controls C2 and C3 read as in corpus pull request 2314.
//   raised = 'Sorry, we just updated this page. Reopen it, and try again.' with the code DB:RecordChanged
//       sequence                                                                                 Modify
//   C2  S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                       raised
//   C3  S/10000 T/10000 read:all T/20000 findset insert(true) transfer modify(true)              written
//   G1  S/10000 T/10000 read:getnone T/20000 findset insert(true) transfer modify(true)          written
//   G1a S/10000 T/10000 T/20000 read:getnone findset insert(true) transfer modify(true)          raised
//   G2  upsert:S/10000 upsert:T/10000 upsert:T/20000 findset insert(true) transfer modify(true)  written
//   S1  S/10000 T/10000 read:findsetnone T/20000 findset insert(true) transfer modify(true)      written
//   S2  S/10000 T/10000 read:findfirstnone T/20000 findset insert(true) transfer modify(true)    written
//   L1  S/10000 T/10000 read:relationnone T/20000 findset insert(true) transfer modify(true)     written
//   O1  S/10000 T/10000 read:flowfieldnone T/20000 findset insert(true) transfer modify(true)    written
//   O2  S/10000 T/10000 read:querynone T/20000 findset insert(true) transfer modify(true)        written
//   O3  S/10000 T/10000 read:countapproxnone T/20000 findset insert(true) transfer modify(true)  written
//   R1  S/10000 T/10000 read:refget T/20000 findset insert(true) transfer modify(true)           written
//   R2  S/10000 T/10000 read:reffindset T/20000 findset insert(true) transfer modify(true)       written
//   R3  S/10000 T/10000 read:refisemptynone T/20000 findset insert(true) transfer modify(true)   written
//   D1  S/10000 T/10000 read:setascending T/20000 findset insert(true) transfer modify(true)     written
//   D2  S/10000 T/10000 T/20000 read:all source:setascending insert(true) transfer modify(true)  raised
//   S3  S/10000 T/10000 read:findlastnone T/20000 findset insert(true) transfer modify(true)     written
//   S4  S/10000 T/10000 read:findnone T/20000 findset insert(true) transfer modify(true)         written
//   S5  S/10000 T/10000 read:nextnone T/20000 findset insert(true) transfer modify(true)         written
//   R4  S/10000 T/10000 read:refdeleteallnone T/20000 findset insert(true) transfer modify(true)  written
//   R5  S/10000 Z/10000 T/10000 read:refdeleteall T/20000 findset insert(true) transfer modify(true)  written
// Not measured: a temporary table; another company.
// Object ids 64632 and 64633 (tables), 64632 (query), 64632 and 64633 (codeunits).
// No Initialize(): ObserveCell empties the table and commits before each cell's first step and again after its last reading, on purpose (the
//   one transaction per cell above). The `read` reading of O3, R4 and R5 is 'done' by design and that of R3 'Yes': there `modify|text`, `stored` and `rows` decide.
// BC versions: 27, 28, 29 by CI
table 64632 "REC FailRd Row"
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

// The FlowField and the TableRelation of the read steps. No test stores a row.
table 64633 "REC FailRd Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Row Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("REC FailRd Row" where(Grp = field("Code")));
            Editable = false;
        }
        field(3; "Row Line No."; Integer)
        {
            TableRelation = "REC FailRd Row"."Line No." where(Grp = const('T'));
        }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

query 64632 "REC FailRd Row Count"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "REC FailRd Row")
        {
            column(Grp; Grp) { }
            column(RowCount)
            {
                Method = Count;
            }
        }
    }
}

codeunit 64632 "REC FailRd Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertReadsSend_C2_Control_RowAfter()
    // CLAIM: control: T/10000 and T/20000 inserted with no read between them go in one batch, so the Modify after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_C3_Control_ReadBetween()
    // CLAIM: control: a FindSet to the end between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:all T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_G1_GetNone_Between()
    // CLAIM: a Get of a missing key between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:getnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_G1a_GetNone_After()
    // CLAIM: a Get of a missing key after T/20000 comes too late: the Modify after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:getnone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_G2_GetThenInsert_EachRow()
    // CLAIM: filling the table by Get-then-Insert sends each row before the next, so the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'upsert:S/10000 upsert:T/10000 upsert:T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_S1_FindSetNone_Between()
    // CLAIM: a FindSet that finds no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:findsetnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_S2_FindFirstNone_Between()
    // CLAIM: a FindFirst that finds no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:findfirstnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_L1_RelationCheckFails_Between()
    // CLAIM: a failed TableRelation check of the table between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:relationnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_O1_FlowFieldNone_Between()
    // CLAIM: a CalcFields of a Count FlowField over no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:flowfieldnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_O2_QueryNone_Between()
    // CLAIM: a Query over no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:querynone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'no row');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_O3_CountApproxNone_Between()
    // CLAIM: a CountApprox over no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:countapproxnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_R1_RecordRefGet_Between()
    // CLAIM: a RecordRef.Get between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:refget T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_R2_RecordRefFindSet_Between()
    // CLAIM: a RecordRef.FindSet between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:reffindset T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_R3_RecordRefIsEmptyNone_Between()
    // CLAIM: a RecordRef.IsEmpty over no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:refisemptynone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_D1_SetAscendingFindSet_Between()
    // CLAIM: SetAscending and FindSet between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:setascending T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_D2_SetAscendingSource()
    // CLAIM: SetAscending on the source read changes nothing: with T/10000 and T/20000 in one batch, the Modify after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:all source:setascending insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_S3_FindLastNone_Between()
    // CLAIM: a FindLast that finds no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:findlastnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_S4_FindNone_Between()
    // CLAIM: a Find('-') that finds no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:findnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_S5_NextNone_Between()
    // CLAIM: a Next over no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:nextnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_R4_RecordRefDeleteAllNone_Between()
    // CLAIM: a RecordRef.DeleteAll that deletes no row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:refdeleteallnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsertReadsSend_R5_RecordRefDeleteAll_Between()
    // CLAIM: a RecordRef.DeleteAll of another row between T/10000 and T/20000 sends the waiting rows, so T/10000 is the last row of its batch and the Modify after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailRd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 Z/10000 T/10000 read:refdeleteall T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;
}

codeunit 64633 "REC FailRd Cells"
{
    var
        ReadResult: Text;
        InsertResult: Text;
        NoErrorTxt: Label 'REC_FAILRD_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of one cell in a transaction of its own and observes its readings. The last step is modify(true).</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    var
        NewRow: Record "REC FailRd Row";
        Steps: List of [Text];
        Stored: Text;
        Rows: Text;
    begin
        Steps := Sequence.Split(' ');
        if Steps.Get(Steps.Count()) <> 'modify(true)' then
            Error('The last step of a cell is modify(true), not %1.', Steps.Get(Steps.Count()));
        Steps.RemoveAt(Steps.Count());
        EmptyTable();

        RunSteps(Steps, NewRow);
        Observer.Observe('insert', InsertResult);
        Observer.Observe('read', ReadResult);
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
        EmptyTable();
    end;

    local procedure RunSteps(Steps: List of [Text]; var NewRow: Record "REC FailRd Row")
    var
        Row: Record "REC FailRd Row";
        Inserted: Record "REC FailRd Row";
        Step: Text;
    begin
        InsertResult := '';
        ReadResult := 'none';
        foreach Step in Steps do
            case true of
                Step in ['findset', 'source:setascending']:
                    begin
                        Row.SetRange(Grp, 'S');
                        if Step = 'source:setascending' then
                            Row.SetAscending("Line No.", false);
                        Row.FindSet();
                        NewRow := Row;
                        NewRow.Grp := 'T';
                    end;
                Step.StartsWith('read:'):
                    ReadResult := ReadStep(CopyStr(Step, StrLen('read:') + 1));
                Step.StartsWith('upsert:'):
                    Upsert(Inserted, CopyStr(Step, StrLen('upsert:') + 1));
                Step = 'insert(true)':
                    if NewRow.Insert(true) then
                        InsertResult := 'done'
                    else
                        InsertResult := 'failed';
                Step = 'transfer':
                    NewRow.TransferFields(Row, false);
                else begin
                    SetRow(Inserted, Step);
                    Inserted.Insert();
                end;
            end;
    end;

    local procedure Upsert(var Row: Record "REC FailRd Row"; RowKey: Text)
    begin
        SetRow(Row, RowKey);
        if not Row.Get(Row.Grp, Row."Line No.") then begin
            SetRow(Row, RowKey);
            Row.Insert();
        end;
    end;

    // One statement or loop on the table by a variable of its own.
    local procedure ReadStep(How: Text): Text
    var
        Other: Record "REC FailRd Row";
        Head: Record "REC FailRd Head";
        Counted: Query "REC FailRd Row Count";
        Ref: RecordRef;
        GrpRef: FieldRef;
    begin
        case How of
            'all':
                begin
                    Other.FindSet();
                    repeat
                    until Other.Next() = 0;
                    exit('Yes');
                end;
            'getnone':
                exit(YesNo(Other.Get('X', 10000)));
            'findsetnone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(YesNo(Other.FindSet()));
                end;
            'findfirstnone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(YesNo(Other.FindFirst()));
                end;
            'findlastnone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(YesNo(Other.FindLast()));
                end;
            'findnone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(YesNo(Other.Find('-')));
                end;
            'nextnone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(Format(Other.Next(), 0, 9));
                end;
            'relationnone':
                exit(YesNo(TryRelation(Head, 30000)));
            'flowfieldnone':
                begin
                    Head."Code" := 'X';
                    Head.CalcFields("Row Count");
                    exit(Format(Head."Row Count", 0, 9));
                end;
            'querynone':
                begin
                    Counted.SetRange(Grp, 'X');
                    Counted.Open();
                    if Counted.Read() then
                        exit(Format(Counted.RowCount, 0, 9));
                    exit('no row');
                end;
            'countapproxnone':
                begin
                    Other.SetRange(Grp, 'X');
                    if Other.CountApprox() < 0 then
                        exit('below zero');
                    exit('done');
                end;
            'refget':
                begin
                    SetRow(Other, 'S/10000');
                    Ref.Open(Database::"REC FailRd Row");
                    exit(YesNo(Ref.Get(Other.RecordId())));
                end;
            'reffindset':
                begin
                    Ref.Open(Database::"REC FailRd Row");
                    exit(YesNo(Ref.FindSet()));
                end;
            'refisemptynone':
                begin
                    Ref.Open(Database::"REC FailRd Row");
                    GrpRef := Ref.Field(Other.FieldNo(Grp));
                    GrpRef.SetRange('X');
                    exit(YesNo(Ref.IsEmpty()));
                end;
            'refdeleteallnone', 'refdeleteall':
                begin
                    Ref.Open(Database::"REC FailRd Row");
                    GrpRef := Ref.Field(Other.FieldNo(Grp));
                    if How = 'refdeleteall' then
                        GrpRef.SetRange('Z')
                    else
                        GrpRef.SetRange('X');
                    Ref.DeleteAll();
                    exit('done');
                end;
            'setascending':
                begin
                    Other.SetAscending("Line No.", false);
                    exit(YesNo(Other.FindSet()));
                end;
            else
                Error('Unknown step read:%1.', How);
        end;
    end;

    [TryFunction]
    local procedure TryRelation(var Head: Record "REC FailRd Head"; LineNo: Integer)
    begin
        Head.Validate("Row Line No.", LineNo);
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Yes');
        exit('No');
    end;

    local procedure SetRow(var Row: Record "REC FailRd Row"; RowKey: Text)
    begin
        Row.Grp := CopyStr(RowKey.Split('/').Get(1), 1, MaxStrLen(Row.Grp));
        Evaluate(Row."Line No.", RowKey.Split('/').Get(2));
        Row.Body := CopyStr(RowKey, 1, MaxStrLen(Row.Body));
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailRd Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailRd Row";
    begin
        exit(Format(Stored.Count(), 0, 9));
    end;

    // Empties the table and ends the transaction.
    local procedure EmptyTable()
    var
        Row: Record "REC FailRd Row";
    begin
        Row.DeleteAll();
        Commit();
    end;
}
