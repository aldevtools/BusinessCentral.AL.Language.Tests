// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); tables "LT BCP Other" (97752), "ALT Blob" (60008)
// Area: by-value parameter, Variant, assigned record and Blob, TransferFields,
//   "Temp Blob", RecordRef, FieldRef, array element, two streams.
// Probe: written against real BC for al-runner issue 6924. Related pin: streams/TempBlobEmptyInsertShare.al.
// Facts: a temporary row is inserted while its Blob is empty, another holder of that Blob exists, then the same record
//   variable moves to another key, writes text into its Blob and (mostly) inserts again. What the holder and the rows
//   hold afterwards. '0' = a row (or a holder) without a Blob value, '-' = no row, else the text of the Blob.
// What BC did (28.5): each holder keeps the empty Blob and the rows stay empty.
// BC versions: 27.5+

codeunit 90305 "LT TBH Other Holders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBH Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ByValueParameter()
    begin
        Observer.Observe('result', ByValueParameterCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure ByValueParameterCell(): Text
    var
        R: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        exit(ByValue(R, R));
    end;

    [Test]
    procedure LocalVariant()
    begin
        Observer.Observe('result', LocalVariantCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure LocalVariantCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        V: Variant;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        V := R;
        MoveAndWrite(R);
        R5 := V;
        exit(After(R5, R));
    end;

    [Test]
    procedure AssignedRecord()
    begin
        Observer.Observe('result', AssignedRecordCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure AssignedRecordCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        R5 := R;
        MoveAndWrite(R);
        exit(After(R5, R));
    end;

    [Test]
    procedure AssignedBlob()
    begin
        Observer.Observe('result', AssignedBlobCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure AssignedBlobCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        R5.Data := R.Data;
        MoveAndWrite(R);
        exit(After(R5, R));
    end;

    [Test]
    procedure TransferredRecord()
    begin
        Observer.Observe('result', TransferredRecordCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure TransferredRecordCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        R5.TransferFields(R);
        MoveAndWrite(R);
        exit(After(R5, R));
    end;

    [Test]
    procedure TempBlobFromRecord()
    begin
        Observer.Observe('result', TempBlobFromRecordCell());
        Observer.Expect('result', 'No H=0 R=000X');
        Observer.Verify();
    end;

    local procedure TempBlobFromRecordCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        TempBlob: Codeunit "Temp Blob";
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        TempBlob.FromRecord(R, R.FieldNo(Data));
        MoveAndWrite(R);
        exit(Format(TempBlob.HasValue()) + ' ' + After(R5, R));
    end;

    [Test]
    procedure RecordRefOnRow1()
    begin
        Observer.Observe('result', RecordRefOnRow1Cell());
        Observer.Expect('result', 'H=0 R=000X F=000X');
        Observer.Verify();
    end;

    local procedure RecordRefOnRow1Cell(): Text
    var
        R: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        RecRef.GetTable(R);
        RecRef.FindFirst();
        MoveAndWrite(R);
        exit(After(R5, R) + ' F=' + Lib.RefRows(RecRef));
    end;

    [Test]
    procedure RecordRefCopyShared()
    begin
        Observer.Observe('result', RecordRefCopySharedCell());
        Observer.Expect('result', 'H=0 R=000X F=000X G=000X');
        Observer.Verify();
    end;

    local procedure RecordRefCopySharedCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        RecRef.GetTable(R);
        RecRef2.Open(Database::"LT BCP Other", true);
        RecRef2.Copy(RecRef, true);
        MoveAndWrite(R);
        exit(After(R5, R) + ' F=' + Lib.RefRows(RecRef) + ' G=' + Lib.RefRows(RecRef2));
    end;

    [Test]
    procedure FieldRefHeld()
    begin
        Observer.Observe('result', FieldRefHeldCell());
        Observer.Expect('result', 'No H=0 R=000X');
        Observer.Verify();
    end;

    local procedure FieldRefHeldCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        TempBlob: Codeunit "Temp Blob";
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        RecRef.GetTable(R);
        FldRef := RecRef.Field(2);
        MoveAndWrite(R);
        TempBlob.FromFieldRef(FldRef);
        exit(Format(TempBlob.HasValue()) + ' ' + After(R5, R));
    end;

    [Test]
    procedure InStreamOnTheRowOfAnotherVariable()
    begin
        Observer.Observe('result', InStreamOnTheRowOfAnotherVariableCell());
        Observer.Expect('result', 'I= H=0 R=000X');
        Observer.Verify();
    end;

    local procedure InStreamOnTheRowOfAnotherVariableCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
        I: InStream;
        T: Text;
    begin
        R5.Copy(R, true);
        Lib.InsertEmpty(R, 3);
        R5.Get(1);
        R5.CalcFields(Data);
        R5.Data.CreateInStream(I, TextEncoding::UTF8);
        MoveAndWrite(R);
        I.ReadText(T);
        exit('I=' + T + ' ' + After(R5, R));
    end;

    [Test]
    procedure TwoInStreamsAndAnOutStream()
    begin
        Observer.Observe('result', TwoInStreamsAndAnOutStreamCell());
        Observer.Expect('result', 'I= H=0 R=000X');
        Observer.Verify();
    end;

    local procedure TwoInStreamsAndAnOutStreamCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
        I: InStream;
        I2: InStream;
        O: OutStream;
        T: Text;
        T2: Text;
    begin
        Lib.InsertEmpty(R, 3);
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        R.Data.CreateInStream(I2, TextEncoding::UTF8);
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        MoveAndWrite(R);
        I.ReadText(T);
        I2.ReadText(T2);
        exit('I=' + T + T2 + ' ' + After(R5, R));
    end;

    [Test]
    procedure VariableReadRow2BeforeTheMove()
    begin
        Observer.Observe('result', VariableReadRow2BeforeTheMoveCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure VariableReadRow2BeforeTheMoveCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R, 3);
        R.Get(2);
        MoveAndWrite(R);
        exit(After(R5, R));
    end;

    [Test]
    procedure InStreamAlreadyRead()
    begin
        Observer.Observe('result', InStreamAlreadyReadCell());
        Observer.Expect('result', 'I= R=0X');
        Observer.Verify();
    end;

    local procedure InStreamAlreadyReadCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        I: InStream;
        T: Text;
    begin
        Lib.InsertEmpty(R, 1);
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
        R.Key1 := 2;
        Lib.Write(R, 'X');
        I.ReadText(T);
        R.Insert();
        exit('I=' + T + ' R=' + Lib.Rows(R, 2));
    end;

    [Test]
    procedure ArrayElementOnRow1()
    var
        R: array[3] of Record "LT BCP Other" temporary;
    begin
        Lib.InsertEmpty(R[1], 3);
        R[2].Get(1);
        R[3].Get(3);
        MoveAndWrite(R[1]);
        Observer.Observe('result', After(R[2], R[1]));
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure ByValue(R5: Record "LT BCP Other" temporary; var R: Record "LT BCP Other" temporary): Text
    begin
        MoveAndWrite(R);
        exit(After(R5, R));
    end;

    local procedure MoveAndWrite(var R: Record "LT BCP Other" temporary)
    begin
        R.Key1 := 4;
        Lib.Write(R, 'X');
    end;

    // The Blob in the hand of the other holder, then the rows.
    local procedure After(var Held: Record "LT BCP Other" temporary; var R: Record "LT BCP Other" temporary) Result: Text
    begin
        Result := 'H=' + Lib.InHand(Held);
        R.Insert();
        Result += ' R=' + Lib.Rows(R, 4);
    end;
}
