// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); tables "LT BCP Other" (97752), "ALT Blob" (60008)
// Area: other record variables that copied the record or read a row are the holders.
// Probe: written against real BC for al-runner issue 6924. Related pin: streams/TempBlobEmptyInsertShare.al.
// Facts: a temporary row is inserted while its Blob is empty, another holder of that Blob exists, then the same record
//   variable moves to another key, writes text into its Blob and (mostly) inserts again. What the holder and the rows
//   hold afterwards. '0' = a row (or a holder) without a Blob value, '-' = no row, else the text of the Blob.
// What BC did (28.5): their Blob in hand stays empty.
// BC versions: 27.5+

codeunit 90304 "LT TBH Held"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBH Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure CopiedAfterTheInserts_1Others_1Rows()
    begin
        Observer.Observe('result', Cell(1, 1, false));
        Observer.Expect('result', 'H=0 R=0X 2=0X');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedAfterTheInserts_2Others_1Rows()
    begin
        Observer.Observe('result', Cell(2, 1, false));
        Observer.Expect('result', 'H=00 R=0X 2=0X 3=0X');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedAfterTheInserts_3Others_1Rows()
    begin
        Observer.Observe('result', Cell(3, 1, false));
        Observer.Expect('result', 'H=000 R=0X 2=0X 3=0X 4=0X');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedAfterTheInserts_1Others_3Rows()
    begin
        Observer.Observe('result', Cell(1, 3, false));
        Observer.Expect('result', 'H=0 R=000X 2=000X');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedAfterTheInserts_2Others_3Rows()
    begin
        Observer.Observe('result', Cell(2, 3, false));
        Observer.Expect('result', 'H=00 R=000X 2=000X 3=000X');
        Observer.Verify();
    end;

    [Test]
    procedure CopiedAfterTheInserts_3Others_3Rows()
    begin
        Observer.Observe('result', Cell(3, 3, false));
        Observer.Expect('result', 'H=000 R=000X 2=000X 3=000X 4=000X');
        Observer.Verify();
    end;

    [Test]
    procedure ReadRow1BeforeTheWrite_1Others_3Rows()
    begin
        Observer.Observe('result', Cell(1, 3, true));
        Observer.Expect('result', 'H=0 R=000X 2=000X');
        Observer.Verify();
    end;

    [Test]
    procedure ReadRow1BeforeTheWrite_2Others_3Rows()
    begin
        Observer.Observe('result', Cell(2, 3, true));
        Observer.Expect('result', 'H=00 R=000X 2=000X 3=000X');
        Observer.Verify();
    end;

    [Test]
    procedure ReadRow1BeforeTheWrite_3Others_3Rows()
    begin
        Observer.Observe('result', Cell(3, 3, true));
        Observer.Expect('result', 'H=000 R=000X 2=000X 3=000X 4=000X');
        Observer.Verify();
    end;

    // Other variables hold the empty Blob themselves: Copy with ShareTable after the empty rows, or Get of row 1.
    // H = the Blob in the hand of each other variable after the write, without CalcFields.
    local procedure Cell(Others: Integer; Count: Integer; GetRow1: Boolean) Result: Text
    var
        R: Record "LT BCP Other" temporary;
        R2: Record "LT BCP Other" temporary;
        R3: Record "LT BCP Other" temporary;
        R4: Record "LT BCP Other" temporary;
    begin
        if GetRow1 then
            Share(Others, R, R2, R3, R4);
        Lib.InsertEmpty(R, Count);
        if not GetRow1 then
            Share(Others, R, R2, R3, R4)
        else begin
            R2.Get(1);
            if Others >= 2 then
                R3.Get(1);
            if Others >= 3 then
                R4.Get(1);
        end;
        R.Key1 := Count + 1;
        Lib.Write(R, 'X');
        Result := 'H=' + Lib.InHand(R2);
        if Others >= 2 then
            Result += Lib.InHand(R3);
        if Others >= 3 then
            Result += Lib.InHand(R4);
        R.Insert();
        Result += ' R=' + Lib.Rows(R, Count + 1);
        if Others >= 1 then
            Result += ' 2=' + Lib.Rows(R2, Count + 1);
        if Others >= 2 then
            Result += ' 3=' + Lib.Rows(R3, Count + 1);
        if Others >= 3 then
            Result += ' 4=' + Lib.Rows(R4, Count + 1);
    end;

    local procedure Share(Others: Integer; var R: Record "LT BCP Other" temporary; var R2: Record "LT BCP Other" temporary; var R3: Record "LT BCP Other" temporary; var R4: Record "LT BCP Other" temporary)
    begin
        if Others >= 1 then
            R2.Copy(R, true);
        if Others >= 2 then
            R3.Copy(R, true);
        if Others >= 3 then
            R4.Copy(R, true);
    end;
}
