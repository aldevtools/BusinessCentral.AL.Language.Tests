// Shared read and write helpers of the LT TBH tests (no state).
codeunit 90300 "LT TBH Lib"
{
    procedure InsertEmpty(var R: Record "LT BCP Other" temporary; Count: Integer)
    var
        i: Integer;
    begin
        for i := 1 to Count do begin
            R.Key1 := i;
            R.Insert();
        end;
    end;

    procedure Write(var R: Record "LT BCP Other" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    // The rows 1 to Last in order: '-' no row, '0' a row without a Blob value, else the text of its Blob.
    procedure Rows(var R: Record "LT BCP Other" temporary; Last: Integer) Result: Text
    var
        K: Integer;
    begin
        for K := 1 to Last do
            if not R.Get(K) then
                Result += '-'
            else begin
                R.CalcFields(Data);
                Result += InHand(R);
            end;
    end;

    procedure InHand(var R: Record "LT BCP Other" temporary) Result: Text
    var
        I: InStream;
    begin
        if not R.Data.HasValue() then
            exit('0');
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(Result);
    end;

    // The same rows, read through a RecordRef on the table.
    procedure RefRows(var RecRef: RecordRef) Result: Text
    var
        TempBlob: Codeunit "Temp Blob";
        I: InStream;
        T: Text;
    begin
        if not RecRef.FindSet() then
            exit('-');
        repeat
            Clear(TempBlob);
            TempBlob.FromRecordRef(RecRef, 2);
            if not TempBlob.HasValue() then
                Result += '0'
            else begin
                TempBlob.CreateInStream(I, TextEncoding::UTF8);
                T := '';
                I.ReadText(T);
                Result += T;
            end;
        until RecRef.Next() = 0;
    end;

    procedure ReadAll(var I: InStream) Result: Text
    begin
        I.ReadText(Result);
    end;

    procedure MoveAndWrite(var R: Record "LT BCP Other" temporary)
    begin
        R.Key1 := 4;
        Write(R, 'X');
    end;

    // The Blob in the hand of the other holder, then the rows.
    procedure After(var Held: Record "LT BCP Other" temporary; var R: Record "LT BCP Other" temporary) Result: Text
    begin
        Result := 'H=' + InHand(Held);
        R.Insert();
        Result += ' R=' + Rows(R, 4);
    end;

    // The whole cell on one record: three empty rows, the key moved, the write, the Insert.
    procedure WriteRow4(var R: Record "LT BCP Other" temporary)
    begin
        InsertEmpty(R, 3);
        MoveAndWrite(R);
        R.Insert();
    end;
}
