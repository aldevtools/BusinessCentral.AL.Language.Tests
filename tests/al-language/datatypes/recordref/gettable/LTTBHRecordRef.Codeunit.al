// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-gettable-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); tables "LT BCP Other" (97752), "ALT Blob" (60008)
// Area: an open RecordRef on the table is the holder; GetTable before the
//   inserts, after them or after the key move.
// Probe: written against real BC for al-runner issue 6924. Related pin: streams/TempBlobEmptyInsertShare.al.
// Facts: a temporary row is inserted while its Blob is empty, another holder of that Blob exists, then the same record
//   variable moves to another key, writes text into its Blob and (mostly) inserts again. What the holder and the rows
//   hold afterwards. '0' = a row (or a holder) without a Blob value, '-' = no row, else the text of the Blob.
// What BC did (28.5): the rows read the same through the record and through the RecordRef; empty rows stay empty.
// BC versions: 27.5+

codeunit 90303 "LT TBH RecordRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBH Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure GetTableBeforeTheInserts_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, 0, false, true));
        Observer.Expect('result', 'R=0X F=0X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterTheInserts_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, 1, false, true));
        Observer.Expect('result', 'R=0X F=0X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterTheKeyMove_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, 2, false, true));
        Observer.Expect('result', 'R=0X F=0X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableBeforeTheInserts_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, 0, false, true));
        Observer.Expect('result', 'R=000X F=000X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterTheInserts_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, 1, false, true));
        Observer.Expect('result', 'R=000X F=000X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterTheKeyMove_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, 2, false, true));
        Observer.Expect('result', 'R=000X F=000X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterTheInserts_1Others_3Rows()
    begin
        Observer.Observe('result', Cell(1, 3, 1, false, true));
        Observer.Expect('result', 'R=000X 2=000X F=000X');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterTheInserts_2Others_3Rows()
    begin
        Observer.Observe('result', Cell(2, 3, 1, false, true));
        Observer.Expect('result', 'R=000X 2=000X 3=000X F=000X');
        Observer.Verify();
    end;

    [Test]
    procedure TwoRecordRefs_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, 1, true, true));
        Observer.Expect('result', 'R=000X F=000X G=000X');
        Observer.Verify();
    end;

    [Test]
    procedure NoSecondInsert_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, 1, false, false));
        Observer.Expect('result', 'R=000- F=000');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefTwoVariablesAndInStream()
    begin
        Observer.Observe('result', AllHolders());
        Observer.Expect('result', 'I= R=000X 2=000X 3=000X F=000X');
        Observer.Verify();
    end;

    [Test]
    procedure BlobOfTheRecordRefInHand()
    begin
        Observer.Observe('result', RefInHand());
        Observer.Expect('result', 'No R=000X');
        Observer.Verify();
    end;

    // An open RecordRef on the table (GetTable). GetTableAt: 0 = before the empty rows, 1 = after them, 2 = after the key moved.
    local procedure Cell(Others: Integer; Count: Integer; GetTableAt: Integer; TwoRefs: Boolean; SecondInsert: Boolean) Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        R3: Record "LT BCP Other" temporary;
        R4: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        if Others >= 1 then
            R2.Copy(R, true);
        if Others >= 2 then
            R3.Copy(R, true);
        if Others >= 3 then
            R4.Copy(R, true);
        if GetTableAt = 0 then
            RecRef.GetTable(R);
        Lib.InsertEmpty(R, Count);
        if GetTableAt = 1 then
            RecRef.GetTable(R);
        if TwoRefs then
            RecRef2.GetTable(R);
        R.Key1 := Count + 1;
        if GetTableAt = 2 then
            RecRef.GetTable(R);
        Lib.Write(R, 'X');
        if SecondInsert then
            R.Insert();
        Result := 'R=' + Lib.Rows(R, Count + 1);
        if Others >= 1 then
            Result += ' 2=' + Lib.Rows(R2, Count + 1);
        if Others >= 2 then
            Result += ' 3=' + Lib.Rows(R3, Count + 1);
        if Others >= 3 then
            Result += ' 4=' + Lib.Rows(R4, Count + 1);
        Result += ' F=' + Lib.RefRows(RecRef);
        if TwoRefs then
            Result += ' G=' + Lib.RefRows(RecRef2);
    end;

    local procedure AllHolders() Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        R3: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
        I: InStream;
        T: Text;
    begin
        R2.Copy(R, true);
        R3.Copy(R, true);
        Lib.InsertEmpty(R, 3);
        RecRef.GetTable(R);
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        R.Key1 := 4;
        Lib.Write(R, 'X');
        I.ReadText(T);
        R.Insert();
        Result := 'I=' + T + ' R=' + Lib.Rows(R, 4) + ' 2=' + Lib.Rows(R2, 4) + ' 3=' + Lib.Rows(R3, 4) + ' F=' + Lib.RefRows(RecRef);
    end;

    // The Blob the RecordRef took from the variable, read without CalcField and without a move of the RecordRef.
    local procedure RefInHand() Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
    begin
        Lib.InsertEmpty(R, 3);
        RecRef.GetTable(R);
        R.Key1 := 4;
        Lib.Write(R, 'X');
        R.Insert();
        RecRef.SetTable(R2);
        Result := Format(R2.Data.HasValue()) + ' R=' + Lib.Rows(R, 4);
    end;
}
