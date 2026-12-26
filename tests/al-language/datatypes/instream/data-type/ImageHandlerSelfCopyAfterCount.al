// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copystream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Blob (60008); System Application "Temp Blob", "Base64 Convert"
// Probe (al-runner issue 10021, round 2 of the runner review): the InStream that a CopyStream with a byte count left, when the copy goes
// from an InStream into an OutStream of the same Blob and ends inside the Blob or past its end. Blobs of 10 bytes (abcdefghij) and 6 bytes
// (abcdef), a Count of 3, 4 and 5, three steps before the copy (none; the InStream read 2 characters; WriteText('X') through the
// OutStream), on a Temp Blob, a temporary row and a stored row read with Get + CalcFields. After the copy: EOS, Position and the text
// the copied-from InStream reads (tests ending in _InStream), or a copy of what it has left into another Temp Blob and its EOS and
// Position after that (tests ending in _Elsewhere). Then the length and bytes (Base64) of the Blob, read through a new InStream.
// Object id 74956.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three, and the same on the Temp Blob, the temporary row and the stored row):
//   - The copy never raises for a Count of 3, 4 or 5 on these Blobs. It writes the Count bytes the InStream reads over the Blob from where the
//     streams stand (the start, or 1 after WriteText('X')), and the InStream then stands Count bytes beyond the end of that write: its Position
//     is the start + 2 * Count + 1, whatever the length of the Blob (7, 9 and 11 from the start; 8, 10 and 12 after WriteText('X')).
//   - 10-byte Blob, Count 3: the Blob is abcabcghij, EOS No, Position 7, ReadText gives ghij; a copy of the rest into another Temp Blob gives ghij
//     (4 bytes) and leaves EOS Yes at Position 11. Count 4: abcdabcdij, Position 9, ij. Count 5: abcdeabcde, EOS Yes, Position 11, nothing left.
//   - 6-byte Blob: Count 3 ends at the end of the Blob (abcabc, EOS Yes, Position 7, nothing left); Count 4 ends past it (the Blob grows to 8 bytes,
//     abcdabcd, Position 9) and Count 5 too (10 bytes, abcdeabcde, Position 11). A copy of the rest gives 0 bytes.
//   - After WriteText('X') the Blob starts with X and the copy begins at byte 2 (10-byte Blob, Count 3: Xbcdbcdhij, Position 8, ReadText hij).
//   - A read of 2 characters before the OutStream is created changes nothing against no read.

using System.Utilities;
using System.Text;

codeunit 74956 "LT IH Self Copy After Count"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(Kind: Integer; Len: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    var
        Stored: Record "ALT Blob";
        OutStr: OutStream;
        Text: Text;
    begin
        if Len = 10 then
            Text := 'abcdefghij'
        else
            Text := 'abcdef';
        Stored.SetFilter(Code, 'HOLD*');
        Stored.DeleteAll();
        case Kind of
            1:
                begin
                    TempBlob.CreateOutStream(OutStr);
                    OutStr.WriteText(Text);
                end;
            2:
                begin
                    TempRow.Code := 'HOLD2';
                    TempRow.Insert();
                    TempRow.Data.CreateOutStream(OutStr);
                    OutStr.WriteText(Text);
                end;
            4:
                begin
                    Stored.Code := 'HOLD4';
                    Stored.Data.CreateOutStream(OutStr);
                    OutStr.WriteText(Text);
                    Stored.Insert();
                    DbRow.Get(Stored.Code);
                    DbRow.CalcFields(Data);
                end;
        end;
    end;

    local procedure CreateIn(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var InStr: InStream)
    begin
        case Kind of
            1:
                TempBlob.CreateInStream(InStr);
            2:
                TempRow.Data.CreateInStream(InStr);
            else
                DbRow.Data.CreateInStream(InStr);
        end;
    end;

    local procedure CreateOut(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var OutStr: OutStream)
    begin
        case Kind of
            1:
                TempBlob.CreateOutStream(OutStr);
            2:
                TempRow.Data.CreateOutStream(OutStr);
            else
                DbRow.Data.CreateOutStream(OutStr);
        end;
    end;

    local procedure Len(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"): Integer
    begin
        case Kind of
            1:
                exit(TempBlob.Length());
            2:
                exit(TempRow.Data.Length());
            else
                exit(DbRow.Data.Length());
        end;
    end;

    [TryFunction]
    local procedure TryCopy(var OutStr: OutStream; var InStr: InStream; Count: Integer)
    begin
        CopyStream(OutStr, InStr, Count);
    end;

    [TryFunction]
    local procedure TryCopyRest(var OutStr: OutStream; var InStr: InStream)
    begin
        CopyStream(OutStr, InStr);
    end;

    // Pre: 0 nothing, 1 the InStream reads 2 characters, 2 WriteText('X') through the OutStream. Elsewhere: copy what the InStream has
    // left into another Temp Blob after the counted copy and observe its EOS and Position, else observe them right after the copy and read the rest.
    local procedure Run(var Observer: Codeunit "Probe Observer"; Kind: Integer; BlobLen: Integer; Pre: Integer; Count: Integer; Elsewhere: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        TempRow: Record "ALT Blob" temporary;
        DbRow: Record "ALT Blob";
        Base64: Codeunit "Base64 Convert";
        Other: Codeunit "Temp Blob";
        InStr: InStream;
        Check: InStream;
        OutStr: OutStream;
        OtherOut: OutStream;
        Tag: Text;
        Part: Text;
        Rest: Text;
        Ok: Boolean;
    begin
        Tag := 'count ' + Format(Count);
        Seed(Kind, BlobLen, TempBlob, TempRow, DbRow);
        CreateIn(Kind, TempBlob, TempRow, DbRow, InStr);
        if Pre = 1 then
            InStr.ReadText(Part, 2);
        CreateOut(Kind, TempBlob, TempRow, DbRow, OutStr);
        if Pre = 2 then
            OutStr.WriteText('X');
        ClearLastError();
        Ok := TryCopy(OutStr, InStr, Count);
        Observer.Observe(Tag + ' copy ok', Format(Ok));
        if not Ok then
            Observer.ObserveError(Tag + ' copy error');
        if Elsewhere then begin
            Other.CreateOutStream(OtherOut);
            ClearLastError();
            Ok := TryCopyRest(OtherOut, InStr);
            Observer.Observe(Tag + ' elsewhere ok', Format(Ok));
            if not Ok then
                Observer.ObserveError(Tag + ' elsewhere error');
            Observer.Observe(Tag + ' elsewhere length', Format(Other.Length()));
            Other.CreateInStream(Check);
            Observer.Observe(Tag + ' elsewhere bytes', Base64.ToBase64(Check));
            Observer.Observe(Tag + ' in eos', Format(InStr.EOS()));
            Observer.Observe(Tag + ' in position', Format(InStr.Position()));
        end else begin
            Observer.Observe(Tag + ' in eos', Format(InStr.EOS()));
            Observer.Observe(Tag + ' in position', Format(InStr.Position()));
            InStr.ReadText(Rest);
            Observer.Observe(Tag + ' in text', Rest);
        end;
        Observer.Observe(Tag + ' length', Format(Len(Kind, TempBlob, TempRow, DbRow)));
        CreateIn(Kind, TempBlob, TempRow, DbRow, Check);
        Observer.Observe(Tag + ' bytes', Base64.ToBase64(Check));
    end;

    [Test]
    procedure AfterCount_TempBlob_10Bytes_Fresh_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 0, 3, false);
        Run(Observer, 1, 10, 0, 4, false);
        Run(Observer, 1, 10, 0, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', 'ghij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', 'ij');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_10Bytes_Fresh_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 0, 3, true);
        Run(Observer, 1, 10, 0, 4, true);
        Run(Observer, 1, 10, 0, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '4');
        Observer.Expect('count 3 elsewhere bytes', 'Z2hpag==');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '2');
        Observer.Expect('count 4 elsewhere bytes', 'aWo=');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_10Bytes_AfterRead_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 1, 3, false);
        Run(Observer, 1, 10, 1, 4, false);
        Run(Observer, 1, 10, 1, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', 'ghij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', 'ij');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_10Bytes_AfterRead_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 1, 3, true);
        Run(Observer, 1, 10, 1, 4, true);
        Run(Observer, 1, 10, 1, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '4');
        Observer.Expect('count 3 elsewhere bytes', 'Z2hpag==');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '2');
        Observer.Expect('count 4 elsewhere bytes', 'aWo=');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_10Bytes_AfterWriteText_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 2, 3, false);
        Run(Observer, 1, 10, 2, 4, false);
        Run(Observer, 1, 10, 2, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 in text', 'hij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZGhpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 in text', 'j');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rlag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_10Bytes_AfterWriteText_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 2, 3, true);
        Run(Observer, 1, 10, 2, 4, true);
        Run(Observer, 1, 10, 2, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '3');
        Observer.Expect('count 3 elsewhere bytes', 'aGlq');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZGhpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '1');
        Observer.Expect('count 4 elsewhere bytes', 'ag==');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rlag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_6Bytes_Fresh_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 6, 0, 3, false);
        Run(Observer, 1, 6, 0, 4, false);
        Run(Observer, 1, 6, 0, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_6Bytes_Fresh_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 6, 0, 3, true);
        Run(Observer, 1, 6, 0, 4, true);
        Run(Observer, 1, 6, 0, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_6Bytes_AfterRead_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 6, 1, 3, false);
        Run(Observer, 1, 6, 1, 4, false);
        Run(Observer, 1, 6, 1, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_6Bytes_AfterRead_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 6, 1, 3, true);
        Run(Observer, 1, 6, 1, 4, true);
        Run(Observer, 1, 6, 1, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_6Bytes_AfterWriteText_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 6, 2, 3, false);
        Run(Observer, 1, 6, 2, 4, false);
        Run(Observer, 1, 6, 2, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '9');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rl');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempBlob_6Bytes_AfterWriteText_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 6, 2, 3, true);
        Run(Observer, 1, 6, 2, 4, true);
        Run(Observer, 1, 6, 2, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 length', '9');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rl');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_10Bytes_Fresh_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 10, 0, 3, false);
        Run(Observer, 2, 10, 0, 4, false);
        Run(Observer, 2, 10, 0, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', 'ghij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', 'ij');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_10Bytes_Fresh_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 10, 0, 3, true);
        Run(Observer, 2, 10, 0, 4, true);
        Run(Observer, 2, 10, 0, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '4');
        Observer.Expect('count 3 elsewhere bytes', 'Z2hpag==');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '2');
        Observer.Expect('count 4 elsewhere bytes', 'aWo=');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_10Bytes_AfterRead_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 10, 1, 3, false);
        Run(Observer, 2, 10, 1, 4, false);
        Run(Observer, 2, 10, 1, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', 'ghij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', 'ij');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_10Bytes_AfterRead_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 10, 1, 3, true);
        Run(Observer, 2, 10, 1, 4, true);
        Run(Observer, 2, 10, 1, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '4');
        Observer.Expect('count 3 elsewhere bytes', 'Z2hpag==');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '2');
        Observer.Expect('count 4 elsewhere bytes', 'aWo=');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_10Bytes_AfterWriteText_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 10, 2, 3, false);
        Run(Observer, 2, 10, 2, 4, false);
        Run(Observer, 2, 10, 2, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 in text', 'hij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZGhpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 in text', 'j');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rlag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_10Bytes_AfterWriteText_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 10, 2, 3, true);
        Run(Observer, 2, 10, 2, 4, true);
        Run(Observer, 2, 10, 2, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '3');
        Observer.Expect('count 3 elsewhere bytes', 'aGlq');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZGhpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '1');
        Observer.Expect('count 4 elsewhere bytes', 'ag==');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rlag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_6Bytes_Fresh_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 0, 3, false);
        Run(Observer, 2, 6, 0, 4, false);
        Run(Observer, 2, 6, 0, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_6Bytes_Fresh_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 0, 3, true);
        Run(Observer, 2, 6, 0, 4, true);
        Run(Observer, 2, 6, 0, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_6Bytes_AfterRead_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 1, 3, false);
        Run(Observer, 2, 6, 1, 4, false);
        Run(Observer, 2, 6, 1, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_6Bytes_AfterRead_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 1, 3, true);
        Run(Observer, 2, 6, 1, 4, true);
        Run(Observer, 2, 6, 1, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_6Bytes_AfterWriteText_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 2, 3, false);
        Run(Observer, 2, 6, 2, 4, false);
        Run(Observer, 2, 6, 2, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '9');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rl');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_TempRow_6Bytes_AfterWriteText_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 2, 3, true);
        Run(Observer, 2, 6, 2, 4, true);
        Run(Observer, 2, 6, 2, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 length', '9');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rl');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_10Bytes_Fresh_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 10, 0, 3, false);
        Run(Observer, 4, 10, 0, 4, false);
        Run(Observer, 4, 10, 0, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', 'ghij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', 'ij');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_10Bytes_Fresh_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 10, 0, 3, true);
        Run(Observer, 4, 10, 0, 4, true);
        Run(Observer, 4, 10, 0, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '4');
        Observer.Expect('count 3 elsewhere bytes', 'Z2hpag==');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '2');
        Observer.Expect('count 4 elsewhere bytes', 'aWo=');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_10Bytes_AfterRead_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 10, 1, 3, false);
        Run(Observer, 4, 10, 1, 4, false);
        Run(Observer, 4, 10, 1, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', 'ghij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', 'ij');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_10Bytes_AfterRead_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 10, 1, 3, true);
        Run(Observer, 4, 10, 1, 4, true);
        Run(Observer, 4, 10, 1, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '4');
        Observer.Expect('count 3 elsewhere bytes', 'Z2hpag==');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'YWJjYWJjZ2hpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '2');
        Observer.Expect('count 4 elsewhere bytes', 'aWo=');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Rpag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_10Bytes_AfterWriteText_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 10, 2, 3, false);
        Run(Observer, 4, 10, 2, 4, false);
        Run(Observer, 4, 10, 2, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'No');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 in text', 'hij');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZGhpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'No');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 in text', 'j');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rlag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_10Bytes_AfterWriteText_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 10, 2, 3, true);
        Run(Observer, 4, 10, 2, 4, true);
        Run(Observer, 4, 10, 2, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '3');
        Observer.Expect('count 3 elsewhere bytes', 'aGlq');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '11');
        Observer.Expect('count 3 length', '10');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZGhpag==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '1');
        Observer.Expect('count 4 elsewhere bytes', 'ag==');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '11');
        Observer.Expect('count 4 length', '10');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rlag==');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_6Bytes_Fresh_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 0, 3, false);
        Run(Observer, 4, 6, 0, 4, false);
        Run(Observer, 4, 6, 0, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_6Bytes_Fresh_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 0, 3, true);
        Run(Observer, 4, 6, 0, 4, true);
        Run(Observer, 4, 6, 0, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_6Bytes_AfterRead_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 1, 3, false);
        Run(Observer, 4, 6, 1, 4, false);
        Run(Observer, 4, 6, 1, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_6Bytes_AfterRead_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 1, 3, true);
        Run(Observer, 4, 6, 1, 4, true);
        Run(Observer, 4, 6, 1, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '7');
        Observer.Expect('count 3 length', '6');
        Observer.Expect('count 3 bytes', 'YWJjYWJj');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '9');
        Observer.Expect('count 4 length', '8');
        Observer.Expect('count 4 bytes', 'YWJjZGFiY2Q=');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '11');
        Observer.Expect('count 5 length', '10');
        Observer.Expect('count 5 bytes', 'YWJjZGVhYmNkZQ==');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_6Bytes_AfterWriteText_InStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 2, 3, false);
        Run(Observer, 4, 6, 2, 4, false);
        Run(Observer, 4, 6, 2, 5, false);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 in text', '');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 in text', '');
        Observer.Expect('count 4 length', '9');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rl');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 in text', '');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure AfterCount_StoredRow_6Bytes_AfterWriteText_Elsewhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 6, 2, 3, true);
        Run(Observer, 4, 6, 2, 4, true);
        Run(Observer, 4, 6, 2, 5, true);
        Observer.Expect('count 3 copy ok', 'Yes');
        Observer.Expect('count 3 elsewhere ok', 'Yes');
        Observer.Expect('count 3 elsewhere length', '0');
        Observer.Expect('count 3 elsewhere bytes', '');
        Observer.Expect('count 3 in eos', 'Yes');
        Observer.Expect('count 3 in position', '8');
        Observer.Expect('count 3 length', '7');
        Observer.Expect('count 3 bytes', 'WGJjZGJjZA==');
        Observer.Expect('count 4 copy ok', 'Yes');
        Observer.Expect('count 4 elsewhere ok', 'Yes');
        Observer.Expect('count 4 elsewhere length', '0');
        Observer.Expect('count 4 elsewhere bytes', '');
        Observer.Expect('count 4 in eos', 'Yes');
        Observer.Expect('count 4 in position', '10');
        Observer.Expect('count 4 length', '9');
        Observer.Expect('count 4 bytes', 'WGJjZGViY2Rl');
        Observer.Expect('count 5 copy ok', 'Yes');
        Observer.Expect('count 5 elsewhere ok', 'Yes');
        Observer.Expect('count 5 elsewhere length', '0');
        Observer.Expect('count 5 elsewhere bytes', '');
        Observer.Expect('count 5 in eos', 'Yes');
        Observer.Expect('count 5 in position', '12');
        Observer.Expect('count 5 length', '11');
        Observer.Expect('count 5 bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;
}
