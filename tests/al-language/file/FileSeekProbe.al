// File.Seek and File stream positions, measured on BC 27.6.48260.2 (GlobalLanguage 1031). Probe for al-runner issue
// 10455, assumption file-seek-write-lands of aldevtools/BusinessCentral.AL.Runner.
codeunit 51200 "LT File Seek Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TrySeek(var F: File; P: Integer)
    begin
        F.Seek(P);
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
    end;

    // Seek to or past the end keeps the length, a negative Seek raises StreamIO:IO, and a Seek after Close raises
    // FileNotOpened, for a text-mode Create(path), a CreateTempFile, and an Open read-only and with WriteMode.
    [Test]
    procedure SeekStates()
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
    end;
}
