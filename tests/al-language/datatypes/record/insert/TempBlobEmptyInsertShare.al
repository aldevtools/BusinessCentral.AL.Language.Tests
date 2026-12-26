// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); Excel Buffer (Base Application); own tables 97752, 97742;
//   ALT Blob (table 60008); helper codeunit 75232; test codeunits 75235 to 75238
// Probe: written against real BC for al-runner issue 6924 (an outside reporter's Excel import that failed only on the
//   runner). Related pins: datatypes/outstream/write/TestBlobUncommittedWriteIsolation.al (same key, write after Insert),
//   datatypes/record/calcfields/TestBlobCalcFieldsUncommittedWrite.al (Clear then Get, same key), streams/BlobCopyNeighbors.al.
// Facts: a temporary row inserted while its Blob is empty, then the same record variable moves to another key
//   (:= or Validate, with or without Init), Clear(Blob) or not, writes text into its Blob and inserts again or not.
//   What the earlier rows hold afterwards, read through the same variable (Get, SetRange + FindFirst) or a second
//   variable that shares the table (Copy(R, true)), for a temporary variable of a normal table and for a table with
//   TableType = Temporary. Control: the same key (no key change) reads the write back. Last, the Excel Buffer flow
//   that the reporter used: ReadSheet of a workbook with a short C2 and a 510-character D2 (the workbook is built
//   from base64 text in the test; no binary fixture).
//   Value format: 'none' = no row; 'nohv' = row found, HasValue false after CalcFields; 'hv:<text>' = HasValue true
//   and the text read from the Blob.
// What BC did (observed on 28.5 before the push; the PR run checks 27.5, 28.5 and 29.0):
//   - The rows are isolated. A row inserted with an empty Blob stays empty (nohv) when the same variable then moves to
//     another key (:= or Validate, with or without Init), writes 'X' (with or without Clear) and inserts again; the
//     new row reads hv:X. The same through Get, SetRange + FindFirst, a Copy(R, true) second variable, and on a table
//     with TableType = Temporary.
//   - Key change and write without a second Insert: row 1 stays nohv, no row 2; the Blob in hand reads nohv after
//     CalcFields on the key that has no row.
//   - Two empty rows, then a third written: rows 1 and 2 nohv, row 3 hv:X. A written row, then a key change with Clear
//     and Insert: the written row keeps hv:X, the new row is nohv (hv:Y when it writes 'Y').
//   - Control, same key: Get reads back the write made after Insert (hv:X), with or without Clear, both table kinds.
//   - Excel Buffer ReadSheet: D1 (54 characters) and C2 ('C2VALUE') have no Blob value; D2 has 250 characters in
//     Cell Value as Text and the full 510-character text in its Blob.
// Added later (al-runner issue 6924, an import whose sheet has 8 short cells before the long one): 3 and 8 empty rows
//   before the write, empty rows between written ones, two more variables on the table, an array element, a Code primary
//   key (ALT Blob), and ReadSheet of a sheet with 8 short cells before the long cell and of one with two long cells.
//   'rows' = the values of the keys in order, each followed by a comma.
//   What BC did, the same on 27.5, 28.5 and 29.0: every row inserted with an empty Blob stays empty (nohv) when a later
//   key writes its Blob, with 1, 3 and 8 empty rows and in each of these shapes; every written row keeps its own text.
//   ReadSheet gives a Blob value only to the 510-character cells.
// BC versions: 27.5+

codeunit 75232 "LT TBS Lib"
{
    procedure Write(var R: Record "LT BCP Other" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    procedure ReadGet(var R: Record "LT BCP Other" temporary; K: Integer): Text
    begin
        if not R.Get(K) then
            exit('none');
        exit(Content(R));
    end;

    procedure ReadFind(var R: Record "LT BCP Other" temporary; K: Integer): Text
    var
        Result: Text;
    begin
        R.SetRange(Key1, K);
        if R.FindFirst() then
            Result := Content(R)
        else
            Result := 'none';
        R.SetRange(Key1);
        exit(Result);
    end;

    procedure Content(var R: Record "LT BCP Other" temporary): Text
    var
        I: InStream;
        T: Text;
    begin
        R.CalcFields(Data);
        if not R.Data.HasValue() then
            exit('nohv');
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
        exit('hv:' + T);
    end;

    procedure WriteTT(var R: Record "LT BFR TmpRow"; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    procedure ReadGetTT(var R: Record "LT BFR TmpRow"; K: Integer): Text
    var
        I: InStream;
        T: Text;
    begin
        if not R.Get(K) then
            exit('none');
        R.CalcFields(Data);
        if not R.Data.HasValue() then
            exit('nohv');
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
        exit('hv:' + T);
    end;
}

// Cells 1, 2, 3 and 9: one empty row, key change, write, second Insert or not.
codeunit 75235 "LT TBS Key Change"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBS Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure InsertEmpty_KeyChangeClearWriteInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Observe('find 1', Lib.ReadFind(R, 1));
        Observer.Observe('find 2', Lib.ReadFind(R, 2));
        Observer.Observe('count', Format(R.Count()));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Expect('find 1', 'nohv');
        Observer.Expect('find 2', 'hv:X');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure ClearInsertEmpty_KeyChangeClearWriteInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        // The Excel Buffer shape: Clear(Blob) before every Insert, the empty row too.
        R.DeleteAll();
        R.Key1 := 1;
        Clear(R.Data);
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('find 1', Lib.ReadFind(R, 1));
        Observer.Observe('find 2', Lib.ReadFind(R, 2));
        Observer.Expect('find 1', 'nohv');
        Observer.Expect('find 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure InsertEmpty_KeyChangeWriteInsert_NoClear_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure InsertEmpty_KeyChangeClearWrite_NoInsert_Row1Holds()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        Observer.Observe('in hand', Lib.Content(R));
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Expect('in hand', 'nohv');
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure InsertEmpty_KeyChangeWrite_NoClearNoInsert_Row1Holds()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Lib.Write(R, 'X');
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Expect('get 1', 'nohv');
        Observer.Verify();
    end;

    [Test]
    procedure InsertEmpty_SameKeyClearWrite_GetReads()
    var
        R: Record "LT BCP Other" temporary;
    begin
        // Control: no key change.
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        Clear(R.Data);
        Lib.Write(R, 'X');
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Expect('get 1', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure InsertEmpty_SameKeyWrite_NoClear_GetReads()
    var
        R: Record "LT BCP Other" temporary;
    begin
        // Control: no key change, no Clear.
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        Lib.Write(R, 'X');
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Expect('get 1', 'hv:X');
        Observer.Verify();
    end;
}

// Cells 4 and 5: more empty rows; a cleared row after a written one.
codeunit 75236 "LT TBS Sequence"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBS Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure TwoEmptyRows_ThirdClearWriteInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        R.Insert();
        R.Key1 := 3;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Observe('get 3', Lib.ReadGet(R, 3));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'nohv');
        Observer.Expect('get 3', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenRow_ThenKeyChangeClearInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        R.Key1 := 3;
        Clear(R.Data);
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Observe('get 3', Lib.ReadGet(R, 3));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Expect('get 3', 'nohv');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenRow_ThenKeyChangeClearWriteInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        R.Key1 := 3;
        Clear(R.Data);
        Lib.Write(R, 'Y');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Observe('get 3', Lib.ReadGet(R, 3));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Expect('get 3', 'hv:Y');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 3 rows inserted with an empty Blob stay empty when the same variable moves to a new key, clears and writes the Blob and inserts.
    var
        R: Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 3 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 4;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Rows := '';
        for i := 1 to 4 do
            Rows += Lib.ReadGet(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with an empty Blob stay empty when the same variable moves to a new key, clears and writes the Blob and inserts.
    var
        R: Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure EightEmptyRows_NextKeyWriteInsert_NoClear_RowsHold()
    // CLAIM: 8 rows inserted with an empty Blob stay empty when the write comes without Clear.
    var
        R: Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Lib.Write(R, 'X');
        R.Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure EightEmptyRows_NextKeyClearWrite_NoInsert_RowsHold()
    // CLAIM: 8 rows inserted with an empty Blob stay empty when the variable writes under a new key and does not insert.
    var
        R: Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        Lib.Write(R, 'X');
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,none,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyAndWrittenRowsMixed_RowsHold()
    // CLAIM: with empty rows before, between and after written rows, each row keeps its own Blob.
    var
        R: Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 3 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 4;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        for i := 5 to 7 do begin
            R.Key1 := i;
            Clear(R.Data);
            R.Insert();
        end;
        R.Key1 := 8;
        Clear(R.Data);
        Lib.Write(R, 'Y');
        R.Insert();
        R.Key1 := 9;
        Clear(R.Data);
        R.Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,hv:X,nohv,nohv,nohv,hv:Y,nohv,');
        Observer.Verify();
    end;
}

// Cells 6, 7 and 8: Validate, Init, a second variable, a TableType = Temporary table.
codeunit 75237 "LT TBS Variants"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBS Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ValidateKey_ClearWriteInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Validate(Key1, 1);
        R.Insert();
        R.Validate(Key1, 2);
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure InitThenKey_ClearWriteInsert_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Init();
        R.Key1 := 1;
        R.Insert();
        R.Init();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure InitThenKey_WriteInsert_NoClear_RowsHold()
    var
        R: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R.Init();
        R.Key1 := 1;
        R.Insert();
        R.Init();
        R.Key1 := 2;
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGet(R, 1));
        Observer.Observe('get 2', Lib.ReadGet(R, 2));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure SharedCopy_ReadsRow1_AfterKeyChangeClearWriteInsert()
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R2.Copy(R, true);
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Observer.Observe('second get 1', Lib.ReadGet(R2, 1));
        Observer.Observe('second get 2', Lib.ReadGet(R2, 2));
        Observer.Expect('second get 1', 'nohv');
        Observer.Expect('second get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure SharedCopy_ReadsRow1_AfterKeyChangeClearWrite_NoInsert()
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
    begin
        R.DeleteAll();
        R2.Copy(R, true);
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.Write(R, 'X');
        Observer.Observe('second get 1', Lib.ReadGet(R2, 1));
        Observer.Expect('second get 1', 'nohv');
        Observer.Verify();
    end;

    [Test]
    procedure TempTable_KeyChangeClearWriteInsert_RowsHold()
    var
        R: Record "LT BFR TmpRow";
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Lib.WriteTT(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGetTT(R, 1));
        Observer.Observe('get 2', Lib.ReadGetTT(R, 2));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure TempTable_KeyChangeWriteInsert_NoClear_RowsHold()
    var
        R: Record "LT BFR TmpRow";
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        Lib.WriteTT(R, 'X');
        R.Insert();
        Observer.Observe('get 1', Lib.ReadGetTT(R, 1));
        Observer.Observe('get 2', Lib.ReadGetTT(R, 2));
        Observer.Expect('get 1', 'nohv');
        Observer.Expect('get 2', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure TempTable_SameKeyClearWrite_GetReads()
    var
        R: Record "LT BFR TmpRow";
    begin
        R.DeleteAll();
        R.Key1 := 1;
        R.Insert();
        Clear(R.Data);
        Lib.WriteTT(R, 'X');
        Observer.Observe('get 1', Lib.ReadGetTT(R, 1));
        Observer.Expect('get 1', 'hv:X');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSharedCopies_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: the empty rows stay empty with two more variables on the same temporary table, read through each of the three.
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        R3: Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R2.Copy(R, true);
        R3.Copy(R, true);
        R.DeleteAll();
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        Lib.Write(R, 'X');
        R.Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R, i) + ',';
        Observer.Observe('rows', Rows);
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R2, i) + ',';
        Observer.Observe('rows second', Rows);
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R3, i) + ',';
        Observer.Observe('rows third', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Expect('rows second', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Expect('rows third', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure TempTable_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 empty rows stay empty on a table with TableType = Temporary.
    var
        R: Record "LT BFR TmpRow";
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        Lib.WriteTT(R, 'X');
        R.Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGetTT(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_EmptyRow_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: an empty row stays empty when the writing record is an array element.
    var
        R: array[2] of Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R[1].DeleteAll();
        for i := 1 to 1 do begin
            R[1].Key1 := i;
            R[1].Insert();
        end;
        R[1].Key1 := 2;
        Clear(R[1].Data);
        Lib.Write(R[1], 'X');
        R[1].Insert();
        Rows := '';
        for i := 1 to 2 do
            Rows += Lib.ReadGet(R[1], i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 empty rows stay empty when the writing record is an array element.
    var
        R: array[2] of Record "LT BCP Other" temporary;
        i: Integer;
        Rows: Text;
    begin
        R[1].DeleteAll();
        for i := 1 to 8 do begin
            R[1].Key1 := i;
            R[1].Insert();
        end;
        R[1].Key1 := 9;
        Clear(R[1].Data);
        Lib.Write(R[1], 'X');
        R[1].Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += Lib.ReadGet(R[1], i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure CodeKey_EmptyRow_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 1 empty row stays empty on a table with a Code primary key.
    var
        R: Record "ALT Blob" temporary;
        O: OutStream;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 1 do begin
            R.Code := 'K' + Format(i);
            R.Insert();
        end;
        R.Code := 'K2';
        Clear(R.Data);
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText('X');
        R.Insert();
        Rows := '';
        for i := 1 to 2 do
            Rows += ReadCode(R, 'K' + Format(i)) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure CodeKey_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 empty rows stay empty on a table with a Code primary key.
    var
        R: Record "ALT Blob" temporary;
        O: OutStream;
        i: Integer;
        Rows: Text;
    begin
        R.DeleteAll();
        for i := 1 to 8 do begin
            R.Code := 'K' + Format(i);
            R.Insert();
        end;
        R.Code := 'K9';
        Clear(R.Data);
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText('X');
        R.Insert();
        Rows := '';
        for i := 1 to 9 do
            Rows += ReadCode(R, 'K' + Format(i)) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    local procedure ReadCode(var R: Record "ALT Blob" temporary; K: Code[20]): Text
    var
        I: InStream;
        T: Text;
    begin
        if not R.Get(K) then
            exit('none');
        R.CalcFields(Data);
        if not R.Data.HasValue() then
            exit('nohv');
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
        exit('hv:' + T);
    end;
}

// Cell 10: the Excel Buffer read flow.
codeunit 75238 "LT TBS Excel Read"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ReadSheet_LongCellAfterShortCells_EachCellKeepsItsText()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        Blob: Codeunit "Temp Blob";
        Input: InStream;
    begin
        TempExcelBuffer.DeleteAll();
        BuildBook(Blob);
        Blob.CreateInStream(Input);
        TempExcelBuffer.OpenBookStream(Input, 'Sheet1');
        TempExcelBuffer.ReadSheet();
        Observer.Observe('count', Format(TempExcelBuffer.Count()));
        ObserveCell(TempExcelBuffer, 'D', 1);
        ObserveCell(TempExcelBuffer, 'C', 2);
        ObserveCell(TempExcelBuffer, 'D', 2);
        TempExcelBuffer.CloseBook();
        Observer.Expect('count', '3');
        Observer.Expect('D1 text len', '54');
        Observer.Expect('D1 text head', 'short text of fifty ');
        Observer.Expect('D1 blob', 'nohv');
        Observer.Expect('C2 text len', '7');
        Observer.Expect('C2 text head', 'C2VALUE');
        Observer.Expect('C2 blob', 'nohv');
        Observer.Expect('D2 text len', '250');
        Observer.Expect('D2 text head', 'abcdefghi abcdefghi ');
        Observer.Expect('D2 blob len', '510');
        Observer.Expect('D2 blob head', 'abcdefghi abcdefghi ');
        Observer.Expect('D2 blob is long text', 'Yes');
        Observer.Verify();
    end;

    local procedure ObserveCell(var TempExcelBuffer: Record "Excel Buffer" temporary; Column: Text; Row: Integer)
    var
        InStrm: InStream;
        Got: Text;
        Name: Text;
    begin
        Name := Column + Format(Row);
        TempExcelBuffer.Reset();
        TempExcelBuffer.SetRange("Row No.", Row);
        TempExcelBuffer.SetRange(xlColID, Column);
        if not TempExcelBuffer.FindFirst() then begin
            Observer.Observe(Name, 'none');
            exit;
        end;
        Observer.Observe(Name + ' text len', Format(StrLen(TempExcelBuffer."Cell Value as Text")));
        Observer.Observe(Name + ' text head', CopyStr(TempExcelBuffer."Cell Value as Text", 1, 20));
        TempExcelBuffer.CalcFields("Cell Value as Blob");
        if not TempExcelBuffer."Cell Value as Blob".HasValue() then begin
            Observer.Observe(Name + ' blob', 'nohv');
            exit;
        end;
        TempExcelBuffer."Cell Value as Blob".CreateInStream(InStrm, TextEncoding::Windows);
        InStrm.Read(Got);
        Observer.Observe(Name + ' blob len', Format(StrLen(Got)));
        Observer.Observe(Name + ' blob head', CopyStr(Got, 1, 20));
        Observer.Observe(Name + ' blob is long text', Format(Got = LongText()));
    end;

    local procedure LongText(): Text
    var
        T: Text;
        i: Integer;
    begin
        for i := 1 to 51 do
            T += 'abcdefghi ';
        exit(T);
    end;

    // A minimal workbook, written by hand: sheet Sheet1, shared strings, D1 = a 54-character text,
    // C2 = 'C2VALUE', D2 = LongText() (510 characters).
    local procedure BuildBook(var Blob: Codeunit "Temp Blob")
    var
        B64: Codeunit "Base64 Convert";
        Output: OutStream;
    begin
        Blob.CreateOutStream(Output);
        B64.FromBase64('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', Output);
    end;

    [Test]
    procedure ReadSheet_LongCellAfterEightShortCells_EachCellKeepsItsText()
    // CLAIM: ReadSheet of a sheet with 8 short cells before a 510-character cell and 2 short cells after it gives only the long cell a Blob value.
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        Blob: Codeunit "Temp Blob";
        Input: InStream;
    begin
        TempExcelBuffer.DeleteAll();
        BuildWideBook(Blob);
        Blob.CreateInStream(Input);
        TempExcelBuffer.OpenBookStream(Input, 'Sheet1');
        TempExcelBuffer.ReadSheet();
        Observer.Observe('count', Format(TempExcelBuffer.Count()));
        Observer.Observe('A1', CellFacts(TempExcelBuffer, 'A', 1));
        Observer.Observe('B1', CellFacts(TempExcelBuffer, 'B', 1));
        Observer.Observe('C1', CellFacts(TempExcelBuffer, 'C', 1));
        Observer.Observe('D1', CellFacts(TempExcelBuffer, 'D', 1));
        Observer.Observe('E1', CellFacts(TempExcelBuffer, 'E', 1));
        Observer.Observe('F1', CellFacts(TempExcelBuffer, 'F', 1));
        Observer.Observe('G1', CellFacts(TempExcelBuffer, 'G', 1));
        Observer.Observe('A2', CellFacts(TempExcelBuffer, 'A', 2));
        Observer.Observe('D2', CellFacts(TempExcelBuffer, 'D', 2));
        Observer.Observe('E2', CellFacts(TempExcelBuffer, 'E', 2));
        Observer.Observe('G2', CellFacts(TempExcelBuffer, 'G', 2));
        TempExcelBuffer.CloseBook();
        Observer.Expect('count', '11');
        Observer.Expect('A1', '5|nohv');
        Observer.Expect('B1', '5|nohv');
        Observer.Expect('C1', '5|nohv');
        Observer.Expect('D1', '5|nohv');
        Observer.Expect('E1', '5|nohv');
        Observer.Expect('F1', '5|nohv');
        Observer.Expect('G1', '5|nohv');
        Observer.Expect('A2', '2|nohv');
        Observer.Expect('D2', '250|hv:510|Yes');
        Observer.Expect('E2', '7|nohv');
        Observer.Expect('G2', '7|nohv');
        Observer.Verify();
    end;

    [Test]
    procedure ReadSheet_TwoLongCellsBetweenShortCells_EachCellKeepsItsText()
    // CLAIM: ReadSheet of a sheet with two 510-character cells and short cells before, between and after them gives only the two long cells a Blob value.
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        Blob: Codeunit "Temp Blob";
        Input: InStream;
    begin
        TempExcelBuffer.DeleteAll();
        BuildTwoLongBook(Blob);
        Blob.CreateInStream(Input);
        TempExcelBuffer.OpenBookStream(Input, 'Sheet1');
        TempExcelBuffer.ReadSheet();
        Observer.Observe('count', Format(TempExcelBuffer.Count()));
        Observer.Observe('A1', CellFacts(TempExcelBuffer, 'A', 1));
        Observer.Observe('B1', CellFacts(TempExcelBuffer, 'B', 1));
        Observer.Observe('C1', CellFacts(TempExcelBuffer, 'C', 1));
        Observer.Observe('D1', CellFacts(TempExcelBuffer, 'D', 1));
        Observer.Observe('E1', CellFacts(TempExcelBuffer, 'E', 1));
        Observer.Observe('F1', CellFacts(TempExcelBuffer, 'F', 1));
        Observer.Observe('G1', CellFacts(TempExcelBuffer, 'G', 1));
        Observer.Observe('A2', CellFacts(TempExcelBuffer, 'A', 2));
        Observer.Observe('D2', CellFacts(TempExcelBuffer, 'D', 2));
        Observer.Observe('E2', CellFacts(TempExcelBuffer, 'E', 2));
        Observer.Observe('G2', CellFacts(TempExcelBuffer, 'G', 2));
        Observer.Observe('A3', CellFacts(TempExcelBuffer, 'A', 3));
        Observer.Observe('D3', CellFacts(TempExcelBuffer, 'D', 3));
        Observer.Observe('G3', CellFacts(TempExcelBuffer, 'G', 3));
        TempExcelBuffer.CloseBook();
        Observer.Expect('count', '14');
        Observer.Expect('A1', '5|nohv');
        Observer.Expect('B1', '5|nohv');
        Observer.Expect('C1', '5|nohv');
        Observer.Expect('D1', '5|nohv');
        Observer.Expect('E1', '5|nohv');
        Observer.Expect('F1', '5|nohv');
        Observer.Expect('G1', '5|nohv');
        Observer.Expect('A2', '2|nohv');
        Observer.Expect('D2', '250|hv:510|Yes');
        Observer.Expect('E2', '7|nohv');
        Observer.Expect('G2', '7|nohv');
        Observer.Expect('A3', '2|nohv');
        Observer.Expect('D3', '250|hv:510|Yes');
        Observer.Expect('G3', '7|nohv');
        Observer.Verify();
    end;

    // '<length of Cell Value as Text>|nohv', or '<length>|hv:<length of the Blob text>|<the Blob text is LongText()>'.
    local procedure CellFacts(var TempExcelBuffer: Record "Excel Buffer" temporary; Column: Text; Row: Integer): Text
    var
        InStrm: InStream;
        Got: Text;
        Facts: Text;
    begin
        TempExcelBuffer.Reset();
        TempExcelBuffer.SetRange("Row No.", Row);
        TempExcelBuffer.SetRange(xlColID, Column);
        if not TempExcelBuffer.FindFirst() then
            exit('none');
        Facts := Format(StrLen(TempExcelBuffer."Cell Value as Text"));
        TempExcelBuffer.CalcFields("Cell Value as Blob");
        if not TempExcelBuffer."Cell Value as Blob".HasValue() then
            exit(Facts + '|nohv');
        TempExcelBuffer."Cell Value as Blob".CreateInStream(InStrm, TextEncoding::Windows);
        InStrm.Read(Got);
        exit(Facts + '|hv:' + Format(StrLen(Got)) + '|' + Format(Got = LongText()));
    end;

    // A minimal workbook, sheet Sheet1: row 1 A to G short; row 2 A = 79, D = LongText(), E and G short.
    local procedure BuildWideBook(var Blob: Codeunit "Temp Blob")
    var
        B64: Codeunit "Base64 Convert";
        Output: OutStream;
    begin
        Blob.CreateOutStream(Output);
        B64.FromBase64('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', Output);
    end;

    // A minimal workbook, sheet Sheet1: the sheet of BuildWideBook, and row 3 A = 80, D = LongText(), G short.
    local procedure BuildTwoLongBook(var Blob: Codeunit "Temp Blob")
    var
        B64: Codeunit "Base64 Convert";
        Output: OutStream;
    begin
        Blob.CreateOutStream(Output);
        B64.FromBase64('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', Output);
    end;
}
