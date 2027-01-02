// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-createinstream-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); tables "LT BCP Other" (97752), "ALT Blob" (60008)
// Area: an InStream opened before the write is the holder; 0 to 3 other
//   record variables on the table, one and three empty rows.
// Probe: written against real BC for al-runner issue 6924. Related pin: streams/TempBlobEmptyInsertShare.al.
// Facts: a temporary row is inserted while its Blob is empty, another holder of that Blob exists, then the same record
//   variable moves to another key, writes text into its Blob and (mostly) inserts again. What the holder and the rows
//   hold afterwards. '0' = a row (or a holder) without a Blob value, '-' = no row, else the text of the Blob.
// What BC did (28.5): the InStream reads an empty text after the write, in every cell. Under the same key it reads X.
// BC versions: 27.5+

codeunit 90301 "LT TBH InStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBH Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure OpenedAfterInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, false, true));
        Observer.Expect('result', 'I= R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_1Others_1Rows()
    begin
        Observer.Observe('result', Cell(1, 1, false, false, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_3Others_1Rows()
    begin
        Observer.Observe('result', Cell(3, 1, false, false, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X 3=0X 4=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, false, false, false, true));
        Observer.Expect('result', 'I= R=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_1Others_3Rows()
    begin
        Observer.Observe('result', Cell(1, 3, false, false, false, true));
        Observer.Expect('result', 'I= R=000X 2=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_2Others_3Rows()
    begin
        Observer.Observe('result', Cell(2, 3, false, false, false, true));
        Observer.Expect('result', 'I= R=000X 2=000X 3=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_3Others_3Rows()
    begin
        Observer.Observe('result', Cell(3, 3, false, false, false, true));
        Observer.Expect('result', 'I= R=000X 2=000X 3=000X 4=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, true, false, false, true));
        Observer.Expect('result', 'I= R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_1Others_1Rows()
    begin
        Observer.Observe('result', Cell(1, 1, true, false, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, true, false, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_3Others_1Rows()
    begin
        Observer.Observe('result', Cell(3, 1, true, false, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X 3=0X 4=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_Clear_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, true, false, true));
        Observer.Expect('result', 'I= R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_Clear_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, true, false, true));
        Observer.Expect('result', 'I= R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_ReadAfterSecondInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, true, true));
        Observer.Expect('result', 'I= R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_ReadAfterSecondInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, true, true));
        Observer.Expect('result', 'I= R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_NoSecondInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, false, false));
        Observer.Expect('result', 'I= R=0-');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_NoSecondInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, false, false));
        Observer.Expect('result', 'I= R=0- 2=0- 3=0-');
        Observer.Verify();
    end;

    [Test]
    procedure SameKey_StreamOpenedBeforeTheWrite()
    begin
        Observer.Observe('result', SameKey());
        Observer.Expect('result', 'I=X R=X');
        Observer.Verify();
    end;

    [Test]
    procedure StreamOfAnotherVariable_1Row()
    begin
        Observer.Observe('result', OfAnother(1));
        Observer.Expect('result', 'I= R=0X 2=0X');
        Observer.Verify();
    end;

    [Test]
    procedure StreamOfAnotherVariable_3Rows()
    begin
        Observer.Observe('result', OfAnother(3));
        Observer.Expect('result', 'I= R=000X 2=000X');
        Observer.Verify();
    end;

    // An InStream opened on the Blob under the key of the last empty row, read after the write under the next key.
    local procedure Cell(Others: Integer; Count: Integer; BeforeInsert: Boolean; DoClear: Boolean; ReadLate: Boolean; SecondInsert: Boolean) Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        R3: Record "LT BCP Other" temporary;
        R4: Record "LT BCP Other" temporary;
        I: InStream;
        T: Text;
    begin
        if Others >= 1 then
            R2.Copy(R, true);
        if Others >= 2 then
            R3.Copy(R, true);
        if Others >= 3 then
            R4.Copy(R, true);
        if BeforeInsert then
            R.Data.CreateInStream(I, TextEncoding::UTF8);
        Lib.InsertEmpty(R, Count);
        if not BeforeInsert then
            R.Data.CreateInStream(I, TextEncoding::UTF8);
        R.Key1 := Count + 1;
        if DoClear then
            Clear(R.Data);
        Lib.Write(R, 'X');
        if not ReadLate then
            I.ReadText(T);
        if SecondInsert then
            R.Insert();
        if ReadLate then
            I.ReadText(T);
        Result := 'I=' + T + ' R=' + Lib.Rows(R, Count + 1);
        if Others >= 1 then
            Result += ' 2=' + Lib.Rows(R2, Count + 1);
        if Others >= 2 then
            Result += ' 3=' + Lib.Rows(R3, Count + 1);
        if Others >= 3 then
            Result += ' 4=' + Lib.Rows(R4, Count + 1);
    end;

    // The control: the write under the same key.
    local procedure SameKey() Result: Text
    var
        R: Record "LT BCP Other" temporary;
        I: InStream;
        T: Text;
    begin
        Lib.InsertEmpty(R, 1);
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        Lib.Write(R, 'X');
        I.ReadText(T);
        Result := 'I=' + T + ' R=' + Lib.Rows(R, 1);
    end;

    local procedure OfAnother(Count: Integer) Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        I: InStream;
        T: Text;
    begin
        Lib.InsertEmpty(R, Count);
        R2.Copy(R, true);
        R2.Data.CreateInStream(I, TextEncoding::UTF8);
        R.Key1 := Count + 1;
        Lib.Write(R, 'X');
        I.ReadText(T);
        R.Insert();
        Result := 'I=' + T + ' R=' + Lib.Rows(R, Count + 1) + ' 2=' + Lib.Rows(R2, Count + 1);
    end;
}
