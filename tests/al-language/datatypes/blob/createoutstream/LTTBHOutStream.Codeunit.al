// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-createoutstream-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); tables "LT BCP Other" (97752), "ALT Blob" (60008)
// Area: an OutStream opened before the write is the holder, never written or
//   written after the key move; 0 to 3 other record variables, one and three empty rows.
// Probe: written against real BC for al-runner issue 6924. Related pin: streams/TempBlobEmptyInsertShare.al.
// Facts: a temporary row is inserted while its Blob is empty, another holder of that Blob exists, then the same record
//   variable moves to another key, writes text into its Blob and (mostly) inserts again. What the holder and the rows
//   hold afterwards. '0' = a row (or a holder) without a Blob value, '-' = no row, else the text of the Blob.
// What BC did (28.5): an OutStream never written changes nothing. Text written through the old OutStream after the
//   key moved lands in the row inserted last under the old key and in no other row.
// BC versions: 27.5+

codeunit 90302 "LT TBH OutStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBH Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure OpenedAfterInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, 0, true));
        Observer.Expect('result', 'R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_1Others_1Rows()
    begin
        Observer.Observe('result', Cell(1, 1, false, false, 0, true));
        Observer.Expect('result', 'R=0X 2=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, 0, true));
        Observer.Expect('result', 'R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_3Others_1Rows()
    begin
        Observer.Observe('result', Cell(3, 1, false, false, 0, true));
        Observer.Expect('result', 'R=0X 2=0X 3=0X 4=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, false, false, 0, true));
        Observer.Expect('result', 'R=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_1Others_3Rows()
    begin
        Observer.Observe('result', Cell(1, 3, false, false, 0, true));
        Observer.Expect('result', 'R=000X 2=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_2Others_3Rows()
    begin
        Observer.Observe('result', Cell(2, 3, false, false, 0, true));
        Observer.Expect('result', 'R=000X 2=000X 3=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_3Others_3Rows()
    begin
        Observer.Observe('result', Cell(3, 3, false, false, 0, true));
        Observer.Expect('result', 'R=000X 2=000X 3=000X 4=000X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, true, false, 0, true));
        Observer.Expect('result', 'R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_1Others_1Rows()
    begin
        Observer.Observe('result', Cell(1, 1, true, false, 0, true));
        Observer.Expect('result', 'R=0X 2=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, true, false, 0, true));
        Observer.Expect('result', 'R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedBeforeInsert_3Others_1Rows()
    begin
        Observer.Observe('result', Cell(3, 1, true, false, 0, true));
        Observer.Expect('result', 'R=0X 2=0X 3=0X 4=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_Clear_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, true, 0, true));
        Observer.Expect('result', 'R=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_Clear_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, true, 0, true));
        Observer.Expect('result', 'R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_NoSecondInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, 0, false));
        Observer.Expect('result', 'R=0-');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedAfterInsert_NoSecondInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, 0, false));
        Observer.Expect('result', 'R=0- 2=0- 3=0-');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenAfterTheWrite_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, 1, true));
        Observer.Expect('result', 'R=PX');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenAfterTheWrite_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, 1, true));
        Observer.Expect('result', 'R=PX 2=PX 3=PX');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenAfterTheSecondInsert_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, 2, true));
        Observer.Expect('result', 'R=PX');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenAfterTheSecondInsert_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, 2, true));
        Observer.Expect('result', 'R=PX 2=PX 3=PX');
        Observer.Verify();
    end;

    [Test]
    procedure OnlyTheOldStreamWritten_0Others_1Rows()
    begin
        Observer.Observe('result', Cell(0, 1, false, false, 3, true));
        Observer.Expect('result', 'R=X0');
        Observer.Verify();
    end;

    [Test]
    procedure OnlyTheOldStreamWritten_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false, false, 3, true));
        Observer.Expect('result', 'R=X0 2=X0 3=X0');
        Observer.Verify();
    end;

    [Test]
    procedure OnlyTheOldStreamWritten_0Others_3Rows()
    begin
        Observer.Observe('result', Cell(0, 3, false, false, 3, true));
        Observer.Expect('result', 'R=00X0');
        Observer.Verify();
    end;

    // An OutStream opened on the Blob under the key of the last empty row. OldWrites: 0 = never written, 1 = 'P' written
    // after the write of 'X' under the next key, 2 = 'P' written after the second Insert, 3 = 'X' written through it alone.
    local procedure Cell(Others: Integer; Count: Integer; BeforeInsert: Boolean; DoClear: Boolean; OldWrites: Integer; SecondInsert: Boolean) Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        R3: Record "LT BCP Other" temporary;
        R4: Record "LT BCP Other" temporary;
        P: OutStream;
    begin
        if Others >= 1 then
            R2.Copy(R, true);
        if Others >= 2 then
            R3.Copy(R, true);
        if Others >= 3 then
            R4.Copy(R, true);
        if BeforeInsert then
            R.Data.CreateOutStream(P, TextEncoding::UTF8);
        Lib.InsertEmpty(R, Count);
        if not BeforeInsert then
            R.Data.CreateOutStream(P, TextEncoding::UTF8);
        R.Key1 := Count + 1;
        if DoClear then
            Clear(R.Data);
        if OldWrites = 3 then
            P.WriteText('X')
        else
            Lib.Write(R, 'X');
        if OldWrites = 1 then
            P.WriteText('P');
        if SecondInsert then
            R.Insert();
        if OldWrites = 2 then
            P.WriteText('P');
        Result := 'R=' + Lib.Rows(R, Count + 1);
        if Others >= 1 then
            Result += ' 2=' + Lib.Rows(R2, Count + 1);
        if Others >= 2 then
            Result += ' 3=' + Lib.Rows(R3, Count + 1);
        if Others >= 3 then
            Result += ' 4=' + Lib.Rows(R4, Count + 1);
    end;
}
