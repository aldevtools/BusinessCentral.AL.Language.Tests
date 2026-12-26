// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copystream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Blob (60008); System Application "Base64 Convert"
// Probe (al-runner issue 10021, round 2 of the runner review): CopyStream from an InStream into an OutStream of the same Blob when the
// record's CalcFields or Modify runs at one place between the streams. The Blob holds 'abcdef'. Holders: a temporary record, a stored
// record read with Get only, a stored record read with Get + CalcFields. Places: CalcFields of the Blob before CreateInStream, between
// CreateInStream and CreateOutStream, after CreateOutStream, and after WriteText('X') through the OutStream; Modify of the record between
// CreateInStream and CreateOutStream, after CreateOutStream and after WriteText('X'). Each place copies the whole Blob and then a count
// of 3 in a second run. Observed: whether the copy raised, the length and bytes (Base64) of the Blob read back through a new InStream,
// the copied-from InStream's EOS and Position. Object id 74957.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three):
//   - Stored record, Get + CalcFields before the streams: Modify at any place, and CalcFields before CreateInStream, between the streams or
//     after CreateOutStream, give the same as no call: the whole Blob doubles (12 bytes, Position 13), a Count of 3 gives abcabc (6 bytes,
//     Position 7). After WriteText('X') a Modify keeps the X (Xbcdefbcdef, 11 bytes, Position 12; Count 3 gives Xbcdbcd, 7 bytes, Position 8);
//     a CalcFields there reloads the Blob and the X is gone (abcdefbcdef, 11 bytes, Position 12; Count 3 abcdbcd, 7 bytes, Position 8).
//   - Stored record, Get only (no data loaded): CalcFields at any place loads the Blob and then gives what the case above gives, the X gone
//     after WriteText('X'). Modify at any place leaves the Blob without bytes: the whole copy writes nothing (Position 1), after WriteText('X')
//     the Blob is the one byte X, and a Count of 3 raises InvalidStreamLength "An invalid length 3 was specified in stream function. 0 was
//     expected.". After that error the Blob reads length 12 with no bytes (Modify before the OutStream) or 1 byte (after WriteText).
//   - Temporary record: CalcFields before CreateInStream and Modify at any place give the same as no call (12 bytes doubled and abcabc; after
//     WriteText('X') Xbcdefbcdef and Xbcdbcd). CalcFields between CreateInStream and CreateOutStream makes the new OutStream write elsewhere: the
//     Blob stays abcdef (6 bytes), the whole copy leaves the InStream at Position 7, a Count of 3 at Position 4 with EOS No. CalcFields after
//     CreateOutStream also leaves abcdef (Position 13, and 7 for Count 3); CalcFields after WriteText('X') leaves Xbcdef (Position 12, and 8).

using System.Utilities;
using System.Text;

codeunit 74957 "LT IH Self Copy CalcFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    var
        Stored: Record "ALT Blob";
        OutStr: OutStream;
    begin
        Stored.SetFilter(Code, 'HOLD*');
        Stored.DeleteAll();
        if Kind = 2 then begin
            TempRow.Code := 'HOLD2';
            TempRow.Insert();
            TempRow.Data.CreateOutStream(OutStr);
            OutStr.WriteText('abcdef');
        end else begin
            Stored.Code := 'HOLD' + Format(Kind);
            Stored.Data.CreateOutStream(OutStr);
            OutStr.WriteText('abcdef');
            Stored.Insert();
            DbRow.Get(Stored.Code);
            if Kind = 4 then
                DbRow.CalcFields(Data);
        end;
    end;

    local procedure CreateIn(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var InStr: InStream)
    begin
        if Kind = 2 then
            TempRow.Data.CreateInStream(InStr)
        else
            DbRow.Data.CreateInStream(InStr);
    end;

    local procedure CreateOut(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var OutStr: OutStream)
    begin
        if Kind = 2 then
            TempRow.Data.CreateOutStream(OutStr)
        else
            DbRow.Data.CreateOutStream(OutStr);
    end;

    local procedure Calc(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    begin
        if Kind = 2 then
            TempRow.CalcFields(Data)
        else
            DbRow.CalcFields(Data);
    end;

    local procedure ModifyRow(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    begin
        if Kind = 2 then
            TempRow.Modify()
        else
            DbRow.Modify();
    end;

    local procedure Len(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"): Integer
    begin
        if Kind = 2 then
            exit(TempRow.Data.Length());
        exit(DbRow.Data.Length());
    end;

    [TryFunction]
    local procedure TryCopy(var OutStr: OutStream; var InStr: InStream; Count: Integer)
    begin
        if Count = 0 then
            CopyStream(OutStr, InStr)
        else
            CopyStream(OutStr, InStr, Count);
    end;

    // Place: 1 CalcFields before CreateInStream, 2 CalcFields between CreateInStream and CreateOutStream, 3 CalcFields after CreateOutStream,
    // 4 CalcFields after WriteText('X'), 5 Modify between CreateInStream and CreateOutStream, 6 Modify after CreateOutStream,
    // 7 Modify after WriteText('X'). Count 0 = the whole Blob.
    local procedure Run(var Observer: Codeunit "Probe Observer"; Kind: Integer; Place: Integer; Count: Integer)
    var
        TempRow: Record "ALT Blob" temporary;
        DbRow: Record "ALT Blob";
        Base64: Codeunit "Base64 Convert";
        InStr: InStream;
        Check: InStream;
        OutStr: OutStream;
        Tag: Text;
        Ok: Boolean;
    begin
        Tag := 'count ' + Format(Count);
        Seed(Kind, TempRow, DbRow);
        if Place = 1 then
            Calc(Kind, TempRow, DbRow);
        CreateIn(Kind, TempRow, DbRow, InStr);
        if Place = 2 then
            Calc(Kind, TempRow, DbRow);
        if Place = 5 then
            ModifyRow(Kind, TempRow, DbRow);
        CreateOut(Kind, TempRow, DbRow, OutStr);
        if Place = 3 then
            Calc(Kind, TempRow, DbRow);
        if Place = 6 then
            ModifyRow(Kind, TempRow, DbRow);
        if Place in [4, 7] then begin
            OutStr.WriteText('X');
            if Place = 4 then
                Calc(Kind, TempRow, DbRow)
            else
                ModifyRow(Kind, TempRow, DbRow);
        end;
        ClearLastError();
        Ok := TryCopy(OutStr, InStr, Count);
        Observer.Observe(Tag + ' copy ok', Format(Ok));
        if not Ok then
            Observer.ObserveError(Tag + ' copy error');
        Observer.Observe(Tag + ' in eos', Format(InStr.EOS()));
        Observer.Observe(Tag + ' in position', Format(InStr.Position()));
        Observer.Observe(Tag + ' length', Format(Len(Kind, TempRow, DbRow)));
        CreateIn(Kind, TempRow, DbRow, Check);
        Observer.Observe(Tag + ' bytes', Base64.ToBase64(Check));
    end;

    [Test]
    procedure CalcFieldsBeforeInStream_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 1, 0);
        Run(Observer, 2, 1, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsBetweenStreams_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 2, 0);
        Run(Observer, 2, 2, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '7');
        Observer.Expect('count 0 length', '6');
        Observer.Expect('count 0 bytes', 'YWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '4');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsAfterOutStream_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 3, 0);
        Run(Observer, 2, 3, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '6');
        Observer.Expect('count 0 bytes', 'YWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsAfterWriteText_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 4, 0);
        Run(Observer, 2, 4, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '12');
        Observer.Expect('count 0 length', '6');
        Observer.Expect('count 0 bytes', 'WGJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'WGJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyBetweenStreams_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 5, 0);
        Run(Observer, 2, 5, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAfterOutStream_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 0);
        Run(Observer, 2, 6, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAfterWriteText_Copy_TempRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 7, 0);
        Run(Observer, 2, 7, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '12');
        Observer.Expect('count 0 length', '11');
        Observer.Expect('count 0 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsBeforeInStream_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 1, 0);
        Run(Observer, 5, 1, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsBetweenStreams_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 2, 0);
        Run(Observer, 5, 2, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsAfterOutStream_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 3, 0);
        Run(Observer, 5, 3, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsAfterWriteText_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 4, 0);
        Run(Observer, 5, 4, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '12');
        Observer.Expect('count 0 length', '11');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYmNkZWY=');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'YWJjZGJjZA==');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyBetweenStreams_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 5, 0);
        Run(Observer, 5, 5, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '1');
        Observer.Expect('count 0 length', '0');
        Observer.Expect('count 0 bytes', '');
        Observer.Expect('count 3 copy ok', 'No');
        Observer.Expect('count 3 copy error|text', 'An invalid length 3 was specified in stream function. 0 was expected.');
        Observer.Expect('count 3 copy error|code', 'InvalidStreamLength');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '1');
        Observer.Expect('count 3 length', '12');
        Observer.Expect('count 3 bytes', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAfterOutStream_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 6, 0);
        Run(Observer, 5, 6, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '1');
        Observer.Expect('count 0 length', '0');
        Observer.Expect('count 0 bytes', '');
        Observer.Expect('count 3 copy ok', 'No');
        Observer.Expect('count 3 copy error|text', 'An invalid length 3 was specified in stream function. 0 was expected.');
        Observer.Expect('count 3 copy error|code', 'InvalidStreamLength');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '1');
        Observer.Expect('count 3 length', '12');
        Observer.Expect('count 3 bytes', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAfterWriteText_Copy_StoredRowGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 7, 0);
        Run(Observer, 5, 7, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '2');
        Observer.Expect('count 0 length', '1');
        Observer.Expect('count 0 bytes', 'WA==');
        Observer.Expect('count 3 copy ok', 'No');
        Observer.Expect('count 3 copy error|text', 'An invalid length 3 was specified in stream function. 0 was expected.');
        Observer.Expect('count 3 copy error|code', 'InvalidStreamLength');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '1');
        Observer.Expect('count 3 length', '1');
        Observer.Expect('count 3 bytes', 'WA==');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsBeforeInStream_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 1, 0);
        Run(Observer, 4, 1, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsBetweenStreams_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 2, 0);
        Run(Observer, 4, 2, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsAfterOutStream_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 3, 0);
        Run(Observer, 4, 3, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsAfterWriteText_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 4, 0);
        Run(Observer, 4, 4, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '12');
        Observer.Expect('count 0 length', '11');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYmNkZWY=');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'YWJjZGJjZA==');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyBetweenStreams_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 5, 0);
        Run(Observer, 4, 5, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAfterOutStream_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 0);
        Run(Observer, 4, 6, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '13');
        Observer.Expect('count 0 length', '12');
        Observer.Expect('count 0 bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAfterWriteText_Copy_StoredRowGetCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 7, 0);
        Run(Observer, 4, 7, 3);
        Observer.Expect('count 0 copy ok', 'Yes');
        Observer.Expect('count 0 in eos', 'Yes');
        Observer.Expect('count 0 in position', '12');
        Observer.Expect('count 0 length', '11');
        Observer.Expect('count 0 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Verify();
    end;
}
