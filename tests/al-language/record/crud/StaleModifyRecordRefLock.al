// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-locktable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 64625 and 64626, helper codeunit 64628
// local object: the cells need a table that nothing else writes or locks; each F cell needs a test codeunit of its own (see there)
// Probe (AL Runner issue 10598): does RecordRef.LockTable let a write through an old buffer pass, as Record.LockTable does?
//
// S cells. A variable inserts a row, another variable modifies it, Commit, then the steps, then Modify(false) through the first variable. Without
//   a step the Modify raises DB:RecordChanged, after a Record.LockTable of the table it writes (RU_Stale_InsertBuffer_* of TestRecordStaleBufferWrite.al).
//   S0  no step                                                              control
//   S1  Record.LockTable of the table                                        control
//   S2  Record.LockTable of another table, then Record.LockTable of the table   control
//   S3  an Insert into another table, then Record.LockTable of the table        control
//   S4  Record.LockTable of another table alone                              control
//   S5  RecordRef.LockTable of the table
//   S6  Record.LockTable of another table, then RecordRef.LockTable of the table
//   S7  an Insert into another table, then RecordRef.LockTable of the table
// F cells, the failed Insert of corpus pull request 2275: one variable inserts S/10000, T/10000 and T/20000, a lock, S/10000 is read by FindSet, NewRow := Row,
//   NewRow.Grp := 'T', NewRow.Insert(true) fails with its result used, TransferFields(Row, false), Modify(true). Without a lock the Modify raises
//   DB:RecordChanged, after a Record.LockTable it writes. No F cell commits, and each is the only test of its codeunit, so it starts in a transaction of its own.
//   F0  no lock                                                              control
//   F1  Record.LockTable of the table                                        control
//   F2  RecordRef.LockTable of the table
// MEASURED in run 49728139463 (head 5498a987) on BC 27.5, 28.5 and 29.0, identical on all three; every value was predicted before the run.
//   Only comments changed in this file since that run.
//   RecordRef.LockTable counts as Record.LockTable: S0, S4 and F0 raise DB:RecordChanged, every other cell writes the row.
// Not measured: a RecordRef on another company or from GetTable, a lock after the failed Insert, a Delete, a Rename.
// Object ids 64625 and 64626 (tables), 64627 to 64631 (codeunits).
// No Initialize(): the helper cleans on purpose. ObserveStaleWrite empties both tables (EmptyTables) before the cell's rows are written and again
//   at its end, and commits that. An F cell does not empty the tables first: a DeleteAll would put one more write of the table before the lock,
//   a shape the measured run did not have. It needs none: it empties the tables at its end, and a row left by another test makes
//   InsertRows' Insert() raise, so the cell fails and cannot read a wrong value.
// Names: <Shape>_<cell>_<steps>. Each test's CLAIM line states the outcome (raises or writes), so the names stay those of the cited run.
// The controls S0 to S4, F0 and F1 repeat shapes pinned elsewhere (RU_Stale_InsertBuffer_* of TestRecordStaleBufferWrite.al, corpus pull request
//   2275) on purpose: they run on this file's tables in the same run as the RecordRef cells, so each RecordRef cell has its control in the file.
// BC versions: 27, 28, 29 by CI
table 64625 "REC RefLk Row"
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

// The other table of S2, S3, S4, S6 and S7.
table 64626 "REC RefLk Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 64627 "REC RefLk Stale Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure StaleInsertBuffer_S0_NothingBetween()
    // CLAIM: with no step after the commit, Modify(false) through the old buffer raises DB:RecordChanged and the row keeps the other variable's value.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, '');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S1_RecordLock()
    // CLAIM: after Record.LockTable of the table, Modify(false) through the old buffer writes its value.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'lock');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S2_OtherTableLocked_RecordLock()
    // CLAIM: Record.LockTable of another table, then of the table, lets Modify(false) through the old buffer write its value.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'lockside lock');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S3_OtherTableWritten_RecordLock()
    // CLAIM: an Insert into another table, then Record.LockTable of the table, lets Modify(false) through the old buffer write its value.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'side lock');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S4_OtherTableLocked()
    // CLAIM: Record.LockTable of another table alone does not let Modify(false) through the old buffer: DB:RecordChanged, the row is unchanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'lockside');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'other');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S5_RecordRefLock()
    // CLAIM: RecordRef.LockTable of the table lets Modify(false) through the old buffer write its value, as Record.LockTable does.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'lockref');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S6_OtherTableLocked_RecordRefLock()
    // CLAIM: Record.LockTable of another table, then RecordRef.LockTable of the table, lets Modify(false) through the old buffer write its value.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'lockside lockref');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;

    [Test]
    procedure StaleInsertBuffer_S7_OtherTableWritten_RecordRefLock()
    // CLAIM: an Insert into another table, then RecordRef.LockTable of the table, lets Modify(false) through the old buffer write its value.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveStaleWrite(Observer, 'side lockref');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'stale');
        Observer.Verify();
    end;
}

codeunit 64628 "REC RefLk Cells"
{
    var
        NoErrorTxt: Label 'REC_REFLK_NO_ERROR', Locked = true;

    /// <summary>One S cell: the steps, then Modify(false) through the buffer of the first variable.</summary>
    procedure ObserveStaleWrite(var Observer: Codeunit "Probe Observer"; Steps: Text)
    var
        Row: Record "REC RefLk Row";
        Writer: Record "REC RefLk Row";
        Step: Text;
        Stored: Text;
    begin
        EmptyTables();
        Row.Grp := 'T';
        Row."Line No." := 10000;
        Row.Body := 'start';
        Row.Insert(false);
        Writer.Get('T', 10000);
        Writer.Body := 'other';
        Writer.Modify(false);
        Commit();
        foreach Step in Steps.Split(' ') do
            RunStep(Step);
        Row.Body := 'stale';
        asserterror begin
            Row.Modify(false);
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
        Commit();
    end;

    /// <summary>One F cell: the failed Insert with the lock step Lock before the read of the source row.</summary>
    procedure ObserveFailedInsert(var Observer: Codeunit "Probe Observer"; Lock: Text)
    var
        Row: Record "REC RefLk Row";
        NewRow: Record "REC RefLk Row";
        Stored: Text;
    begin
        InsertRows();
        RunStep(Lock);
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

    // The three rows by one variable, as the statement Insert().
    local procedure InsertRows()
    var
        Row: Record "REC RefLk Row";
    begin
        InsertRow(Row, 'S', 10000);
        InsertRow(Row, 'T', 10000);
        InsertRow(Row, 'T', 20000);
    end;

    local procedure InsertRow(var Row: Record "REC RefLk Row"; Grp: Code[10]; LineNo: Integer)
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := CopyStr(StrSubstNo('%1/%2', Grp, Format(LineNo, 0, 9)), 1, MaxStrLen(Row.Body));
        Row.Insert();
    end;

    local procedure RunStep(Step: Text)
    var
        Any: Record "REC RefLk Row";
        Side: Record "REC RefLk Side";
        Ref: RecordRef;
    begin
        if Step = '' then
            exit;
        case Step of
            'lock':
                Any.LockTable();
            'lockref':
                begin
                    Ref.Open(Database::"REC RefLk Row");
                    Ref.LockTable();
                end;
            'lockside':
                Side.LockTable();
            'side':
                begin
                    Side."No." := 1;
                    Side.Insert(false);
                end;
            else
                Error('Unknown step %1.', Step);
        end;
    end;

    local procedure StoredBody(): Text
    var
        Stored: Record "REC RefLk Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure EmptyTables()
    var
        Row: Record "REC RefLk Row";
        Side: Record "REC RefLk Side";
    begin
        Row.DeleteAll();
        Side.DeleteAll();
    end;
}

codeunit 64629 "REC RefLk F0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_F0_NoLock()
    // CLAIM: without a lock, Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveFailedInsert(Observer, '');
        Observer.Expect('insert', 'failed');
        Observer.Expect('write|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;
}

codeunit 64630 "REC RefLk F1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_F1_RecordLock()
    // CLAIM: after Record.LockTable of the table, Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveFailedInsert(Observer, 'lock');
        Observer.Expect('insert', 'failed');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;
}

codeunit 64631 "REC RefLk F2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FailedInsert_F2_RecordRefLock()
    // CLAIM: after RecordRef.LockTable of the table, Modify(true) after the failed Insert writes the row, as with Record.LockTable.
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "REC RefLk Cells";
    begin
        Cells.ObserveFailedInsert(Observer, 'lockref');
        Observer.Expect('insert', 'failed');
        Observer.Expect('write|code', 'none');
        Observer.Expect('stored', 'S/10000');
        Observer.Verify();
    end;
}
