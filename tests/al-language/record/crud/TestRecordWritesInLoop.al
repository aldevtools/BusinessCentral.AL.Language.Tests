// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-al-database-methods-and-performance-on-server
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessioninformation/sessioninformation-sqlstatementsexecuted-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); own objects 57171..57174
// local object: the tests commit.
// Area: how often a FindSet loop reads its rows again when every row of the loop is followed by a write.
//   Cells: loops over 2 and 20 rows, one write per row: Modify and Delete through the looping record, a var parameter, a by-value parameter,
//   a second record variable (:=, Copy, Get) and a RecordRef (GetTable, and a RecordRef that is the looping record); Insert into the same
//   table, outside the filter of the loop and inside it, behind and ahead of the loop; an Insert into another table and into a temporary
//   record; and no write as the control.
//   The filter of the loop ends after the key of the last row, except in the cell for a filter that ends at it.
//   Value: the statements Next sends, "first Next/all later Nexts". What the write itself costs is not counted.
//   Longer loops: with 60 or 100 rows and a Modify of the looping record, Next number 51 sent one more statement.
//   Order: after loops that read again for every row, or after short loops, the next loop that writes through the looping record can send one
//   more statement; the loop after it does not. FindSet and FindSet(true) do this independently of each other. Both were the same on BC
//   27.2, 28.5 and 29.1 and are not asserted. Check runs an ordinary loop before each measurement, so that the values do not depend on
//   what ran before.
// Neighbors: TestRecordPartialLoopLoads.al (Next after a load in a partial record).
// BC versions: 27, 28, 29

table 57171 "REC LoopWrite Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 57172 "REC LoopWrite Other"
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

codeunit 57173 "REC LoopWrite Callee"
{
    procedure ModifyByValue(LoopRow: Record "REC LoopWrite Row")
    begin
        LoopRow.Name := 'changed';
        LoopRow.Modify();
    end;

    procedure ModifyByVar(var LoopRow: Record "REC LoopWrite Row")
    begin
        LoopRow.Name := 'changed';
        LoopRow.Modify();
    end;

    procedure DeleteByValue(LoopRow: Record "REC LoopWrite Row")
    begin
        LoopRow.Delete();
    end;

    procedure DeleteByVar(var LoopRow: Record "REC LoopWrite Row")
    begin
        LoopRow.Delete();
    end;
}

codeunit 57174 "REC LoopWrite Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Callee: Codeunit "REC LoopWrite Callee";
        Observer: Codeunit "Probe Observer";

    // CLAIM: Next sends no statement when the loop writes nothing, or writes only to another table or to a temporary record: the one
    // statement of FindSet reads all rows (loops of up to 20 rows).
    [Test]
    procedure Record_Next_NoWriteToTheTableInLoop_ReadsOnce()
    begin
        Initialize();
        Observer.Observe('FindSet of 20 rows', FindSetStatements());
        Observer.Expect('FindSet of 20 rows', '1');
        Check('none', '0/0', '0/0');
        Check('insert other table', '0/0', '0/0');
        Check('insert temporary', '0/0', '0/0');
        Observer.Verify();
    end;

    // CLAIM: Modify of the looping record makes the first Next read the rows again; later Nexts send nothing (loops of up to 20 rows). It is
    // the same through a var parameter, after FindSet(true) and with a RecordRef as the looping record.
    [Test]
    procedure Record_Next_ModifyLoopingRecord_ReadsAgainOnce()
    begin
        Initialize();
        Check('modify', '1/0', '1/0');
        Check('modify var', '1/0', '1/0');
        Check('modify FindSet(true)', '1/0', '1/0');
        Check('modify looping RecordRef', '1/0', '1/0');
        Observer.Verify();
    end;

    // CLAIM: Modify of a copy of the looping record makes every Next read the rows again. A copy is a by-value parameter, a second variable
    // filled by :=, Copy or Get, and a RecordRef filled by GetTable.
    [Test]
    procedure Record_Next_ModifyCopyOfLoopingRecord_ReadsAgainForEveryRow()
    begin
        Initialize();
        Check('modify by value', '1/1', '1/19');
        Check('modify :=', '1/1', '1/19');
        Check('modify Copy', '1/1', '1/19');
        Check('modify Get', '1/1', '1/19');
        Check('modify GetTable', '1/1', '1/19');
        Observer.Verify();
    end;

    // CLAIM: when the filter ends at the key of the last row, the Next after that row reads nothing.
    [Test]
    procedure Record_Next_FilterEndsAtTheLastRow_LastNextReadsNothing()
    begin
        Initialize();
        Check('modify by value, filter to the last row', '1/0', '1/18');
        Observer.Verify();
    end;

    // CLAIM: Delete of the looping record makes the first Next read the rows again; later Nexts send nothing (loops of up to 20 rows).
    [Test]
    procedure Record_Next_DeleteLoopingRecord_ReadsAgainOnce()
    begin
        Initialize();
        Check('delete', '1/0', '1/0');
        Check('delete var', '1/0', '1/0');
        Check('delete looping RecordRef', '1/0', '1/0');
        Observer.Verify();
    end;

    // CLAIM: Delete of a copy of the looping record makes every Next read the rows again.
    [Test]
    procedure Record_Next_DeleteCopyOfLoopingRecord_ReadsAgainForEveryRow()
    begin
        Initialize();
        Check('delete by value', '1/1', '1/19');
        Check('delete :=', '1/1', '1/19');
        Check('delete Copy', '1/1', '1/19');
        Check('delete GetTable', '1/1', '1/19');
        Observer.Verify();
    end;

    // CLAIM: Insert into the table of the loop makes every Next read the rows again, for a new row outside the filter of the loop and for one
    // inside it that the loop has already passed.
    [Test]
    procedure Record_Next_InsertIntoSameTableInLoop_ReadsAgainForEveryRow()
    begin
        Initialize();
        Check('insert outside', '1/1', '1/19');
        Check('insert behind', '1/1', '1/19');
        Observer.Verify();
    end;

    // CLAIM: a new row inside the filter and ahead of the loop is read by the loop: Next reads the rows again after every Insert.
    [Test]
    procedure Record_Next_InsertAheadInLoop_LoopReadsTheNewRow()
    begin
        Initialize();
        Check('insert ahead', '1/1', '1/19');
        Observer.Verify();
    end;

    // CLAIM: an Insert whose result is not used is buffered, and every Next sends it as one more statement before it reads the rows again.
    [Test]
    procedure Record_Next_BufferedInsertIntoSameTableInLoop_SendsTheInsert()
    begin
        Initialize();
        Check('insert outside buffered', '2/2', '2/38');
        Observer.Verify();
    end;

    // Runs every write once without counting it: the first call ever of a codeunit on a server costs one statement of its own.
    local procedure Initialize()
    var
        Write: Text;
    begin
        foreach Write in Writes() do
            NextStatements(Write, 1);
        DeleteRows();
    end;

    local procedure Writes(): List of [Text]
    var
        AllWrites: Text;
    begin
        AllWrites :=
            'none;insert other table;insert temporary;insert outside;insert outside buffered;insert behind;insert ahead;' +
            'modify;modify var;modify FindSet(true);modify looping RecordRef;modify by value;' +
            'modify by value, filter to the last row;modify :=;modify Copy;modify Get;modify GetTable;' +
            'delete;delete var;delete looping RecordRef;delete by value;delete :=;delete Copy;delete GetTable';
        exit(AllWrites.Split(';'));
    end;

    local procedure Check(Write: Text; TwoRows: Text; TwentyRows: Text)
    begin
        RunOrdinaryLoop(Write);
        Observer.Observe(Write + ' 2 rows', NextStatements(Write, 2));
        RunOrdinaryLoop(Write);
        Observer.Observe(Write + ' 20 rows', NextStatements(Write, 20));
        Observer.Expect(Write + ' 2 rows', TwoRows);
        Observer.Expect(Write + ' 20 rows', TwentyRows);
    end;

    // Resets what earlier loops left behind (see Order in the header). FindSet and FindSet(true) each need a loop of their own kind.
    local procedure RunOrdinaryLoop(Write: Text)
    begin
        if Write.EndsWith('FindSet(true)') then
            NextStatements('modify FindSet(true)', 20)
        else
            NextStatements('modify', 20);
    end;

    local procedure FindSetStatements(): Text
    var
        LoopRow: Record "REC LoopWrite Row";
        Before: BigInteger;
    begin
        Seed(20);
        SelectLatestVersion();
        Before := SessionInformation.SqlStatementsExecuted();
        LoopRow.FindSet();
        exit(Format(SessionInformation.SqlStatementsExecuted() - Before));
    end;

    // Raises when the loop does not see every row once or a write is missing afterwards.
    local procedure NextStatements(Write: Text; RowCount: Integer): Text
    var
        LoopRow: Record "REC LoopWrite Row";
        LoopRecordRef: RecordRef;
        Before: BigInteger;
        FirstNext: BigInteger;
        LaterNexts: BigInteger;
        RowNo: Integer;
        StepsMoved: Integer;
    begin
        Seed(RowCount);
        SelectLatestVersion();
        LoopRow.SetRange(Id, 0, 10 * RowCount + 5);
        if Write.EndsWith('filter to the last row') then
            LoopRow.SetRange(Id, 0, 10 * RowCount);
        LoopRecordRef.GetTable(LoopRow);
        case true of
            Write.EndsWith('looping RecordRef'):
                LoopRecordRef.FindSet();
            Write.EndsWith('FindSet(true)'):
                LoopRow.FindSet(true);
            else
                LoopRow.FindSet();
        end;
        repeat
            RowNo += 1;
            if Write.EndsWith('looping RecordRef') then begin
                CheckRow(Write, RowNo, LoopRecordRef.Field(1).Value());
                WriteRecordRef(Write, LoopRecordRef);
                Before := SessionInformation.SqlStatementsExecuted();
                StepsMoved := LoopRecordRef.Next();
            end else begin
                CheckRow(Write, RowNo, LoopRow.Id);
                WriteRow(Write, LoopRow);
                Before := SessionInformation.SqlStatementsExecuted();
                StepsMoved := LoopRow.Next();
            end;
            if RowNo = 1 then
                FirstNext := SessionInformation.SqlStatementsExecuted() - Before
            else
                LaterNexts += SessionInformation.SqlStatementsExecuted() - Before;
        until StepsMoved = 0;
        CheckWrites(Write, RowNo, RowCount);
        Commit();
        exit(Format(FirstNext) + '/' + Format(LaterNexts));
    end;

    local procedure WriteRow(Write: Text; var LoopRow: Record "REC LoopWrite Row")
    var
        OtherRow: Record "REC LoopWrite Other";
        SecondRow: Record "REC LoopWrite Row";
        TempRow: Record "REC LoopWrite Row" temporary;
        SecondRecordRef: RecordRef;
    begin
        case Write of
            'none':
                ;
            'insert other table':
                begin
                    OtherRow.Id := LoopRow.Id;
                    OtherRow.Insert();
                end;
            'insert temporary':
                begin
                    TempRow := LoopRow;
                    TempRow.Insert();
                end;
            'modify', 'modify FindSet(true)':
                begin
                    LoopRow.Name := 'changed';
                    LoopRow.Modify();
                end;
            'modify var':
                Callee.ModifyByVar(LoopRow);
            'modify by value', 'modify by value, filter to the last row':
                Callee.ModifyByValue(LoopRow);
            'modify :=':
                begin
                    SecondRow := LoopRow;
                    SecondRow.Name := 'changed';
                    SecondRow.Modify();
                end;
            'modify Copy':
                begin
                    SecondRow.Copy(LoopRow);
                    SecondRow.Name := 'changed';
                    SecondRow.Modify();
                end;
            'modify Get':
                begin
                    SecondRow.Get(LoopRow.Id);
                    SecondRow.Name := 'changed';
                    SecondRow.Modify();
                end;
            'modify GetTable':
                begin
                    SecondRecordRef.GetTable(LoopRow);
                    WriteRecordRef(Write, SecondRecordRef);
                end;
            'delete':
                LoopRow.Delete();
            'delete var':
                Callee.DeleteByVar(LoopRow);
            'delete by value':
                Callee.DeleteByValue(LoopRow);
            'delete :=':
                begin
                    SecondRow := LoopRow;
                    SecondRow.Delete();
                end;
            'delete Copy':
                begin
                    SecondRow.Copy(LoopRow);
                    SecondRow.Delete();
                end;
            'delete GetTable':
                begin
                    SecondRecordRef.GetTable(LoopRow);
                    WriteRecordRef(Write, SecondRecordRef);
                end;
            'insert outside buffered':
                begin
                    SecondRow.Id := 1000 + LoopRow.Id;
                    SecondRow.Insert();
                end;
            'insert outside':
                InsertRow(Write, 1000 + LoopRow.Id);
            'insert behind':
                InsertRow(Write, LoopRow.Id - 5);
            'insert ahead':
                if LoopRow.Id mod 10 = 0 then
                    InsertRow(Write, LoopRow.Id + 5);
            else
                Error('Unknown write %1', Write);
        end;
    end;

    // Uses the result of the Insert, so that it is not buffered.
    local procedure InsertRow(Write: Text; NewId: Integer)
    var
        NewRow: Record "REC LoopWrite Row";
    begin
        NewRow.Id := NewId;
        if not NewRow.Insert() then
            Error('%1: row %2 exists', Write, NewId);
    end;

    local procedure WriteRecordRef(Write: Text; var WriteTo: RecordRef)
    begin
        if Write.StartsWith('delete') then
            WriteTo.Delete()
        else begin
            WriteTo.Field(2).Value := 'changed';
            WriteTo.Modify();
        end;
    end;

    local procedure CheckRow(Write: Text; RowNo: Integer; RowId: Integer)
    var
        ExpectedId: Integer;
    begin
        ExpectedId := 10 * RowNo;
        if Write = 'insert ahead' then
            ExpectedId := 5 * (RowNo + 1);
        if RowId <> ExpectedId then
            Error('%1: row %2 of the loop has the key %3', Write, RowNo, RowId);
    end;

    local procedure CheckWrites(Write: Text; RowsRead: Integer; RowCount: Integer)
    var
        LoopRow: Record "REC LoopWrite Row";
        ExpectedRows: Integer;
        Left: Integer;
        Unchanged: Integer;
    begin
        ExpectedRows := RowCount;
        if Write = 'insert ahead' then
            ExpectedRows := 2 * RowCount;
        if RowsRead <> ExpectedRows then
            Error('%1: the loop read %2 rows and not %3', Write, RowsRead, ExpectedRows);
        Left := LoopRow.Count();
        LoopRow.SetFilter(Name, '<>changed');
        Unchanged := LoopRow.Count();
        case true of
            Write.StartsWith('modify'):
                if (Left <> RowCount) or (Unchanged <> 0) then
                    Error('%1: %2 rows, %3 of them not changed', Write, Left, Unchanged);
            Write.StartsWith('delete'):
                if Left <> 0 then
                    Error('%1: %2 rows are left', Write, Left);
            Write in ['insert outside', 'insert outside buffered', 'insert behind', 'insert ahead']:
                if Left <> 2 * RowCount then
                    Error('%1: %2 rows', Write, Left);
        end;
    end;

    // The keys are 10, 20, 30 and so on, so that a new row fits between two of them.
    local procedure Seed(RowCount: Integer)
    var
        LoopRow: Record "REC LoopWrite Row";
        i: Integer;
    begin
        DeleteRows();
        for i := 1 to RowCount do begin
            LoopRow.Id := 10 * i;
            LoopRow.Name := 'row';
            LoopRow.Insert();
        end;
        Commit();
    end;

    local procedure DeleteRows()
    var
        LoopRow: Record "REC LoopWrite Row";
        OtherRow: Record "REC LoopWrite Other";
    begin
        LoopRow.DeleteAll();
        OtherRow.DeleteAll();
        Commit();
    end;
}
