// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem)
// Probe: al-runner issue 10455, assumption file-seek-write-lands of aldevtools/BusinessCentral.AL.Runner. The bytes, lengths
//   and error codes asserted below are what one local BC 27.6.48260.2 (GlobalLanguage 1031) service tier produced.
// Not measured: Seek on a file opened for reading and writing at once, an InStream and an OutStream on one file, Seek on a
//   stream rather than on the file, and BOM handling for encodings other than the two tested here.
// BC versions: measured on a local BC 27.6.48260.2 (GlobalLanguage 1031); the corpus CI has not run on this file
codeunit 61279 "LT File Seek Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TrySeek(var F: File; P: Integer)
    begin
        F.Seek(P);
    end;

    local procedure Cleanup(Name: Text)
    begin
        if File.Exists(Name) then
            File.Erase(Name);
    end;

    local procedure FileHex(Name: Text; var H: Text; var L: Integer)
    var
        F: File;
        I: InStream;
        B: Byte;
        J: Integer;
        D: Text;
    begin
        H := '';
        D := '0123456789ABCDEF';
        F.Open(Name);
        L := F.Len();
        F.CreateInStream(I);
        while not I.EOS() do begin
            I.Read(B);
            J := B;
            H := H + CopyStr(D, J div 16 + 1, 1) + CopyStr(D, J mod 16 + 1, 1);
        end;
        F.Close();
    end;

    // OutStream.Write(Text) writes the text and one terminator byte; WriteText writes the text alone.
    [Test]
    procedure OutStreamWriteTextBytes()
    var
        F: File;
        O: OutStream;
        H: Text;
        L: Integer;
    begin
        F.Create('fs-outstream.bin');
        F.CreateOutStream(O);
        O.Write('A');
        F.Close();
        FileHex('fs-outstream.bin', H, L);
        if H <> '4100' then
            Error('writeA bytes %1 len %2', H, L);
        F.Create('fs-writetext.bin');
        F.CreateOutStream(O);
        O.WriteText('A');
        F.Close();
        FileHex('fs-writetext.bin', H, L);
        if H <> '41' then
            Error('writetextA bytes %1 len %2', H, L);
        Cleanup('fs-outstream.bin');
        Cleanup('fs-writetext.bin');
    end;

    // A text-mode Write writes the text, a carriage return and a line feed, with no byte order mark on either encoding.
    [Test]
    procedure TextModeNewline()
    var
        F: File;
        H: Text;
        L: Integer;
    begin
        F.Create('fs-textmode-default.txt');
        F.TextMode(true);
        F.Write('a');
        F.Close();
        FileHex('fs-textmode-default.txt', H, L);
        if H <> '610D0A' then
            Error('default bytes %1 len %2', H, L);
        F.Create('fs-textmode-utf8.txt', TextEncoding::UTF8);
        F.TextMode(true);
        F.Write('a');
        F.Close();
        FileHex('fs-textmode-utf8.txt', H, L);
        if H <> '610D0A' then
            Error('utf8 bytes %1 len %2', H, L);
        Cleanup('fs-textmode-default.txt');
        Cleanup('fs-textmode-utf8.txt');
    end;

    // A seek moves the position the file's streams share: an OutStream created after Seek(0) writes at the start, and
    // an InStream reads from the start whether it was created before or after a Seek.
    [Test]
    procedure SeekStreamPositions()
    var
        F: File;
        O: OutStream;
        I: InStream;
        H, V: Text;
        L: Integer;
    begin
        F.Create('fs-seek-a.bin');
        F.CreateOutStream(O);
        O.Write('AB');
        F.Seek(0);
        F.CreateOutStream(O);
        O.Write('CD');
        if F.Len() <> 3 then
            Error('a Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-a.bin', H, L);
        if H <> '434400' then
            Error('a bytes %1 len %2', H, L);

        F.Create('fs-seek-b.bin');
        F.Seek(0);
        F.CreateOutStream(O);
        O.Write('XY');
        if F.Len() <> 3 then
            Error('b Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-b.bin', H, L);
        if H <> '585900' then
            Error('b bytes %1 len %2', H, L);

        // an OutStream that existed before the Seek keeps its own position and appends
        F.Create('fs-seek-e.bin');
        F.CreateOutStream(O);
        O.Write('AB');
        F.Seek(0);
        O.Write('CD');
        if F.Len() <> 6 then
            Error('e Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-e.bin', H, L);
        if H <> '414200434400' then
            Error('e bytes %1 len %2', H, L);

        F.Create('fs-seek-c.bin');
        F.CreateOutStream(O);
        O.Write('ABCDEFGH');
        F.Close();
        F.Open('fs-seek-c.bin');
        F.Seek(4);
        F.CreateInStream(I);
        V := '';
        I.ReadText(V, 20);
        F.Close();
        if V <> 'ABCDEFGH' then
            Error('c read %1', V);

        F.Open('fs-seek-c.bin');
        F.CreateInStream(I);
        F.Seek(4);
        V := '';
        I.ReadText(V, 20);
        F.Close();
        if V <> 'ABCDEFGH' then
            Error('d read %1', V);

        Cleanup('fs-seek-a.bin');
        Cleanup('fs-seek-b.bin');
        Cleanup('fs-seek-e.bin');
        Cleanup('fs-seek-c.bin');
    end;

    // A further OutStream after a stream wrote since a Seek writes from the start too, as does a third stream after the
    // measured overwrite case.
    [Test]
    procedure SeekFurtherOutStreams()
    var
        F: File;
        O, O2: OutStream;
        H: Text;
        L: Integer;
    begin
        F.Create('fs-seek-f.bin');
        F.Seek(0);
        F.CreateOutStream(O);
        O.Write('AB');
        F.CreateOutStream(O2);
        O2.Write('CD');
        if F.Len() <> 3 then
            Error('f Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-f.bin', H, L);
        if H <> '434400' then
            Error('f bytes %1 len %2', H, L);

        F.Create('fs-seek-g.bin');
        F.CreateOutStream(O);
        O.Write('AB');
        F.Seek(0);
        F.CreateOutStream(O);
        O.Write('CD');
        F.CreateOutStream(O2);
        O2.Write('EF');
        if F.Len() <> 3 then
            Error('g Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-g.bin', H, L);
        if H <> '454600' then
            Error('g bytes %1 len %2', H, L);

        Cleanup('fs-seek-f.bin');
        Cleanup('fs-seek-g.bin');
    end;

    // A shorter OutStream write after Seek(0) overwrites the start and keeps the old tail; CreateOutStream with no
    // write keeps the content and the length.
    [Test]
    procedure SeekShorterOutStreamWrites()
    var
        F: File;
        O, O2: OutStream;
        H: Text;
        L: Integer;
    begin
        F.Create('fs-seek-h.bin');
        F.CreateOutStream(O);
        O.Write('ABCDEFGH');
        F.Seek(0);
        F.CreateOutStream(O);
        O.Write('XY');
        if F.Len() <> 9 then
            Error('h Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-h.bin', H, L);
        if H <> '585900444546474800' then
            Error('h bytes %1 len %2', H, L);

        F.Create('fs-seek-i.bin');
        F.CreateOutStream(O);
        O.Write('ABCDEFGH');
        F.Close();
        F.WriteMode(true);
        F.Open('fs-seek-i.bin');
        F.Seek(0);
        F.CreateOutStream(O2);
        O2.Write('XY');
        if F.Len() <> 9 then
            Error('i Len %1', F.Len());
        F.Close();
        F.WriteMode(false);
        FileHex('fs-seek-i.bin', H, L);
        if H <> '585900444546474800' then
            Error('i bytes %1 len %2', H, L);

        F.Create('fs-seek-j.bin');
        F.Seek(0);
        F.CreateOutStream(O);
        O.Write('ABCD');
        F.CreateOutStream(O2);
        O2.Write('E');
        if F.Len() <> 5 then
            Error('j Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-j.bin', H, L);
        if H <> '4500434400' then
            Error('j bytes %1 len %2', H, L);

        F.Create('fs-seek-k.bin');
        F.CreateOutStream(O);
        O.Write('ABCDEFGH');
        F.Seek(0);
        F.CreateOutStream(O2);
        if F.Len() <> 9 then
            Error('k Len %1', F.Len());
        F.Close();
        FileHex('fs-seek-k.bin', H, L);
        if H <> '414243444546474800' then
            Error('k bytes %1 len %2', H, L);

        Cleanup('fs-seek-h.bin');
        Cleanup('fs-seek-i.bin');
        Cleanup('fs-seek-j.bin');
        Cleanup('fs-seek-k.bin');
    end;

    // Seek to or past the end keeps the length, a negative Seek raises StreamIO:IO, and a Seek after Close raises
    // FileNotOpened, for a text-mode Create.
    [Test]
    procedure SeekStatesTextModeCreate()
    var
        F: File;
        L0, L1: Integer;
    begin
        F.Create('fs-state.txt');
        F.TextMode(true);
        F.Write('a');
        L0 := F.Len();
        F.Seek(L0 + 10);
        L1 := F.Len();
        if L1 <> L0 then
            Error('text past-end %1 %2', L0, L1);
        if TrySeek(F, -1) then
            Error('text negative did not fail');
        if GetLastErrorCode() <> 'StreamIO:IO' then
            Error('text negative code %1', GetLastErrorCode());
        F.Close();
        if TrySeek(F, 0) then
            Error('text closed did not fail');
        if GetLastErrorCode() <> 'FileNotOpened' then
            Error('text closed code %1', GetLastErrorCode());
        Cleanup('fs-state.txt');
    end;

    // Seek to or past the end keeps the length, a negative Seek raises StreamIO:IO, and a Seek after Close raises
    // FileNotOpened, for a CreateTempFile.
    [Test]
    procedure SeekStatesCreateTempFile()
    var
        F: File;
        L0, L1: Integer;
    begin
        F.CreateTempFile();
        F.TextMode(true);
        F.Write('a');
        L0 := F.Len();
        F.Seek(L0 + 10);
        L1 := F.Len();
        if L1 <> L0 then
            Error('temp past-end %1 %2', L0, L1);
        if TrySeek(F, -1) then
            Error('temp negative did not fail');
        if GetLastErrorCode() <> 'StreamIO:IO' then
            Error('temp negative code %1', GetLastErrorCode());
        F.Close();
        if TrySeek(F, 0) then
            Error('temp closed did not fail');
        if GetLastErrorCode() <> 'FileNotOpened' then
            Error('temp closed code %1', GetLastErrorCode());
    end;

    // Seek to or past the end keeps the length, a negative Seek raises StreamIO:IO, and a Seek after Close raises
    // FileNotOpened, for an Open read-only.
    [Test]
    procedure SeekStatesOpenReadOnly()
    var
        F: File;
        L0, L1: Integer;
    begin
        F.Create('fs-open.txt');
        F.TextMode(true);
        F.Write('ab');
        F.Close();
        F.Open('fs-open.txt');
        L0 := F.Len();
        F.Seek(L0 + 10);
        L1 := F.Len();
        if L1 <> L0 then
            Error('open past-end %1 %2', L0, L1);
        if TrySeek(F, -1) then
            Error('open negative did not fail');
        if GetLastErrorCode() <> 'StreamIO:IO' then
            Error('open negative code %1', GetLastErrorCode());
        F.Close();
        if TrySeek(F, 0) then
            Error('open closed did not fail');
        if GetLastErrorCode() <> 'FileNotOpened' then
            Error('open closed code %1', GetLastErrorCode());
        Cleanup('fs-open.txt');
    end;

    // Seek to or past the end keeps the length, a negative Seek raises StreamIO:IO, and a Seek after Close raises
    // FileNotOpened, for an Open with WriteMode.
    [Test]
    procedure SeekStatesOpenWriteMode()
    var
        F: File;
        L0, L1: Integer;
    begin
        F.Create('fs-open.txt');
        F.TextMode(true);
        F.Write('ab');
        F.Close();
        F.WriteMode(true);
        F.Open('fs-open.txt');
        L0 := F.Len();
        F.Seek(L0 + 10);
        L1 := F.Len();
        if L1 <> L0 then
            Error('wmode past-end %1 %2', L0, L1);
        if TrySeek(F, -1) then
            Error('wmode negative did not fail');
        if GetLastErrorCode() <> 'StreamIO:IO' then
            Error('wmode negative code %1', GetLastErrorCode());
        F.Close();
        if TrySeek(F, 0) then
            Error('wmode closed did not fail');
        if GetLastErrorCode() <> 'FileNotOpened' then
            Error('wmode closed code %1', GetLastErrorCode());
        Cleanup('fs-open.txt');
    end;
}
