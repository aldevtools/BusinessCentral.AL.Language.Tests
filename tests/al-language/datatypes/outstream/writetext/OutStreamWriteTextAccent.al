// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/outstream/outstream-writetext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app), own table 75042 "OS Accent Blob"
// Probe: AL Runner corpus bump review (finding on JsonYamlUtf8.al ReadFromYaml_Utf8InStream_Read: the byte a legacy-encoded OutStream writes for U+0301).
//   Written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced.
// Facts: the bytes OutStream.WriteText (and Write, which adds a NUL) puts on a Blob stream for the text 'e' + U+0301 (combining acute accent) alone and
//   between 'e' and 'x', for a stream created without a TextEncoding and with MSDos, UTF8, UTF16 and Windows. Per case: the Blob length, every byte
//   read with InStream.Read(Byte) as hex, the bytes after CopyStream into a second Blob, and the text InStream.ReadText returns (UTF-16 code units
//   as hex) on a stream created without an encoding and with MSDos, UTF8, UTF16 and Windows ("ERR" + text when the read raises). Last: the value of q
//   that JsonObject.ReadFromYaml(InStream) returns for a `>-` scalar holding 'e' + U+0301 + 'x', written with and without UTF8 and read with and without UTF8.
// Results (BC 27.5, 28.5 and 29.0 gave identical values for every test):
//   'e' + U+0301 + 'x', WriteText: no encoding and MSDos both write 65 D6 78 (U+0301 becomes the single byte D6, no terminator); Windows writes 65 B4 78;
//   UTF8 writes 65 CC 81 78; UTF16 writes 65 00 01 03 78 00. Write adds one 00 byte after the text on the no-encoding and MSDos streams (65 D6 00 for 'e' + U+0301).
//   CopyStream into a second Blob gives the same bytes. ReadText: the D6 byte reads as U+00B4 on a stream without an encoding or with MSDos (the
//   no-encoding and MSDos streams agree), as U+00D6 with Windows, and raises "Invalid data encountered in stream, unable to read text." with
//   UTF8 or UTF16 when more bytes follow (when D6 is the last byte of 'e' + U+0301 the UTF8 and UTF16 read returns 'e' only).
//   ReadFromYaml(InStream) decodes UTF-8 itself: text written without an encoding gives U+FFFD in q for the D6 byte, whatever the InStream encoding.
// BC versions: 27, 28, 29

table 75042 "OS Accent Blob"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 75043 "OutStream WriteText Accent"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Accent(): Text
    var
        C: Text[1];
    begin
        C[1] := 769;
        exit(C);
    end;

    local procedure Lf(): Text
    var
        C: Text[1];
    begin
        C[1] := 10;
        exit(C);
    end;

    local procedure HexOf(B: Integer): Text
    var
        Digits: Text;
    begin
        Digits := '0123456789ABCDEF';
        exit(CopyStr(Digits, (B div 16) + 1, 1) + CopyStr(Digits, (B mod 16) + 1, 1));
    end;

    [TryFunction]
    local procedure TryRead(var InS: InStream; var Back: Text)
    begin
        InS.ReadText(Back);
    end;

    local procedure ReadBack(var Obs: Codeunit "Probe Observer"; Name: Text; var InS: InStream)
    var
        Back: Text;
    begin
        ClearLastError();
        if TryRead(InS, Back) then
            Obs.Observe(Name, Units(Back))
        else
            Obs.Observe(Name, 'ERR ' + GetLastErrorText());
    end;

    local procedure Units(T: Text): Text
    var
        i: Integer;
        R: Text;
        U: Integer;
    begin
        for i := 1 to StrLen(T) do begin
            U := T[i];
            R += HexOf(U div 256) + HexOf(U mod 256) + ' ';
        end;
        exit(R);
    end;

    // Enc: 0 default, 1 MSDos, 2 UTF8, 3 UTF16, 4 Windows. Mode: 0 WriteText, 1 Write.
    local procedure Cell(Name: Text; Txt: Text; Enc: Integer; Mode: Integer)
    var
        Blob: Record "OS Accent Blob";
        Blob2: Record "OS Accent Blob";
        OutS: OutStream;
        OutS2: OutStream;
        InS: InStream;
        B: Byte;
        Hex: Text;
        Back: Text;
    begin
        case Enc of
            0:
                Blob.Data.CreateOutStream(OutS);
            1:
                Blob.Data.CreateOutStream(OutS, TextEncoding::MSDos);
            2:
                Blob.Data.CreateOutStream(OutS, TextEncoding::UTF8);
            3:
                Blob.Data.CreateOutStream(OutS, TextEncoding::UTF16);
            4:
                Blob.Data.CreateOutStream(OutS, TextEncoding::Windows);
        end;
        if Mode = 0 then
            OutS.WriteText(Txt)
        else
            OutS.Write(Txt);
        Blob.Id := 1;
        Blob.Insert();
        Blob.CalcFields(Data);
        Observer.Observe(Name + ' len', Format(Blob.Data.Length()));
        Blob.Data.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Hex += HexOf(B) + ' ';
        end;
        Observer.Observe(Name + ' bytes', Hex);
        Hex := '';
        Blob2.Data.CreateOutStream(OutS2);
        Blob.Data.CreateInStream(InS);
        CopyStream(OutS2, InS);
        Blob2.Id := 2;
        Blob2.Insert();
        Blob2.CalcFields(Data);
        Blob2.Data.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Hex += HexOf(B) + ' ';
        end;
        Observer.Observe(Name + ' copy', Hex);
        Blob.Data.CreateInStream(InS);
        Back := '';
        ReadBack(Observer, Name + ' back-default', InS);
        Blob.Data.CreateInStream(InS, TextEncoding::MSDos);
        Back := '';
        ReadBack(Observer, Name + ' back-msdos', InS);
        Blob.Data.CreateInStream(InS, TextEncoding::UTF8);
        Back := '';
        ReadBack(Observer, Name + ' back-utf8', InS);
        Blob.Data.CreateInStream(InS, TextEncoding::UTF16);
        Back := '';
        ReadBack(Observer, Name + ' back-utf16', InS);
        Blob.Data.CreateInStream(InS, TextEncoding::Windows);
        Back := '';
        ReadBack(Observer, Name + ' back-win', InS);
        Blob.DeleteAll();
        Blob2.DeleteAll();
    end;

    local procedure Both(Enc: Integer; Mode: Integer)
    begin
        Cell('exe', 'e' + Accent() + 'x', Enc, Mode);
        Cell('e', 'e' + Accent(), Enc, Mode);
    end;

    [Test]
    procedure WriteText_DefaultEncoding_CombiningAccent()
    begin
        Both(0, 0);
        Observer.Expect('exe len', '3');
        Observer.Expect('exe bytes', '65 D6 78 ');
        Observer.Expect('exe copy', '65 D6 78 ');
        Observer.Expect('exe back-default', '0065 00B4 0078 ');
        Observer.Expect('exe back-msdos', '0065 00B4 0078 ');
        Observer.Expect('exe back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-win', '0065 00D6 0078 ');
        Observer.Expect('e len', '2');
        Observer.Expect('e bytes', '65 D6 ');
        Observer.Expect('e copy', '65 D6 ');
        Observer.Expect('e back-default', '0065 00B4 ');
        Observer.Expect('e back-msdos', '0065 00B4 ');
        Observer.Expect('e back-utf8', '0065 ');
        Observer.Expect('e back-utf16', '0065 ');
        Observer.Expect('e back-win', '0065 00D6 ');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_MSDos_CombiningAccent()
    begin
        Both(1, 0);
        Observer.Expect('exe len', '3');
        Observer.Expect('exe bytes', '65 D6 78 ');
        Observer.Expect('exe copy', '65 D6 78 ');
        Observer.Expect('exe back-default', '0065 00B4 0078 ');
        Observer.Expect('exe back-msdos', '0065 00B4 0078 ');
        Observer.Expect('exe back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-win', '0065 00D6 0078 ');
        Observer.Expect('e len', '2');
        Observer.Expect('e bytes', '65 D6 ');
        Observer.Expect('e copy', '65 D6 ');
        Observer.Expect('e back-default', '0065 00B4 ');
        Observer.Expect('e back-msdos', '0065 00B4 ');
        Observer.Expect('e back-utf8', '0065 ');
        Observer.Expect('e back-utf16', '0065 ');
        Observer.Expect('e back-win', '0065 00D6 ');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_UTF8_CombiningAccent()
    begin
        Both(2, 0);
        Observer.Expect('exe len', '4');
        Observer.Expect('exe bytes', '65 CC 81 78 ');
        Observer.Expect('exe copy', '65 CC 81 78 ');
        Observer.Expect('exe back-default', '0065 0153 00FC 0078 ');
        Observer.Expect('exe back-msdos', '0065 0153 00FC 0078 ');
        Observer.Expect('exe back-utf8', '0065 0301 0078 ');
        Observer.Expect('exe back-utf16', '0065 0301 0078 ');
        Observer.Expect('exe back-win', '0065 00CC 0081 0078 ');
        Observer.Expect('e len', '3');
        Observer.Expect('e bytes', '65 CC 81 ');
        Observer.Expect('e copy', '65 CC 81 ');
        Observer.Expect('e back-default', '0065 0153 00FC ');
        Observer.Expect('e back-msdos', '0065 0153 00FC ');
        Observer.Expect('e back-utf8', '0065 0301 ');
        Observer.Expect('e back-utf16', '0065 0301 ');
        Observer.Expect('e back-win', '0065 00CC 0081 ');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_UTF16_CombiningAccent()
    begin
        Both(3, 0);
        Observer.Expect('exe len', '6');
        Observer.Expect('exe bytes', '65 00 01 03 78 00 ');
        Observer.Expect('exe copy', '65 00 01 03 78 00 ');
        Observer.Expect('exe back-default', '0065 ');
        Observer.Expect('exe back-msdos', '0065 ');
        Observer.Expect('exe back-utf8', '0065 ');
        Observer.Expect('exe back-utf16', '0065 ');
        Observer.Expect('exe back-win', '0065 ');
        Observer.Expect('e len', '4');
        Observer.Expect('e bytes', '65 00 01 03 ');
        Observer.Expect('e copy', '65 00 01 03 ');
        Observer.Expect('e back-default', '0065 ');
        Observer.Expect('e back-msdos', '0065 ');
        Observer.Expect('e back-utf8', '0065 ');
        Observer.Expect('e back-utf16', '0065 ');
        Observer.Expect('e back-win', '0065 ');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Windows_CombiningAccent()
    begin
        Both(4, 0);
        Observer.Expect('exe len', '3');
        Observer.Expect('exe bytes', '65 B4 78 ');
        Observer.Expect('exe copy', '65 B4 78 ');
        Observer.Expect('exe back-default', '0065 201E 0078 ');
        Observer.Expect('exe back-msdos', '0065 201E 0078 ');
        Observer.Expect('exe back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-win', '0065 00B4 0078 ');
        Observer.Expect('e len', '2');
        Observer.Expect('e bytes', '65 B4 ');
        Observer.Expect('e copy', '65 B4 ');
        Observer.Expect('e back-default', '0065 201E ');
        Observer.Expect('e back-msdos', '0065 201E ');
        Observer.Expect('e back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('e back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('e back-win', '0065 00B4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Write_DefaultEncoding_CombiningAccent()
    begin
        Both(0, 1);
        Observer.Expect('exe len', '4');
        Observer.Expect('exe bytes', '65 D6 78 00 ');
        Observer.Expect('exe copy', '65 D6 78 00 ');
        Observer.Expect('exe back-default', '0065 00B4 0078 ');
        Observer.Expect('exe back-msdos', '0065 00B4 0078 ');
        Observer.Expect('exe back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-win', '0065 00D6 0078 ');
        Observer.Expect('e len', '3');
        Observer.Expect('e bytes', '65 D6 00 ');
        Observer.Expect('e copy', '65 D6 00 ');
        Observer.Expect('e back-default', '0065 00B4 ');
        Observer.Expect('e back-msdos', '0065 00B4 ');
        Observer.Expect('e back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('e back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('e back-win', '0065 00D6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Write_MSDos_CombiningAccent()
    begin
        Both(1, 1);
        Observer.Expect('exe len', '4');
        Observer.Expect('exe bytes', '65 D6 78 00 ');
        Observer.Expect('exe copy', '65 D6 78 00 ');
        Observer.Expect('exe back-default', '0065 00B4 0078 ');
        Observer.Expect('exe back-msdos', '0065 00B4 0078 ');
        Observer.Expect('exe back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('exe back-win', '0065 00D6 0078 ');
        Observer.Expect('e len', '3');
        Observer.Expect('e bytes', '65 D6 00 ');
        Observer.Expect('e copy', '65 D6 00 ');
        Observer.Expect('e back-default', '0065 00B4 ');
        Observer.Expect('e back-msdos', '0065 00B4 ');
        Observer.Expect('e back-utf8', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('e back-utf16', 'ERR Invalid data encountered in stream, unable to read text.');
        Observer.Expect('e back-win', '0065 00D6 ');
        Observer.Verify();
    end;

    local procedure Yaml(Name: Text; OutEnc: Integer; InEnc: Integer)
    var
        Blob: Record "OS Accent Blob";
        OutS: OutStream;
        InS: InStream;
        J: JsonObject;
        T: JsonToken;
        Ret: Boolean;
        V: Text;
    begin
        if OutEnc = 0 then
            Blob.Data.CreateOutStream(OutS)
        else
            Blob.Data.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText('q: >-' + Lf() + '  e' + Accent() + 'x' + Lf() + '  next');
        Blob.Id := 1;
        Blob.Insert();
        Blob.CalcFields(Data);
        if InEnc = 0 then
            Blob.Data.CreateInStream(InS)
        else
            Blob.Data.CreateInStream(InS, TextEncoding::UTF8);
        Ret := J.ReadFromYaml(InS);
        Observer.Observe(Name + ' ret', Format(Ret));
        if J.Get('q', T) then
            V := T.AsValue().AsText();
        Observer.Observe(Name + ' q', Units(V));
        Blob.DeleteAll();
    end;

    [Test]
    procedure ReadFromYaml_CombiningAccentStreams()
    begin
        Yaml('def-def', 0, 0);
        Yaml('def-utf8', 0, 1);
        Yaml('utf8-def', 1, 0);
        Yaml('utf8-utf8', 1, 1);
        Observer.Expect('def-def ret', 'Yes');
        Observer.Expect('def-def q', '0065 FFFD 0078 0020 006E 0065 0078 0074 ');
        Observer.Expect('def-utf8 ret', 'Yes');
        Observer.Expect('def-utf8 q', '0065 FFFD 0078 0020 006E 0065 0078 0074 ');
        Observer.Expect('utf8-def ret', 'Yes');
        Observer.Expect('utf8-def q', '0065 0301 0078 0020 006E 0065 0078 0074 ');
        Observer.Expect('utf8-utf8 ret', 'Yes');
        Observer.Expect('utf8-utf8 q', '0065 0301 0078 0020 006E 0065 0078 0074 ');
        Observer.Verify();
    end;
}
