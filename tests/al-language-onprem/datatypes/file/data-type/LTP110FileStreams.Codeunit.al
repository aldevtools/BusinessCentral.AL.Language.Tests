// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 File.CreateInStream CreateOutStream
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Probe (aldevtools/BusinessCentral.AL.Runner#11695): the tests from File_OutStreamWriteTextLength_Utf8_WritesWholeText on, OutStream.Write(Text, Length) on a File
//   of every encoding, new or opened with Open and WriteMode. Measured locally on 28.5.54976.60507; 27.5 and 29.0 by CI.
// BC versions: 29 (27 and 28 by CI)
codeunit 61269 "LT P110 File Streams"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ErrHead(T: Text): Text
    var
        P1: Integer;
        P2: Integer;
        Cut: Integer;
    begin
        P1 := StrPos(T, '/');
        P2 := StrPos(T, '''');
        Cut := P1;
        if (Cut = 0) or ((P2 > 0) and (P2 < Cut)) then
            Cut := P2;
        if Cut > 0 then
            exit(CopyStr(T, 1, Cut - 1));
        exit(CopyStr(T, 1, 200));
    end;

    local procedure TempName(): Text
    begin
        exit(TemporaryPath() + DelChr(Format(CreateGuid()), '=', '{}-') + '.tmp');
    end;

    local procedure Cleanup(Name: Text)
    begin
        if File.Exists(Name) then
            File.Erase(Name);
    end;

    [Test]
    procedure P110_OutStreamThenInStream()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        OutS: OutStream;
        InS: InStream;
        P: Text;
        T1: Text;
        T2: Text;
    begin
        P := TempName();
        F.Create(P);
        F.CreateOutStream(OutS);
        OutS.WriteText('line one');
        OutS.WriteText();
        OutS.WriteText('line two');
        F.Close();
        F.Open(P);
        Observer.Observe('len', Format(F.Len()));
        F.CreateInStream(InS);
        InS.ReadText(T1);
        Observer.Observe('read1', '[' + T1 + ']');
        InS.ReadText(T2);
        Observer.Observe('read2', '[' + T2 + ']');
        Observer.Observe('eos_after_two', Format(InS.EOS()));
        InS.ReadText(T2);
        Observer.Observe('read3', '[' + T2 + ']');
        Observer.Observe('eos_end', Format(InS.EOS()));
        F.Close();
        Cleanup(P);
        Observer.Expect('len', '18');
        Observer.Expect('read1', '[line one]');
        Observer.Expect('read2', '[line two]');
        Observer.Expect('eos_after_two', 'Yes');
        Observer.Expect('read3', '[]');
        Observer.Expect('eos_end', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P110_StreamPositionAndLen()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        OutS: OutStream;
        InS: InStream;
        P: Text;
        I: Integer;
        I2: Integer;
    begin
        P := TempName();
        F.Create(P);
        F.CreateOutStream(OutS);
        OutS.Write(I);
        I := 4711;
        OutS.Write(I);
        Observer.Observe('len_after_outstream_writes', Format(F.Len()));
        Observer.Observe('pos_after_outstream_writes', Format(F.Pos()));
        F.Close();
        F.Open(P);
        F.CreateInStream(InS);
        InS.Read(I2);
        Observer.Observe('first_int', Format(I2));
        InS.Read(I2);
        Observer.Observe('second_int', Format(I2));
        Observer.Observe('file_pos_after_instream_read', Format(F.Pos()));
        F.Close();
        Cleanup(P);
        Observer.Expect('len_after_outstream_writes', '8');
        Observer.Expect('pos_after_outstream_writes', '8');
        Observer.Expect('first_int', '0');
        Observer.Expect('second_int', '4711');
        Observer.Expect('file_pos_after_instream_read', '8');
        Observer.Verify();
    end;

    [Test]
    procedure P110_CreateInStreamFromEmptyFile()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        InS: InStream;
        P: Text;
        T: Text;
    begin
        P := TempName();
        F.Create(P);
        F.Close();
        F.Open(P);
        F.CreateInStream(InS);
        Observer.Observe('eos', Format(InS.EOS()));
        InS.ReadText(T);
        Observer.Observe('read', '[' + T + ']');
        F.Close();
        Cleanup(P);
        Observer.Expect('eos', 'Yes');
        Observer.Expect('read', '[]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TInStream(var F: File; var InS: InStream)
    begin
        F.CreateInStream(InS);
    end;

    [TryFunction]
    local procedure TOutStream(var F: File; var OutS: OutStream)
    begin
        F.CreateOutStream(OutS);
    end;

    [TryFunction]
    local procedure TWriteOut(var OutS: OutStream)
    begin
        OutS.WriteText('late');
    end;

    [TryFunction]
    local procedure TReadIn(var InS: InStream; var T: Text)
    begin
        InS.ReadText(T);
    end;

    local procedure Rec(var Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe(Name, 'ok')
        else
            Observer.Observe(Name, 'error: ' + ErrHead(GetLastErrorText()) + ' code=' + GetLastErrorCode());
    end;

    [Test]
    procedure P110_StreamErrors()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        InS: InStream;
        OutS: OutStream;
        P: Text;
        T: Text;
    begin
        Rec(Observer, 'instream_unopened', TInStream(F, InS));
        Rec(Observer, 'outstream_unopened', TOutStream(F, OutS));
        P := TempName();
        F.Create(P);
        F.CreateOutStream(OutS);
        OutS.WriteText('abc');
        F.Close();
        Rec(Observer, 'write_to_outstream_after_close', TWriteOut(OutS));
        F.Open(P);
        F.CreateInStream(InS);
        F.Close();
        Rec(Observer, 'read_instream_after_close', TReadIn(InS, T));
        Rec(Observer, 'instream_after_close', TInStream(F, InS));
        Cleanup(P);
        Observer.Expect('instream_unopened', 'ok');
        Observer.Expect('outstream_unopened', 'error: The current setting of the WriteMode property is incompatible with the operation. code=StreamAccess');
        Observer.Expect('write_to_outstream_after_close', 'error: Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized. code=NotInitialized');
        Observer.Expect('read_instream_after_close', 'error: Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized. code=NotInitialized');
        Observer.Expect('instream_after_close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_Utf8_WritesWholeText()
    // CLAIM: on a stream of a File created with TextEncoding::UTF8, Write(Text, Length) writes the whole text and its terminator for every Length, as on a stream of a Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLength(Observer, 'Utf8');
        Observer.Expect('ascii_-1', '6/6:616263646500');
        Observer.Expect('ascii_0', '6/6:616263646500');
        Observer.Expect('ascii_2', '6/6:616263646500');
        Observer.Expect('ascii_5', '6/6:616263646500');
        Observer.Expect('ascii_9', '6/6:616263646500');
        Observer.Expect('latin_2', '7/7:61C3A9C3BC6200');
        Observer.Expect('pair_1', '7/7:61F09F98806200');
        Observer.Expect('pair_2', '7/7:61F09F98806200');
        Observer.Expect('pair_3', '7/7:61F09F98806200');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_Utf16_WritesWholeText()
    // CLAIM: on a stream of a File created with TextEncoding::UTF16, Write(Text, Length) writes the whole text and its terminator for every Length, as on a stream of a Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLength(Observer, 'Utf16');
        Observer.Expect('ascii_-1', '12/12:610062006300640065000000');
        Observer.Expect('ascii_0', '12/12:610062006300640065000000');
        Observer.Expect('ascii_2', '12/12:610062006300640065000000');
        Observer.Expect('ascii_5', '12/12:610062006300640065000000');
        Observer.Expect('ascii_9', '12/12:610062006300640065000000');
        Observer.Expect('latin_2', '10/10:6100E900FC0062000000');
        Observer.Expect('pair_1', '10/10:61003DD800DE62000000');
        Observer.Expect('pair_2', '10/10:61003DD800DE62000000');
        Observer.Expect('pair_3', '10/10:61003DD800DE62000000');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_Windows_CutsAtLength()
    // CLAIM: on a stream of a File created with TextEncoding::Windows, Write(Text, Length) writes the first Length UTF-16 units and a zero byte, as on a stream of a Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLength(Observer, 'Windows');
        Observer.Expect('ascii_-1', '6/6:616263646500');
        Observer.Expect('ascii_0', '1/1:00');
        Observer.Expect('ascii_2', '3/3:616200');
        Observer.Expect('ascii_5', '6/6:616263646500');
        Observer.Expect('ascii_9', '6/6:616263646500');
        Observer.Expect('latin_2', '3/3:61E900');
        Observer.Expect('pair_1', '2/2:6100');
        Observer.Expect('pair_2', '3/3:613F00');
        Observer.Expect('pair_3', '4/4:613F3F00');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_MsDos_CutsAtLength()
    // CLAIM: on a stream of a File created with TextEncoding::MSDos, Write(Text, Length) writes the first Length UTF-16 units and a zero byte, as on a stream of a Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLength(Observer, 'MsDos');
        Observer.Expect('ascii_-1', '6/6:616263646500');
        Observer.Expect('ascii_0', '1/1:00');
        Observer.Expect('ascii_2', '3/3:616200');
        Observer.Expect('ascii_5', '6/6:616263646500');
        Observer.Expect('ascii_9', '6/6:616263646500');
        Observer.Expect('latin_2', '3/3:618200');
        Observer.Expect('pair_1', '2/2:6100');
        Observer.Expect('pair_2', '3/3:613F00');
        Observer.Expect('pair_3', '4/4:613F3F00');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_Default_CutsAtLength()
    // CLAIM: on a stream of a File created without an encoding, Write(Text, Length) writes the first Length UTF-16 units and a zero byte, as on a stream of a Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLength(Observer, 'Default');
        Observer.Expect('ascii_-1', '6/6:616263646500');
        Observer.Expect('ascii_0', '1/1:00');
        Observer.Expect('ascii_2', '3/3:616200');
        Observer.Expect('ascii_5', '6/6:616263646500');
        Observer.Expect('ascii_9', '6/6:616263646500');
        Observer.Expect('latin_2', '3/3:618200');
        Observer.Expect('pair_1', '2/2:6100');
        Observer.Expect('pair_2', '3/3:613F00');
        Observer.Expect('pair_3', '4/4:613F3F00');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_TempFileAndSeek_SameRule()
    // CLAIM: a file of CreateTempFile and a file after Seek(0) give the bytes of Write(Text, Length) that a file of Create gives.
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        P: Text;
    begin
        F.CreateTempFile(TextEncoding::UTF8);
        WriteAndRead(Observer, F, 'temp_utf8', 'abcde', 2);
        F.CreateTempFile(TextEncoding::UTF16);
        WriteAndRead(Observer, F, 'temp_utf16', 'abcde', 2);
        F.CreateTempFile(TextEncoding::Windows);
        WriteAndRead(Observer, F, 'temp_windows', 'abcde', 2);
        F.CreateTempFile();
        WriteAndRead(Observer, F, 'temp_default', 'abcde', 2);
        P := TempName();
        F.Create(P, TextEncoding::UTF8);
        F.Seek(0);
        WriteAndRead(Observer, F, 'seek_utf8', 'abcde', 2);
        Cleanup(P);
        P := TempName();
        F.Create(P, TextEncoding::Windows);
        F.Seek(0);
        WriteAndRead(Observer, F, 'seek_windows', 'abcde', 2);
        Cleanup(P);
        Observer.Expect('temp_utf8', '6/6:616263646500');
        Observer.Expect('temp_utf16', '12/12:610062006300640065000000');
        Observer.Expect('temp_windows', '3/3:616200');
        Observer.Expect('temp_default', '3/3:616200');
        Observer.Expect('seek_utf8', '6/6:616263646500');
        Observer.Expect('seek_windows', '3/3:616200');
        Observer.Verify();
    end;

    local procedure EachLength(var Observer: Codeunit "Probe Observer"; Encoding: Text)
    var
        Pair: Text;
        Len: Integer;
        Lens: List of [Integer];
    begin
        Lens.Add(-1);
        Lens.Add(0);
        Lens.Add(2);
        Lens.Add(5);
        Lens.Add(9);
        foreach Len in Lens do
            InFile(Observer, Encoding, 'ascii', 'abcde', Len);
        InFile(Observer, Encoding, 'latin', 'aéüb', 2);
        Pair := 'a--b';
        Pair[2] := 55357;
        Pair[3] := 56832;
        for Len := 1 to 3 do
            InFile(Observer, Encoding, 'pair', Pair, Len);
    end;

    local procedure InFile(var Observer: Codeunit "Probe Observer"; Encoding: Text; Name: Text; V: Text; Len: Integer)
    var
        F: File;
        P: Text;
    begin
        P := TempName();
        case Encoding of
            'Utf8':
                F.Create(P, TextEncoding::UTF8);
            'Utf16':
                F.Create(P, TextEncoding::UTF16);
            'Windows':
                F.Create(P, TextEncoding::Windows);
            'MsDos':
                F.Create(P, TextEncoding::MSDos);
            else
                F.Create(P);
        end;
        WriteAndRead(Observer, F, Name + '_' + Format(Len, 0, 9), V, Len);
        Cleanup(P);
    end;

    // The result is '<return value>/<File.Len>:<bytes>'. Closes the file.
    local procedure WriteAndRead(var Observer: Codeunit "Probe Observer"; var F: File; Name: Text; V: Text; Len: Integer)
    var
        OutS: OutStream;
        InS: InStream;
        B: Byte;
        Digits: Text;
        Result: Text;
    begin
        Digits := '0123456789ABCDEF';
        F.CreateOutStream(OutS);
        Result := Format(OutS.Write(V, Len)) + '/' + Format(F.Len()) + ':';
        F.Seek(0);
        F.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Result += CopyStr(Digits, (B div 16) + 1, 1) + CopyStr(Digits, (B mod 16) + 1, 1);
        end;
        F.Close();
        Observer.Observe(Name, Result);
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_OpenedFile_Utf8_WritesWholeText()
    // CLAIM: on a stream of an existing file, opened with TextEncoding::UTF8 and WriteMode, Write(Text, Length) writes the whole text and its terminator for every Length, from the start of the file; the content behind it stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLengthOpened(Observer, 'Utf8');
        Observer.Expect('ascii_0', '6/20:6162636465005A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_2', '6/20:6162636465005A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_5', '6/20:6162636465005A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('latin_2', '7/20:61C3A9C3BC62005A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('pair_2', '7/20:61F09F988062005A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_OpenedFile_Utf16_WritesWholeText()
    // CLAIM: on a stream of an existing file, opened with TextEncoding::UTF16 and WriteMode, Write(Text, Length) writes the whole text and its terminator for every Length, from the start of the file; the content behind it stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLengthOpened(Observer, 'Utf16');
        Observer.Expect('ascii_0', '12/20:6100620063006400650000005A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_2', '12/20:6100620063006400650000005A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_5', '12/20:6100620063006400650000005A5A5A5A5A5A5A5A');
        Observer.Expect('latin_2', '10/20:6100E900FC00620000005A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('pair_2', '10/20:61003DD800DE620000005A5A5A5A5A5A5A5A5A5A');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_OpenedFile_Windows_CutsAtLength()
    // CLAIM: on a stream of an existing file, opened with TextEncoding::Windows and WriteMode, Write(Text, Length) writes the first Length characters and a zero byte, from the start of the file; the content behind it stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLengthOpened(Observer, 'Windows');
        Observer.Expect('ascii_0', '1/20:005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_2', '3/20:6162005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_5', '6/20:6162636465005A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('latin_2', '3/20:61E9005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('pair_2', '3/20:613F005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_OpenedFile_MsDos_CutsAtLength()
    // CLAIM: on a stream of an existing file, opened with TextEncoding::MSDos and WriteMode, Write(Text, Length) writes the first Length characters and a zero byte, from the start of the file; the content behind it stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLengthOpened(Observer, 'MsDos');
        Observer.Expect('ascii_0', '1/20:005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_2', '3/20:6162005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_5', '6/20:6162636465005A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('latin_2', '3/20:6182005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('pair_2', '3/20:613F005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_OpenedFile_Default_CutsAtLength()
    // CLAIM: on a stream of an existing file, opened without an encoding and WriteMode, Write(Text, Length) writes the first Length characters and a zero byte, from the start of the file; the content behind it stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        EachLengthOpened(Observer, 'Default');
        Observer.Expect('ascii_0', '1/20:005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_2', '3/20:6162005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('ascii_5', '6/20:6162636465005A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('latin_2', '3/20:6182005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Expect('pair_2', '3/20:613F005A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A');
        Observer.Verify();
    end;

    [Test]
    procedure File_OutStreamWriteTextLength_OpenedAgainOrShorter_SameRule()
    // CLAIM: a file that is shorter than the write, an empty one, one opened again with the variable that made it, one opened with TextMode, and one that Create makes again give the same bytes of Write(Text, Length).
    var
        F: File;
        Again: File;
        Observer: Codeunit "Probe Observer";
        P: Text;
    begin
        P := Existing(2);
        F.WriteMode(true);
        F.Open(P, TextEncoding::UTF8);
        WriteAndRead(Observer, F, 'short_utf8', 'abcde', 2);
        Cleanup(P);
        P := Existing(0);
        F.WriteMode(true);
        F.Open(P, TextEncoding::UTF8);
        WriteAndRead(Observer, F, 'empty_utf8', 'abcde', 2);
        Cleanup(P);
        P := TempName();
        MakeFile(Again, P, 12);
        Again.WriteMode(true);
        Again.Open(P, TextEncoding::UTF8);
        WriteAndRead(Observer, Again, 'again_utf8', 'abcde', 2);
        Cleanup(P);
        P := Existing(12);
        F.TextMode(true);
        F.WriteMode(true);
        F.Open(P, TextEncoding::UTF8);
        WriteAndRead(Observer, F, 'textmode_utf8', 'abcde', 2);
        Cleanup(P);
        P := Existing(12);
        F.Create(P, TextEncoding::UTF8);
        WriteAndRead(Observer, F, 'created_utf8', 'abcde', 2);
        Cleanup(P);
        Observer.Expect('short_utf8', '6/6:616263646500');
        Observer.Expect('empty_utf8', '6/6:616263646500');
        Observer.Expect('again_utf8', '6/12:6162636465005A5A5A5A5A5A');
        Observer.Expect('textmode_utf8', '6/12:6162636465005A5A5A5A5A5A');
        Observer.Expect('created_utf8', '6/6:616263646500');
        Observer.Verify();
    end;

    local procedure EachLengthOpened(var Observer: Codeunit "Probe Observer"; Encoding: Text)
    var
        Pair: Text;
    begin
        Opened(Observer, Encoding, 'ascii', 'abcde', 0);
        Opened(Observer, Encoding, 'ascii', 'abcde', 2);
        Opened(Observer, Encoding, 'ascii', 'abcde', 5);
        Opened(Observer, Encoding, 'latin', 'aéüb', 2);
        Pair := 'a--b';
        Pair[2] := 55357;
        Pair[3] := 56832;
        Opened(Observer, Encoding, 'pair', Pair, 2);
    end;

    // Writes to a file that holds 20 times the letter Z.
    local procedure Opened(var Observer: Codeunit "Probe Observer"; Encoding: Text; Name: Text; V: Text; Len: Integer)
    var
        F: File;
        P: Text;
    begin
        P := Existing(20);
        F.WriteMode(true);
        case Encoding of
            'Utf8':
                F.Open(P, TextEncoding::UTF8);
            'Utf16':
                F.Open(P, TextEncoding::UTF16);
            'Windows':
                F.Open(P, TextEncoding::Windows);
            'MsDos':
                F.Open(P, TextEncoding::MSDos);
            else
                F.Open(P);
        end;
        WriteAndRead(Observer, F, Name + '_' + Format(Len, 0, 9), V, Len);
        Cleanup(P);
    end;

    local procedure Existing(Size: Integer) P: Text
    var
        F: File;
    begin
        P := TempName();
        MakeFile(F, P, Size);
    end;

    local procedure MakeFile(var F: File; P: Text; Size: Integer)
    var
        OutS: OutStream;
    begin
        F.Create(P, TextEncoding::Windows);
        F.CreateOutStream(OutS);
        OutS.WriteText(PadStr('', Size, 'Z'));
        F.Close();
    end;
}
