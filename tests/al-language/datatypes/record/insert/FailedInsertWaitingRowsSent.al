// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-bulk-inserts
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 65310 to 65314, query 65310, helper codeunits 65310 and 65311
// local object: each cell needs a test codeunit of its own (see "One test" below), and the T cells need a table whose triggers write
// Probe (AL Runner issue 10598): a buffer takes a source row (NewRow := Row), its key is moved to a row that exists (T/10000), its guarded Insert
//   fails, and it is modified without a Find. Corpus pull requests 2275 and 2293 read it on BC 27.5, 28.5 and 29.0: when the target row was sent in one
//   insert batch with a later row (T/20000) and was not modified since, the Modify raises DB:RecordChanged; when the target is the last row of its
//   batch, or the transaction holds a LockTable of the table, it writes. Questions:
//   N  does a read that finds no row send the waiting rows, and a ModifyAll or DeleteAll that matches none?
//   H  do GetBySystemId, CountApprox, a FlowField, a Query, a descending read and a read through marks send them?
//   V  does it matter that the source row is read in descending order, through marks or by GetBySystemId?
//   F  do the fields of another record, taken by TransferFields, bring a version with them, so that the Modify writes?
//   T  does it matter that a trigger of the failed Insert or of the Modify writes?
//
// A cell is a sequence of steps, run from left to right:
//   S/10000           inserts the row with Grp S, Line No. 10000 and Body 'S/10000', as the statement Insert(). S/10000 is the source row,
//                     T/10000 the target row. All these steps use one record variable
//   twin              inserts a row into the other table "REC FailSnd Twin", which has the same fields; Body 'twin'
//   findset           reads S/10000 into Row (SetRange on Grp, FindSet), then NewRow := Row and NewRow.Grp := 'T'
//   source:X          the same with another read of S/10000: descending (Ascending(false)), marked (MarkedOnly) or systemid (GetBySystemId)
//   insert(true)      NewRow.Insert(true), its result used
//   transfer          NewRow.TransferFields(Row, false); transfer:row: from T/20000, read by Get; transfer:twin: from the row of step twin, read by Get
//   locktable         LockTable() of the table by another variable
//   modify(true)      NewRow.Modify(true)
//   read:X            a read or write by another variable, whose result is the reading `read`:
//     all               FindSet() and Next() to the end
//     isemptynone, countnone          IsEmpty() and Count() with a filter that no row matches
//     modifyallnone, deleteallnone    ModifyAll(Body, ...) and DeleteAll() with that filter
//     systemid, systemidnone          GetBySystemId of the row that the last step inserted, or of a new Guid
//     refsystemid, refsystemidnone    the same by RecordRef
//     countapprox       CountApprox(); its number is not asserted
//     flowfield         CalcFields of a Count FlowField over the T rows
//     query             a Query that counts the T rows
//     descending        Ascending(false) and FindSet()
//     marked            Mark(true) at the key S/10000 without a read of it, MarkedOnly(true) and FindSet()
//
// Why both places: a read between T/10000 and T/20000 (N1, H1) shows whether it sends the rows. If it does, T/10000 is the last row of its batch and the
//   Modify writes; if it does not, both rows go together at the next read and the Modify raises. A read after T/20000 (N1a, H1a) comes when
//   all rows wait, the usual order in application code. There it raises in both cases, unless the read changes something else.
// Readings: insert, read, modify|text and modify|code ('none' when it returned), stored (the Body of T/10000) and rows, read inside the asserterror when
//   the Modify returned and after its rollback when it raised; then the steps run a second time, and the versions are read in place of the Modify:
//   buffer version (NewRow against T/10000) and newest other row (the highest of the other rows against T/10000), as below, equal or above.
//   The T cells have no version readings.
// One test: each test codeunit has one test, so each cell starts in a transaction of its own under every test isolation. No test commits, and
//   every test empties its tables before it compares.
//
// MEASURED in run 49725788288 (head ffbc8a41) on BC 27.5, 28.5 and 29.0, identical on all three; every value was predicted before the run. The controls C1,
//   C2 and C3 repeat the cells A1, A3 and M3 of corpus pull request 2275, and T0 the cell Y2 of 2293. On master those are FailedInsert_A1_OneSource_TargetLast,
//   FailedInsert_A3_OneSource_OneRowAfter and FailedInsert_M3_FindSetBetween in FailedInsertTargetNotLast.al. They stay here as the controls of this file's
//   own tables and steps: an N or H cell only shows that its read sends the rows when C2 raises and C3 writes on the same tables.
//   What the cells show: each of these reads and bulk writes sends the waiting rows, in the N cells without a match; only the version that the
//   buffer itself holds counts, not how its source row was read nor where its other fields come from; and of the writes of a
//   trigger only one of the target row ends the "sent together".
//   raised = 'Sorry, we just updated this page. Reopen it, and try again.' with the code DB:RecordChanged
//       sequence                                                                                 Modify
//   C1  S/10000 T/10000 findset insert(true) transfer modify(true)                               written
//   C2  S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)                       raised
//   C3  S/10000 T/10000 read:all T/20000 findset insert(true) transfer modify(true)              written
//   N1  S/10000 T/10000 read:isemptynone T/20000 findset insert(true) transfer modify(true)      written
//   N1a S/10000 T/10000 T/20000 read:isemptynone findset insert(true) transfer modify(true)      raised
//   N2  S/10000 T/10000 read:countnone T/20000 findset insert(true) transfer modify(true)        written
//   N2a S/10000 T/10000 T/20000 read:countnone findset insert(true) transfer modify(true)        raised
//   N3  S/10000 T/10000 read:modifyallnone T/20000 findset insert(true) transfer modify(true)    written
//   N3a S/10000 T/10000 T/20000 read:modifyallnone findset insert(true) transfer modify(true)    raised
//   N4  S/10000 T/10000 read:deleteallnone T/20000 findset insert(true) transfer modify(true)    written
//   N4a S/10000 T/10000 T/20000 read:deleteallnone findset insert(true) transfer modify(true)    raised
//   N5  S/10000 T/10000 read:systemidnone T/20000 findset insert(true) transfer modify(true)     written
//   N5a S/10000 T/10000 T/20000 read:systemidnone findset insert(true) transfer modify(true)     raised
//   N6  S/10000 T/10000 read:refsystemidnone T/20000 findset insert(true) transfer modify(true)  written
//   N6a S/10000 T/10000 T/20000 read:refsystemidnone findset insert(true) transfer modify(true)  raised
//   H1  S/10000 T/10000 read:systemid T/20000 findset insert(true) transfer modify(true)         written
//   H1a S/10000 T/10000 T/20000 read:systemid findset insert(true) transfer modify(true)         raised
//   H2  S/10000 T/10000 read:refsystemid T/20000 findset insert(true) transfer modify(true)      written
//   H2a S/10000 T/10000 T/20000 read:refsystemid findset insert(true) transfer modify(true)      raised
//   H3  S/10000 T/10000 read:countapprox T/20000 findset insert(true) transfer modify(true)      written
//   H3a S/10000 T/10000 T/20000 read:countapprox findset insert(true) transfer modify(true)      raised
//   H4  S/10000 T/10000 read:flowfield T/20000 findset insert(true) transfer modify(true)        written
//   H4a S/10000 T/10000 T/20000 read:flowfield findset insert(true) transfer modify(true)        raised
//   H5  S/10000 T/10000 read:query T/20000 findset insert(true) transfer modify(true)            written
//   H5a S/10000 T/10000 T/20000 read:query findset insert(true) transfer modify(true)            raised
//   H6  S/10000 T/10000 read:descending T/20000 findset insert(true) transfer modify(true)       written
//   H6a S/10000 T/10000 T/20000 read:descending findset insert(true) transfer modify(true)       raised
//   H7  S/10000 T/10000 read:marked T/20000 findset insert(true) transfer modify(true)           written
//   H7a S/10000 T/10000 T/20000 read:marked findset insert(true) transfer modify(true)           raised
//   V1  S/10000 T/10000 T/20000 read:all source:descending insert(true) transfer modify(true)    raised
//   V2  S/10000 T/10000 T/20000 read:all source:marked insert(true) transfer modify(true)        raised
//   V3  S/10000 T/10000 T/20000 read:all source:systemid insert(true) transfer modify(true)      raised
//   F1  S/10000 T/10000 T/20000 findset insert(true) transfer:row modify(true)                   raised
//   F2  twin S/10000 T/10000 T/20000 findset insert(true) transfer:twin modify(true)             raised
//   F3  S/10000 T/10000 T/20000 findset transfer:row insert(true) modify(true)                   raised
//   F4  twin S/10000 T/10000 T/20000 findset transfer:twin insert(true) modify(true)             raised
//   F5  S/10000 T/10000 T/20000 locktable findset insert(true) transfer:row modify(true)         written, 'T/20000'
//   F6  twin S/10000 T/10000 T/20000 locktable findset insert(true) transfer:twin modify(true)   written, 'twin'
// The T cells insert S/10000, T/10000 and T/20000 into "REC FailSnd Trig", read S/10000 by FindSet, and run Insert(true) and Modify(true) without TransferFields:
//   T0  no trigger writes (control)                   raised
//   T1  OnInsert inserts a row of another table       raised
//   T2  OnInsert modifies T/20000                     raised
//   T3  OnInsert modifies T/10000                     written
//   T4  OnModify inserts a row of another table       raised
//   T5  OnModify modifies T/20000                     raised
//   T6  OnModify modifies T/10000                     written
// Not measured: a trigger that commits; a Commit between the read and the Modify in these cells; a Copy, a by-value parameter or RecordRef.GetTable for the
//   source row; a read of the source row through a RecordRef; rows with a given SystemId or inserted through a RecordRef; subscribers; another company.
//   Of the sending reads: a Get, a Find method or a TableRelation check that finds no row, a FlowField, Query or CountApprox over no row, a read through a
//   RecordRef other than GetBySystemId, and SetAscending.
// Object ids 65310 to 65314 (tables), 65310 (query), 65310 and 65311 (helper codeunits), 65420 to 65464 (test codeunits).
// BC versions: 27, 28, 29 by CI
table 65310 "REC FailSnd Row"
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

// The other table of the T cells.
table 65311 "REC FailSnd Side"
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

// The other table of the F cells, with the fields of "REC FailSnd Row".
table 65312 "REC FailSnd Twin"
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

// The FlowField of step read:flowfield. No test stores a row.
table 65313 "REC FailSnd Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Row Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("REC FailSnd Row" where(Grp = field("Code")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// A trigger writes what Act says, when Act starts with the name of the trigger.
table 65314 "REC FailSnd Trig"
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

    trigger OnInsert()
    begin
        RunAct('insert');
    end;

    trigger OnModify()
    begin
        RunAct('modify');
    end;

    local procedure RunAct(TriggerName: Text)
    var
        Side: Record "REC FailSnd Side";
    begin
        case Act of
            TriggerName + ' side':
                begin
                    Side."Code" := 'SIDE';
                    Side.Insert();
                end;
            TriggerName + ' row':
                ChangeRow(20000);
            TriggerName + ' target':
                ChangeRow(10000);
        end;
    end;

    local procedure ChangeRow(LineNo: Integer)
    var
        Other: Record "REC FailSnd Trig";
    begin
        Other.Get('T', LineNo);
        Other.Body := 'changed by trigger';
        Other.Modify();
    end;
}

query 65310 "REC FailSnd Row Count"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "REC FailSnd Row")
        {
            column(Grp; Grp) { }
            column(RowCount)
            {
                Method = Count;
            }
        }
    }
}

codeunit 65310 "REC FailSnd Cells"
{
    var
        ReadResult: Text;
        InsertResult: Text;
        NoErrorTxt: Label 'REC_FAILSND_NO_ERROR', Locked = true;

    /// <summary>Runs the steps of one cell and observes its readings. The last step is modify(true).</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    var
        Row: Record "REC FailSnd Row";
        NewRow: Record "REC FailSnd Row";
        Steps: List of [Text];
        Stored: Text;
        Rows: Text;
    begin
        Steps := Sequence.Split(' ');
        if Steps.Get(Steps.Count()) <> 'modify(true)' then
            Error('The last step of a cell is modify(true), not %1.', Steps.Get(Steps.Count()));
        Steps.RemoveAt(Steps.Count());

        RunSteps(Steps, Row, NewRow);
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
        EmptyTables();

        ObserveVersions(Observer, Steps);
        EmptyTables();
    end;

    // The second run of the steps, with new variables: the versions at the point where the first run called Modify.
    local procedure ObserveVersions(var Observer: Codeunit "Probe Observer"; Steps: List of [Text])
    var
        Row: Record "REC FailSnd Row";
        NewRow: Record "REC FailSnd Row";
        Target: Record "REC FailSnd Row";
        Other: Record "REC FailSnd Row";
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

    local procedure RunSteps(Steps: List of [Text]; var Row: Record "REC FailSnd Row"; var NewRow: Record "REC FailSnd Row")
    var
        Inserted: Record "REC FailSnd Row";
        Other: Record "REC FailSnd Row";
        Twin: Record "REC FailSnd Twin";
        Step: Text;
    begin
        InsertResult := '';
        ReadResult := 'none';
        foreach Step in Steps do
            case true of
                Step = 'twin':
                    begin
                        Twin.Grp := 'T';
                        Twin."Line No." := 10000;
                        Twin.Body := 'twin';
                        Twin.Insert();
                    end;
                Step = 'locktable':
                    Other.LockTable();
                Step = 'findset':
                    begin
                        Row.SetRange(Grp, 'S');
                        Row.FindSet();
                        TakeSource(Row, NewRow);
                    end;
                Step.StartsWith('source:'):
                    begin
                        ReadSource(Row, CopyStr(Step, StrLen('source:') + 1));
                        TakeSource(Row, NewRow);
                    end;
                Step.StartsWith('read:'):
                    ReadResult := ReadStep(Inserted, CopyStr(Step, StrLen('read:') + 1));
                Step = 'insert(true)':
                    if NewRow.Insert(true) then
                        InsertResult := 'done'
                    else
                        InsertResult := 'failed';
                Step = 'transfer':
                    NewRow.TransferFields(Row, false);
                Step = 'transfer:row':
                    begin
                        Other.Get('T', 20000);
                        NewRow.TransferFields(Other, false);
                    end;
                Step = 'transfer:twin':
                    begin
                        Twin.Get('T', 10000);
                        NewRow.TransferFields(Twin, false);
                    end;
                else begin
                    SetRow(Inserted, Step);
                    Inserted.Insert();
                end;
            end;
    end;

    local procedure TakeSource(var Row: Record "REC FailSnd Row"; var NewRow: Record "REC FailSnd Row")
    begin
        NewRow := Row;
        NewRow.Grp := 'T';
    end;

    local procedure ReadSource(var Row: Record "REC FailSnd Row"; How: Text)
    var
        Found: Record "REC FailSnd Row";
    begin
        case How of
            'descending':
                begin
                    Row.SetRange(Grp, 'S');
                    Row.Ascending(false);
                    Row.FindSet();
                end;
            'marked':
                FindMarked(Row);
            'systemid':
                begin
                    Found.Get('S', 10000);
                    Row.GetBySystemId(Found.SystemId);
                end;
            else
                Error('Unknown step source:%1.', How);
        end;
    end;

    // One statement or loop on the table by a variable of its own. Inserted is the variable of the last inserted row.
    local procedure ReadStep(var Inserted: Record "REC FailSnd Row"; How: Text): Text
    var
        Other: Record "REC FailSnd Row";
        Head: Record "REC FailSnd Head";
        Counted: Query "REC FailSnd Row Count";
        Ref: RecordRef;
        Approximate: Integer;
    begin
        case How of
            'all':
                begin
                    Other.FindSet();
                    repeat
                    until Other.Next() = 0;
                    exit('Yes');
                end;
            'isemptynone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(YesNo(Other.IsEmpty()));
                end;
            'countnone':
                begin
                    Other.SetRange(Grp, 'X');
                    exit(Format(Other.Count(), 0, 9));
                end;
            'modifyallnone':
                begin
                    Other.SetRange(Grp, 'X');
                    Other.ModifyAll(Body, 'all');
                    exit('done');
                end;
            'deleteallnone':
                begin
                    Other.SetRange(Grp, 'X');
                    Other.DeleteAll();
                    exit('done');
                end;
            'systemid':
                exit(YesNo(Other.GetBySystemId(Inserted.SystemId)));
            'systemidnone':
                exit(YesNo(Other.GetBySystemId(CreateGuid())));
            'refsystemid':
                begin
                    Ref.Open(Database::"REC FailSnd Row");
                    exit(YesNo(Ref.GetBySystemId(Inserted.SystemId)));
                end;
            'refsystemidnone':
                begin
                    Ref.Open(Database::"REC FailSnd Row");
                    exit(YesNo(Ref.GetBySystemId(CreateGuid())));
                end;
            'countapprox':
                begin
                    Approximate := Other.CountApprox();
                    if Approximate < 0 then
                        exit('below zero');
                    exit('done');
                end;
            'flowfield':
                begin
                    Head."Code" := 'T';
                    Head.CalcFields("Row Count");
                    exit(Format(Head."Row Count", 0, 9));
                end;
            'query':
                begin
                    Counted.SetRange(Grp, 'T');
                    Counted.Open();
                    if not Counted.Read() then
                        exit('no row');
                    exit(Format(Counted.RowCount, 0, 9));
                end;
            'descending':
                begin
                    Other.Ascending(false);
                    exit(YesNo(Other.FindSet()));
                end;
            'marked':
                exit(YesNo(FindMarked(Other)));
            else
                Error('Unknown step read:%1.', How);
        end;
    end;

    // Marks S/10000 by its key, without a read, and finds it through the mark.
    local procedure FindMarked(var Row: Record "REC FailSnd Row"): Boolean
    begin
        SetRow(Row, 'S/10000');
        Row.Mark(true);
        Row.MarkedOnly(true);
        exit(Row.FindSet());
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Yes');
        exit('No');
    end;

    local procedure SetRow(var Row: Record "REC FailSnd Row"; RowKey: Text)
    begin
        Row.Grp := CopyStr(RowKey.Split('/').Get(1), 1, MaxStrLen(Row.Grp));
        Evaluate(Row."Line No.", RowKey.Split('/').Get(2));
        Row.Body := CopyStr(RowKey, 1, MaxStrLen(Row.Body));
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailSnd Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailSnd Row";
    begin
        exit(Format(Stored.Count(), 0, 9));
    end;

    local procedure EmptyTables()
    var
        Row: Record "REC FailSnd Row";
        Twin: Record "REC FailSnd Twin";
    begin
        Row.DeleteAll();
        Twin.DeleteAll();
    end;
}

codeunit 65311 "REC FailSnd Trig Cells"
{
    var
        InsertedRow: Record "REC FailSnd Trig";
        NoErrorTxt: Label 'REC_FAILSND_NO_ERROR', Locked = true;

    /// <summary>Runs one T cell. Act says which trigger writes what.</summary>
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Act: Text)
    var
        Row: Record "REC FailSnd Trig";
        NewRow: Record "REC FailSnd Trig";
        Side: Record "REC FailSnd Side";
        Stored: Text;
        Rows: Text;
    begin
        InsertRow('S', 10000);
        InsertRow('T', 10000);
        InsertRow('T', 20000);
        Row.SetRange(Grp, 'S');
        Row.FindSet();
        NewRow := Row;
        NewRow.Grp := 'T';
        NewRow.Act := CopyStr(Act, 1, MaxStrLen(NewRow.Act));
        if NewRow.Insert(true) then
            Observer.Observe('insert', 'done')
        else
            Observer.Observe('insert', 'failed');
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
        Side.DeleteAll();
    end;

    // The variable of all three Inserts is a global, so that they are the statements of one variable, as in the other cells.
    local procedure InsertRow(Grp: Code[10]; LineNo: Integer)
    begin
        InsertedRow.Grp := Grp;
        InsertedRow."Line No." := LineNo;
        InsertedRow.Body := CopyStr(Grp + '/' + Format(LineNo, 0, 9), 1, MaxStrLen(InsertedRow.Body));
        InsertedRow.Insert();
    end;

    local procedure StoredTarget(): Text
    var
        Stored: Record "REC FailSnd Trig";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure RowCount(): Text
    var
        Stored: Record "REC FailSnd Trig";
    begin
        exit(Format(Stored.Count(), 0, 9));
    end;
}

codeunit 65420 "REC FailSnd C1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_C1_Control_TargetLast()
    // CLAIM: C1, the steps S/10000 T/10000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '2');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'below');
        Observer.Verify();
    end;
}

codeunit 65421 "REC FailSnd C2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_C2_Control_RowAfter()
    // CLAIM: C2, the steps S/10000 T/10000 T/20000 findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65422 "REC FailSnd C3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_C3_Control_ReadBetween()
    // CLAIM: C3, the steps S/10000 T/10000 read:all T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:all T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65423 "REC FailSnd N1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N1_IsEmptyOfNoRow_Between()
    // CLAIM: N1, the steps S/10000 T/10000 read:isemptynone T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:isemptynone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65424 "REC FailSnd N1a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N1a_IsEmptyOfNoRow_After()
    // CLAIM: N1a, the steps S/10000 T/10000 T/20000 read:isemptynone findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:isemptynone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65425 "REC FailSnd N2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N2_CountOfNoRow_Between()
    // CLAIM: N2, the steps S/10000 T/10000 read:countnone T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:countnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '0');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65426 "REC FailSnd N2a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N2a_CountOfNoRow_After()
    // CLAIM: N2a, the steps S/10000 T/10000 T/20000 read:countnone findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:countnone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '0');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65427 "REC FailSnd N3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N3_ModifyAllOfNoRow_Between()
    // CLAIM: N3, the steps S/10000 T/10000 read:modifyallnone T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:modifyallnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65428 "REC FailSnd N3a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N3a_ModifyAllOfNoRow_After()
    // CLAIM: N3a, the steps S/10000 T/10000 T/20000 read:modifyallnone findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:modifyallnone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65429 "REC FailSnd N4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N4_DeleteAllOfNoRow_Between()
    // CLAIM: N4, the steps S/10000 T/10000 read:deleteallnone T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:deleteallnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65430 "REC FailSnd N4a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N4a_DeleteAllOfNoRow_After()
    // CLAIM: N4a, the steps S/10000 T/10000 T/20000 read:deleteallnone findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:deleteallnone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65431 "REC FailSnd N5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N5_GetBySystemIdOfNoRow_Between()
    // CLAIM: N5, the steps S/10000 T/10000 read:systemidnone T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:systemidnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65432 "REC FailSnd N5a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N5a_GetBySystemIdOfNoRow_After()
    // CLAIM: N5a, the steps S/10000 T/10000 T/20000 read:systemidnone findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:systemidnone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65433 "REC FailSnd N6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N6_RecordRefGetBySystemIdOfNoRow_Between()
    // CLAIM: N6, the steps S/10000 T/10000 read:refsystemidnone T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:refsystemidnone T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65434 "REC FailSnd N6a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_N6a_RecordRefGetBySystemIdOfNoRow_After()
    // CLAIM: N6a, the steps S/10000 T/10000 T/20000 read:refsystemidnone findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:refsystemidnone findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'No');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65435 "REC FailSnd H1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H1_GetBySystemId_Between()
    // CLAIM: H1, the steps S/10000 T/10000 read:systemid T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:systemid T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65436 "REC FailSnd H1a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H1a_GetBySystemId_After()
    // CLAIM: H1a, the steps S/10000 T/10000 T/20000 read:systemid findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:systemid findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65437 "REC FailSnd H2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H2_RecordRefGetBySystemId_Between()
    // CLAIM: H2, the steps S/10000 T/10000 read:refsystemid T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:refsystemid T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65438 "REC FailSnd H2a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H2a_RecordRefGetBySystemId_After()
    // CLAIM: H2a, the steps S/10000 T/10000 T/20000 read:refsystemid findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:refsystemid findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65439 "REC FailSnd H3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H3_CountApprox_Between()
    // CLAIM: H3, the steps S/10000 T/10000 read:countapprox T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:countapprox T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65440 "REC FailSnd H3a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H3a_CountApprox_After()
    // CLAIM: H3a, the steps S/10000 T/10000 T/20000 read:countapprox findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:countapprox findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'done');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65441 "REC FailSnd H4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H4_FlowField_Between()
    // CLAIM: H4, the steps S/10000 T/10000 read:flowfield T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:flowfield T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '1');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65442 "REC FailSnd H4a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H4a_FlowField_After()
    // CLAIM: H4a, the steps S/10000 T/10000 T/20000 read:flowfield findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:flowfield findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '2');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65443 "REC FailSnd H5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H5_Query_Between()
    // CLAIM: H5, the steps S/10000 T/10000 read:query T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:query T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '1');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65444 "REC FailSnd H5a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H5a_Query_After()
    // CLAIM: H5a, the steps S/10000 T/10000 T/20000 read:query findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:query findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', '2');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65445 "REC FailSnd H6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H6_FindSetDescending_Between()
    // CLAIM: H6, the steps S/10000 T/10000 read:descending T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:descending T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65446 "REC FailSnd H6a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H6a_FindSetDescending_After()
    // CLAIM: H6a, the steps S/10000 T/10000 T/20000 read:descending findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:descending findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65447 "REC FailSnd H7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H7_FindSetMarkedOnly_Between()
    // CLAIM: H7, the steps S/10000 T/10000 read:marked T/20000 findset insert(true) transfer modify(true): the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 read:marked T/20000 findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65448 "REC FailSnd H7a"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_H7a_FindSetMarkedOnly_After()
    // CLAIM: H7a, the steps S/10000 T/10000 T/20000 read:marked findset insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:marked findset insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65449 "REC FailSnd V1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_V1_SourceDescending()
    // CLAIM: V1, the steps S/10000 T/10000 T/20000 read:all source:descending insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:all source:descending insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65450 "REC FailSnd V2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_V2_SourceMarkedOnly()
    // CLAIM: V2, the steps S/10000 T/10000 T/20000 read:all source:marked insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:all source:marked insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65451 "REC FailSnd V3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_V3_SourceGetBySystemId()
    // CLAIM: V3, the steps S/10000 T/10000 T/20000 read:all source:systemid insert(true) transfer modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 read:all source:systemid insert(true) transfer modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'Yes');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65452 "REC FailSnd F1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_F1_FieldsOfOtherRow_After()
    // CLAIM: F1, the steps S/10000 T/10000 T/20000 findset insert(true) transfer:row modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset insert(true) transfer:row modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65453 "REC FailSnd F2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_F2_FieldsOfOtherTable_After()
    // CLAIM: F2, the steps twin S/10000 T/10000 T/20000 findset insert(true) transfer:twin modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'twin S/10000 T/10000 T/20000 findset insert(true) transfer:twin modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65454 "REC FailSnd F3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_F3_FieldsOfOtherRow_Before()
    // CLAIM: F3, the steps S/10000 T/10000 T/20000 findset transfer:row insert(true) modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 findset transfer:row insert(true) modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65455 "REC FailSnd F4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_F4_FieldsOfOtherTable_Before()
    // CLAIM: F4, the steps twin S/10000 T/10000 T/20000 findset transfer:twin insert(true) modify(true): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'twin S/10000 T/10000 T/20000 findset transfer:twin insert(true) modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65456 "REC FailSnd F5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_F5_FieldsOfOtherRow_LockTable()
    // CLAIM: F5, the steps S/10000 T/10000 T/20000 locktable findset insert(true) transfer:row modify(true): the Modify(true) writes the row and stores the Body 'T/20000'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'S/10000 T/10000 T/20000 locktable findset insert(true) transfer:row modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'T/20000');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65457 "REC FailSnd F6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_F6_FieldsOfOtherTable_LockTable()
    // CLAIM: F6, the steps twin S/10000 T/10000 T/20000 locktable findset insert(true) transfer:twin modify(true): the Modify(true) writes the row and stores the Body 'twin'.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Cells";
    begin
        Cells.ObserveCell(Observer, 'twin S/10000 T/10000 T/20000 locktable findset insert(true) transfer:twin modify(true)');
        Observer.Expect('insert', 'failed');
        Observer.Expect('read', 'none');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'twin');
        Observer.Expect('rows', '3');
        Observer.Expect('buffer version', 'below');
        Observer.Expect('newest other row', 'above');
        Observer.Verify();
    end;
}

codeunit 65458 "REC FailSnd T0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T0_Triggers_Control()
    // CLAIM: T0, the T cell where no trigger writes (control): the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'none');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 65459 "REC FailSnd T1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T1_OnInsertWritesOtherTable()
    // CLAIM: T1, the T cell where OnInsert inserts a row of another table: the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'insert side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 65460 "REC FailSnd T2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T2_OnInsertWritesOtherRow()
    // CLAIM: T2, the T cell where OnInsert modifies T/20000: the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'insert row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 65461 "REC FailSnd T3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T3_OnInsertWritesTarget()
    // CLAIM: T3, the T cell where OnInsert modifies T/10000: the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'insert target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;
}

codeunit 65462 "REC FailSnd T4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T4_OnModifyWritesOtherTable()
    // CLAIM: T4, the T cell where OnModify inserts a row of another table: the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'modify side');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 65463 "REC FailSnd T5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T5_OnModifyWritesOtherRow()
    // CLAIM: T5, the T cell where OnModify modifies T/20000: the Modify(true) raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'modify row');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'Sorry, we just updated this page. Reopen it, and try again.');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}

codeunit 65464 "REC FailSnd T6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsertSend_T6_OnModifyWritesTarget()
    // CLAIM: T6, the T cell where OnModify modifies T/10000: the Modify(true) writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC FailSnd Trig Cells";
    begin
        Cells.ObserveCell(Observer, 'modify target');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;
}
