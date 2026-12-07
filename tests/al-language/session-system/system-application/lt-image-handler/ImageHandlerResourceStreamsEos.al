// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-eos-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); System Application "Temp Blob"; Base Application "Image Handler Management" (5080); packaged resources under session/res;
//   the report "RXD Decl Word" (80040, reports/html-email-body/RxdDeclFixtures.al); helper codeunit 70927; test codeunits 70928 - 70932
// Probe (al-runner issue 10350, follow-up uses of ImageHandlerResourceStreams.al): what an InStream from NavApp.GetResource (greeting.txt, y18/high-bytes.bin,
//   trl/Y17LayR1.docx) or from Report.RdlcLayout / Report.WordLayout gives after ONE whole CopyStream into a Temp Blob, with the "Image Handler Management"
//   GetImageSize (the ImageHandler constructor) on it first (tag ...C) and without it (tag ...P). Per scenario: S1 copy, EOS, EOS, Position, EOS;
//   S2 copy, Position, EOS, EOS, Position; S3 copy, EOS, ReadText, EOS, Position, Read(Byte), EOS; S4 copy, EOS, second copy, EOS, Position;
//   S5 copy, second copy without an EOS between, EOS, Position; S6 copy, EOS, Read(Byte), EOS, ReadText, EOS.
// Object ids 70927 - 70932.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three, and the same with and without the constructor):
//   - A whole CopyStream does not move the stream: Position stays 1 and EOS stays No, however often it is asked, and a second CopyStream copies the
//     whole file again (the same length). The stream is then still at its start for a read.
//   - ReadText after the copy reads from the start: greeting.txt (28 characters) and the binary file (128) whole, then Position is 29 / 129 and EOS Yes,
//     and a Read(Byte) there fails with "Invalid data encountered in stream, unable to read text." (InvalidStreamData); the docx, RDLC and Word layout
//     streams give their first line (5, 41 and 5 characters), EOS stays No and a Read(Byte) after it succeeds. Read(Byte) first and ReadText after it
//     take the rest of the text and the binary file (EOS Yes), and a first line of the other three (EOS No).
// Local object reason: ids 70927 - 70941 were free in every open corpus branch; the names carry the prefix LT IHE.

using System.Utilities;
using System.Media;

codeunit 70927 "LT IHE Core"
{
    // Kind: 1 greeting.txt, 2 high-bytes.bin, 3 Y17LayR1.docx (GetResource), 4 Report.RdlcLayout, 5 Report.WordLayout
    procedure Open(Kind: Integer; var InStr: InStream)
    begin
        case Kind of
            1: NavApp.GetResource('greeting.txt', InStr);
            2: NavApp.GetResource('y18/high-bytes.bin', InStr);
            3: NavApp.GetResource('trl/Y17LayR1.docx', InStr);
            4: Report.RdlcLayout(Report::"RXD Decl Word", InStr);
            5: Report.WordLayout(Report::"RXD Decl Word", InStr);
        end;
    end;

    procedure Ctor(var InStr: InStream)
    var
        Mgt: Codeunit "Image Handler Management";
        W: Integer;
        H: Integer;
    begin
        Mgt.GetImageSize(InStr, W, H);
    end;

    procedure Copy(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        CopyStream(OutStr, InStr);
        Obs.Observe(Tag + ' len', Format(TempBlob.Length()));
    end;

    [TryFunction]
    procedure TryReadText(var InStr: InStream; var Txt: Text)
    begin
        InStr.ReadText(Txt);
    end;

    [TryFunction]
    procedure TryReadByte(var InStr: InStream; var B: Byte)
    begin
        InStr.Read(B);
    end;

    procedure Pos(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    begin
        Obs.Observe(Tag + ' pos', Format(InStr.Position()));
    end;

    procedure Eos(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    begin
        Obs.Observe(Tag + ' eos', Format(InStr.EOS()));
    end;

    // Scenario 1: copy; EOS; EOS; Position; EOS
    // 2: copy; Position; EOS; EOS; Position
    // 3: copy; EOS; ReadText; EOS; Position; Read byte; EOS
    // 4: copy; EOS; second copy; EOS; Position
    // 5: copy; second copy (no EOS between); EOS
    // 6: copy; EOS; Read byte; EOS; ReadText; EOS
    procedure Run(var Obs: Codeunit "Probe Observer"; Tag: Text; Kind: Integer; UseCtor: Boolean; Scenario: Integer)
    var
        InStr: InStream;
        Txt: Text;
        B: Byte;
        Ok: Boolean;
    begin
        Open(Kind, InStr);
        if UseCtor then
            Ctor(InStr);
        Copy(Obs, Tag + ' c1', InStr);
        case Scenario of
            1:
                begin
                    Eos(Obs, Tag + ' a', InStr);
                    Eos(Obs, Tag + ' b', InStr);
                    Pos(Obs, Tag + ' c', InStr);
                    Eos(Obs, Tag + ' d', InStr);
                end;
            2:
                begin
                    Pos(Obs, Tag + ' a', InStr);
                    Eos(Obs, Tag + ' b', InStr);
                    Eos(Obs, Tag + ' c', InStr);
                    Pos(Obs, Tag + ' d', InStr);
                end;
            3:
                begin
                    Eos(Obs, Tag + ' a', InStr);
                    ClearLastError();
                    Txt := 'x';
                    Ok := TryReadText(InStr, Txt);
                    Obs.Observe(Tag + ' rt ok', Format(Ok));
                    Obs.Observe(Tag + ' rt text len', Format(StrLen(Txt)));
                    if not Ok then
                        Obs.ObserveError(Tag + ' rt err');
                    Eos(Obs, Tag + ' b', InStr);
                    Pos(Obs, Tag + ' c', InStr);
                    ClearLastError();
                    B := 77;
                    Ok := TryReadByte(InStr, B);
                    Obs.Observe(Tag + ' rb ok', Format(Ok));
                    Obs.Observe(Tag + ' rb byte', Format(B));
                    if not Ok then
                        Obs.ObserveError(Tag + ' rb err');
                    Eos(Obs, Tag + ' d', InStr);
                end;
            4:
                begin
                    Eos(Obs, Tag + ' a', InStr);
                    Copy(Obs, Tag + ' c2', InStr);
                    Eos(Obs, Tag + ' b', InStr);
                    Pos(Obs, Tag + ' c', InStr);
                end;
            5:
                begin
                    Copy(Obs, Tag + ' c2', InStr);
                    Eos(Obs, Tag + ' a', InStr);
                    Pos(Obs, Tag + ' b', InStr);
                end;
            6:
                begin
                    Eos(Obs, Tag + ' a', InStr);
                    ClearLastError();
                    B := 77;
                    Ok := TryReadByte(InStr, B);
                    Obs.Observe(Tag + ' rb ok', Format(Ok));
                    Obs.Observe(Tag + ' rb byte', Format(B));
                    if not Ok then
                        Obs.ObserveError(Tag + ' rb err');
                    Eos(Obs, Tag + ' b', InStr);
                    ClearLastError();
                    Txt := 'x';
                    Ok := TryReadText(InStr, Txt);
                    Obs.Observe(Tag + ' rt ok', Format(Ok));
                    Obs.Observe(Tag + ' rt text len', Format(StrLen(Txt)));
                    if not Ok then
                        Obs.ObserveError(Tag + ' rt err');
                    Eos(Obs, Tag + ' c', InStr);
                end;
        end;
    end;
}

codeunit 70928 "LT IHE Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S1_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textC s1', 1, true, 1);
        Observer.Expect('textC s1 c1 len', '28');
        Observer.Expect('textC s1 a eos', 'No');
        Observer.Expect('textC s1 b eos', 'No');
        Observer.Expect('textC s1 c pos', '1');
        Observer.Expect('textC s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textP s1', 1, false, 1);
        Observer.Expect('textP s1 c1 len', '28');
        Observer.Expect('textP s1 a eos', 'No');
        Observer.Expect('textP s1 b eos', 'No');
        Observer.Expect('textP s1 c pos', '1');
        Observer.Expect('textP s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textC s2', 1, true, 2);
        Observer.Expect('textC s2 c1 len', '28');
        Observer.Expect('textC s2 a pos', '1');
        Observer.Expect('textC s2 b eos', 'No');
        Observer.Expect('textC s2 c eos', 'No');
        Observer.Expect('textC s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textP s2', 1, false, 2);
        Observer.Expect('textP s2 c1 len', '28');
        Observer.Expect('textP s2 a pos', '1');
        Observer.Expect('textP s2 b eos', 'No');
        Observer.Expect('textP s2 c eos', 'No');
        Observer.Expect('textP s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textC s3', 1, true, 3);
        Observer.Expect('textC s3 c1 len', '28');
        Observer.Expect('textC s3 a eos', 'No');
        Observer.Expect('textC s3 rt ok', 'Yes');
        Observer.Expect('textC s3 rt text len', '28');
        Observer.Expect('textC s3 b eos', 'Yes');
        Observer.Expect('textC s3 c pos', '29');
        Observer.Expect('textC s3 rb ok', 'No');
        Observer.Expect('textC s3 rb byte', 'M');
        Observer.Expect('textC s3 rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('textC s3 rb err|code', 'InvalidStreamData');
        Observer.Expect('textC s3 d eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textP s3', 1, false, 3);
        Observer.Expect('textP s3 c1 len', '28');
        Observer.Expect('textP s3 a eos', 'No');
        Observer.Expect('textP s3 rt ok', 'Yes');
        Observer.Expect('textP s3 rt text len', '28');
        Observer.Expect('textP s3 b eos', 'Yes');
        Observer.Expect('textP s3 c pos', '29');
        Observer.Expect('textP s3 rb ok', 'No');
        Observer.Expect('textP s3 rb byte', 'M');
        Observer.Expect('textP s3 rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('textP s3 rb err|code', 'InvalidStreamData');
        Observer.Expect('textP s3 d eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textC s4', 1, true, 4);
        Observer.Expect('textC s4 c1 len', '28');
        Observer.Expect('textC s4 a eos', 'No');
        Observer.Expect('textC s4 c2 len', '28');
        Observer.Expect('textC s4 b eos', 'No');
        Observer.Expect('textC s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textP s4', 1, false, 4);
        Observer.Expect('textP s4 c1 len', '28');
        Observer.Expect('textP s4 a eos', 'No');
        Observer.Expect('textP s4 c2 len', '28');
        Observer.Expect('textP s4 b eos', 'No');
        Observer.Expect('textP s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textC s5', 1, true, 5);
        Observer.Expect('textC s5 c1 len', '28');
        Observer.Expect('textC s5 c2 len', '28');
        Observer.Expect('textC s5 a eos', 'No');
        Observer.Expect('textC s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textP s5', 1, false, 5);
        Observer.Expect('textP s5 c1 len', '28');
        Observer.Expect('textP s5 c2 len', '28');
        Observer.Expect('textP s5 a eos', 'No');
        Observer.Expect('textP s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textC s6', 1, true, 6);
        Observer.Expect('textC s6 c1 len', '28');
        Observer.Expect('textC s6 a eos', 'No');
        Observer.Expect('textC s6 rb ok', 'Yes');
        Observer.Expect('textC s6 rb byte', 'H');
        Observer.Expect('textC s6 b eos', 'No');
        Observer.Expect('textC s6 rt ok', 'Yes');
        Observer.Expect('textC s6 rt text len', '27');
        Observer.Expect('textC s6 c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'textP s6', 1, false, 6);
        Observer.Expect('textP s6 c1 len', '28');
        Observer.Expect('textP s6 a eos', 'No');
        Observer.Expect('textP s6 rb ok', 'Yes');
        Observer.Expect('textP s6 rb byte', 'H');
        Observer.Expect('textP s6 b eos', 'No');
        Observer.Expect('textP s6 rt ok', 'Yes');
        Observer.Expect('textP s6 rt text len', '27');
        Observer.Expect('textP s6 c eos', 'Yes');
        Observer.Verify();
    end;
}

codeunit 70929 "LT IHE Binary"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S1_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryC s1', 2, true, 1);
        Observer.Expect('binaryC s1 c1 len', '128');
        Observer.Expect('binaryC s1 a eos', 'No');
        Observer.Expect('binaryC s1 b eos', 'No');
        Observer.Expect('binaryC s1 c pos', '1');
        Observer.Expect('binaryC s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryP s1', 2, false, 1);
        Observer.Expect('binaryP s1 c1 len', '128');
        Observer.Expect('binaryP s1 a eos', 'No');
        Observer.Expect('binaryP s1 b eos', 'No');
        Observer.Expect('binaryP s1 c pos', '1');
        Observer.Expect('binaryP s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryC s2', 2, true, 2);
        Observer.Expect('binaryC s2 c1 len', '128');
        Observer.Expect('binaryC s2 a pos', '1');
        Observer.Expect('binaryC s2 b eos', 'No');
        Observer.Expect('binaryC s2 c eos', 'No');
        Observer.Expect('binaryC s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryP s2', 2, false, 2);
        Observer.Expect('binaryP s2 c1 len', '128');
        Observer.Expect('binaryP s2 a pos', '1');
        Observer.Expect('binaryP s2 b eos', 'No');
        Observer.Expect('binaryP s2 c eos', 'No');
        Observer.Expect('binaryP s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryC s3', 2, true, 3);
        Observer.Expect('binaryC s3 c1 len', '128');
        Observer.Expect('binaryC s3 a eos', 'No');
        Observer.Expect('binaryC s3 rt ok', 'Yes');
        Observer.Expect('binaryC s3 rt text len', '128');
        Observer.Expect('binaryC s3 b eos', 'Yes');
        Observer.Expect('binaryC s3 c pos', '129');
        Observer.Expect('binaryC s3 rb ok', 'No');
        Observer.Expect('binaryC s3 rb byte', 'M');
        Observer.Expect('binaryC s3 rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('binaryC s3 rb err|code', 'InvalidStreamData');
        Observer.Expect('binaryC s3 d eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryP s3', 2, false, 3);
        Observer.Expect('binaryP s3 c1 len', '128');
        Observer.Expect('binaryP s3 a eos', 'No');
        Observer.Expect('binaryP s3 rt ok', 'Yes');
        Observer.Expect('binaryP s3 rt text len', '128');
        Observer.Expect('binaryP s3 b eos', 'Yes');
        Observer.Expect('binaryP s3 c pos', '129');
        Observer.Expect('binaryP s3 rb ok', 'No');
        Observer.Expect('binaryP s3 rb byte', 'M');
        Observer.Expect('binaryP s3 rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('binaryP s3 rb err|code', 'InvalidStreamData');
        Observer.Expect('binaryP s3 d eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryC s4', 2, true, 4);
        Observer.Expect('binaryC s4 c1 len', '128');
        Observer.Expect('binaryC s4 a eos', 'No');
        Observer.Expect('binaryC s4 c2 len', '128');
        Observer.Expect('binaryC s4 b eos', 'No');
        Observer.Expect('binaryC s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryP s4', 2, false, 4);
        Observer.Expect('binaryP s4 c1 len', '128');
        Observer.Expect('binaryP s4 a eos', 'No');
        Observer.Expect('binaryP s4 c2 len', '128');
        Observer.Expect('binaryP s4 b eos', 'No');
        Observer.Expect('binaryP s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryC s5', 2, true, 5);
        Observer.Expect('binaryC s5 c1 len', '128');
        Observer.Expect('binaryC s5 c2 len', '128');
        Observer.Expect('binaryC s5 a eos', 'No');
        Observer.Expect('binaryC s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryP s5', 2, false, 5);
        Observer.Expect('binaryP s5 c1 len', '128');
        Observer.Expect('binaryP s5 c2 len', '128');
        Observer.Expect('binaryP s5 a eos', 'No');
        Observer.Expect('binaryP s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryC s6', 2, true, 6);
        Observer.Expect('binaryC s6 c1 len', '128');
        Observer.Expect('binaryC s6 a eos', 'No');
        Observer.Expect('binaryC s6 rb ok', 'Yes');
        Observer.Expect('binaryC s6 rb byte', 'Ç');
        Observer.Expect('binaryC s6 b eos', 'No');
        Observer.Expect('binaryC s6 rt ok', 'Yes');
        Observer.Expect('binaryC s6 rt text len', '127');
        Observer.Expect('binaryC s6 c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'binaryP s6', 2, false, 6);
        Observer.Expect('binaryP s6 c1 len', '128');
        Observer.Expect('binaryP s6 a eos', 'No');
        Observer.Expect('binaryP s6 rb ok', 'Yes');
        Observer.Expect('binaryP s6 rb byte', 'Ç');
        Observer.Expect('binaryP s6 b eos', 'No');
        Observer.Expect('binaryP s6 rt ok', 'Yes');
        Observer.Expect('binaryP s6 rt text len', '127');
        Observer.Expect('binaryP s6 c eos', 'Yes');
        Observer.Verify();
    end;
}

codeunit 70930 "LT IHE Docx"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S1_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxC s1', 3, true, 1);
        Observer.Expect('docxC s1 c1 len', '5451');
        Observer.Expect('docxC s1 a eos', 'No');
        Observer.Expect('docxC s1 b eos', 'No');
        Observer.Expect('docxC s1 c pos', '1');
        Observer.Expect('docxC s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxP s1', 3, false, 1);
        Observer.Expect('docxP s1 c1 len', '5451');
        Observer.Expect('docxP s1 a eos', 'No');
        Observer.Expect('docxP s1 b eos', 'No');
        Observer.Expect('docxP s1 c pos', '1');
        Observer.Expect('docxP s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxC s2', 3, true, 2);
        Observer.Expect('docxC s2 c1 len', '5451');
        Observer.Expect('docxC s2 a pos', '1');
        Observer.Expect('docxC s2 b eos', 'No');
        Observer.Expect('docxC s2 c eos', 'No');
        Observer.Expect('docxC s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxP s2', 3, false, 2);
        Observer.Expect('docxP s2 c1 len', '5451');
        Observer.Expect('docxP s2 a pos', '1');
        Observer.Expect('docxP s2 b eos', 'No');
        Observer.Expect('docxP s2 c eos', 'No');
        Observer.Expect('docxP s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxC s3', 3, true, 3);
        Observer.Expect('docxC s3 c1 len', '5451');
        Observer.Expect('docxC s3 a eos', 'No');
        Observer.Expect('docxC s3 rt ok', 'Yes');
        Observer.Expect('docxC s3 rt text len', '5');
        Observer.Expect('docxC s3 b eos', 'No');
        Observer.Expect('docxC s3 c pos', '7');
        Observer.Expect('docxC s3 rb ok', 'Yes');
        Observer.Expect('docxC s3 rb byte', '\u0000');
        Observer.Expect('docxC s3 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxP s3', 3, false, 3);
        Observer.Expect('docxP s3 c1 len', '5451');
        Observer.Expect('docxP s3 a eos', 'No');
        Observer.Expect('docxP s3 rt ok', 'Yes');
        Observer.Expect('docxP s3 rt text len', '5');
        Observer.Expect('docxP s3 b eos', 'No');
        Observer.Expect('docxP s3 c pos', '7');
        Observer.Expect('docxP s3 rb ok', 'Yes');
        Observer.Expect('docxP s3 rb byte', '\u0000');
        Observer.Expect('docxP s3 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxC s4', 3, true, 4);
        Observer.Expect('docxC s4 c1 len', '5451');
        Observer.Expect('docxC s4 a eos', 'No');
        Observer.Expect('docxC s4 c2 len', '5451');
        Observer.Expect('docxC s4 b eos', 'No');
        Observer.Expect('docxC s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxP s4', 3, false, 4);
        Observer.Expect('docxP s4 c1 len', '5451');
        Observer.Expect('docxP s4 a eos', 'No');
        Observer.Expect('docxP s4 c2 len', '5451');
        Observer.Expect('docxP s4 b eos', 'No');
        Observer.Expect('docxP s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxC s5', 3, true, 5);
        Observer.Expect('docxC s5 c1 len', '5451');
        Observer.Expect('docxC s5 c2 len', '5451');
        Observer.Expect('docxC s5 a eos', 'No');
        Observer.Expect('docxC s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxP s5', 3, false, 5);
        Observer.Expect('docxP s5 c1 len', '5451');
        Observer.Expect('docxP s5 c2 len', '5451');
        Observer.Expect('docxP s5 a eos', 'No');
        Observer.Expect('docxP s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxC s6', 3, true, 6);
        Observer.Expect('docxC s6 c1 len', '5451');
        Observer.Expect('docxC s6 a eos', 'No');
        Observer.Expect('docxC s6 rb ok', 'Yes');
        Observer.Expect('docxC s6 rb byte', 'P');
        Observer.Expect('docxC s6 b eos', 'No');
        Observer.Expect('docxC s6 rt ok', 'Yes');
        Observer.Expect('docxC s6 rt text len', '4');
        Observer.Expect('docxC s6 c eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'docxP s6', 3, false, 6);
        Observer.Expect('docxP s6 c1 len', '5451');
        Observer.Expect('docxP s6 a eos', 'No');
        Observer.Expect('docxP s6 rb ok', 'Yes');
        Observer.Expect('docxP s6 rb byte', 'P');
        Observer.Expect('docxP s6 b eos', 'No');
        Observer.Expect('docxP s6 rt ok', 'Yes');
        Observer.Expect('docxP s6 rt text len', '4');
        Observer.Expect('docxP s6 c eos', 'No');
        Observer.Verify();
    end;
}

codeunit 70931 "LT IHE Rdlc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S1_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcC s1', 4, true, 1);
        Observer.Expect('rdlcC s1 c1 len', '2786');
        Observer.Expect('rdlcC s1 a eos', 'No');
        Observer.Expect('rdlcC s1 b eos', 'No');
        Observer.Expect('rdlcC s1 c pos', '1');
        Observer.Expect('rdlcC s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcP s1', 4, false, 1);
        Observer.Expect('rdlcP s1 c1 len', '2786');
        Observer.Expect('rdlcP s1 a eos', 'No');
        Observer.Expect('rdlcP s1 b eos', 'No');
        Observer.Expect('rdlcP s1 c pos', '1');
        Observer.Expect('rdlcP s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcC s2', 4, true, 2);
        Observer.Expect('rdlcC s2 c1 len', '2786');
        Observer.Expect('rdlcC s2 a pos', '1');
        Observer.Expect('rdlcC s2 b eos', 'No');
        Observer.Expect('rdlcC s2 c eos', 'No');
        Observer.Expect('rdlcC s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcP s2', 4, false, 2);
        Observer.Expect('rdlcP s2 c1 len', '2786');
        Observer.Expect('rdlcP s2 a pos', '1');
        Observer.Expect('rdlcP s2 b eos', 'No');
        Observer.Expect('rdlcP s2 c eos', 'No');
        Observer.Expect('rdlcP s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcC s3', 4, true, 3);
        Observer.Expect('rdlcC s3 c1 len', '2786');
        Observer.Expect('rdlcC s3 a eos', 'No');
        Observer.Expect('rdlcC s3 rt ok', 'Yes');
        Observer.Expect('rdlcC s3 rt text len', '41');
        Observer.Expect('rdlcC s3 b eos', 'No');
        Observer.Expect('rdlcC s3 c pos', '44');
        Observer.Expect('rdlcC s3 rb ok', 'Yes');
        Observer.Expect('rdlcC s3 rb byte', '<');
        Observer.Expect('rdlcC s3 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcP s3', 4, false, 3);
        Observer.Expect('rdlcP s3 c1 len', '2786');
        Observer.Expect('rdlcP s3 a eos', 'No');
        Observer.Expect('rdlcP s3 rt ok', 'Yes');
        Observer.Expect('rdlcP s3 rt text len', '41');
        Observer.Expect('rdlcP s3 b eos', 'No');
        Observer.Expect('rdlcP s3 c pos', '44');
        Observer.Expect('rdlcP s3 rb ok', 'Yes');
        Observer.Expect('rdlcP s3 rb byte', '<');
        Observer.Expect('rdlcP s3 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcC s4', 4, true, 4);
        Observer.Expect('rdlcC s4 c1 len', '2786');
        Observer.Expect('rdlcC s4 a eos', 'No');
        Observer.Expect('rdlcC s4 c2 len', '2786');
        Observer.Expect('rdlcC s4 b eos', 'No');
        Observer.Expect('rdlcC s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcP s4', 4, false, 4);
        Observer.Expect('rdlcP s4 c1 len', '2786');
        Observer.Expect('rdlcP s4 a eos', 'No');
        Observer.Expect('rdlcP s4 c2 len', '2786');
        Observer.Expect('rdlcP s4 b eos', 'No');
        Observer.Expect('rdlcP s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcC s5', 4, true, 5);
        Observer.Expect('rdlcC s5 c1 len', '2786');
        Observer.Expect('rdlcC s5 c2 len', '2786');
        Observer.Expect('rdlcC s5 a eos', 'No');
        Observer.Expect('rdlcC s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcP s5', 4, false, 5);
        Observer.Expect('rdlcP s5 c1 len', '2786');
        Observer.Expect('rdlcP s5 c2 len', '2786');
        Observer.Expect('rdlcP s5 a eos', 'No');
        Observer.Expect('rdlcP s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcC s6', 4, true, 6);
        Observer.Expect('rdlcC s6 c1 len', '2786');
        Observer.Expect('rdlcC s6 a eos', 'No');
        Observer.Expect('rdlcC s6 rb ok', 'Yes');
        Observer.Expect('rdlcC s6 rb byte', 'Ù');
        Observer.Expect('rdlcC s6 b eos', 'No');
        Observer.Expect('rdlcC s6 rt ok', 'Yes');
        Observer.Expect('rdlcC s6 rt text len', '40');
        Observer.Expect('rdlcC s6 c eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'rdlcP s6', 4, false, 6);
        Observer.Expect('rdlcP s6 c1 len', '2786');
        Observer.Expect('rdlcP s6 a eos', 'No');
        Observer.Expect('rdlcP s6 rb ok', 'Yes');
        Observer.Expect('rdlcP s6 rb byte', 'Ù');
        Observer.Expect('rdlcP s6 b eos', 'No');
        Observer.Expect('rdlcP s6 rt ok', 'Yes');
        Observer.Expect('rdlcP s6 rt text len', '40');
        Observer.Expect('rdlcP s6 c eos', 'No');
        Observer.Verify();
    end;
}

codeunit 70932 "LT IHE Word"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S1_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordC s1', 5, true, 1);
        Observer.Expect('wordC s1 c1 len', '5894');
        Observer.Expect('wordC s1 a eos', 'No');
        Observer.Expect('wordC s1 b eos', 'No');
        Observer.Expect('wordC s1 c pos', '1');
        Observer.Expect('wordC s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordP s1', 5, false, 1);
        Observer.Expect('wordP s1 c1 len', '5894');
        Observer.Expect('wordP s1 a eos', 'No');
        Observer.Expect('wordP s1 b eos', 'No');
        Observer.Expect('wordP s1 c pos', '1');
        Observer.Expect('wordP s1 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordC s2', 5, true, 2);
        Observer.Expect('wordC s2 c1 len', '5894');
        Observer.Expect('wordC s2 a pos', '1');
        Observer.Expect('wordC s2 b eos', 'No');
        Observer.Expect('wordC s2 c eos', 'No');
        Observer.Expect('wordC s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S2_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordP s2', 5, false, 2);
        Observer.Expect('wordP s2 c1 len', '5894');
        Observer.Expect('wordP s2 a pos', '1');
        Observer.Expect('wordP s2 b eos', 'No');
        Observer.Expect('wordP s2 c eos', 'No');
        Observer.Expect('wordP s2 d pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordC s3', 5, true, 3);
        Observer.Expect('wordC s3 c1 len', '5894');
        Observer.Expect('wordC s3 a eos', 'No');
        Observer.Expect('wordC s3 rt ok', 'Yes');
        Observer.Expect('wordC s3 rt text len', '5');
        Observer.Expect('wordC s3 b eos', 'No');
        Observer.Expect('wordC s3 c pos', '7');
        Observer.Expect('wordC s3 rb ok', 'Yes');
        Observer.Expect('wordC s3 rb byte', '\u0000');
        Observer.Expect('wordC s3 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S3_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordP s3', 5, false, 3);
        Observer.Expect('wordP s3 c1 len', '5894');
        Observer.Expect('wordP s3 a eos', 'No');
        Observer.Expect('wordP s3 rt ok', 'Yes');
        Observer.Expect('wordP s3 rt text len', '5');
        Observer.Expect('wordP s3 b eos', 'No');
        Observer.Expect('wordP s3 c pos', '7');
        Observer.Expect('wordP s3 rb ok', 'Yes');
        Observer.Expect('wordP s3 rb byte', '\u0000');
        Observer.Expect('wordP s3 d eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordC s4', 5, true, 4);
        Observer.Expect('wordC s4 c1 len', '5894');
        Observer.Expect('wordC s4 a eos', 'No');
        Observer.Expect('wordC s4 c2 len', '5894');
        Observer.Expect('wordC s4 b eos', 'No');
        Observer.Expect('wordC s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordP s4', 5, false, 4);
        Observer.Expect('wordP s4 c1 len', '5894');
        Observer.Expect('wordP s4 a eos', 'No');
        Observer.Expect('wordP s4 c2 len', '5894');
        Observer.Expect('wordP s4 b eos', 'No');
        Observer.Expect('wordP s4 c pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordC s5', 5, true, 5);
        Observer.Expect('wordC s5 c1 len', '5894');
        Observer.Expect('wordC s5 c2 len', '5894');
        Observer.Expect('wordC s5 a eos', 'No');
        Observer.Expect('wordC s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S5_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordP s5', 5, false, 5);
        Observer.Expect('wordP s5 c1 len', '5894');
        Observer.Expect('wordP s5 c2 len', '5894');
        Observer.Expect('wordP s5 a eos', 'No');
        Observer.Expect('wordP s5 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Ctor()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordC s6', 5, true, 6);
        Observer.Expect('wordC s6 c1 len', '5894');
        Observer.Expect('wordC s6 a eos', 'No');
        Observer.Expect('wordC s6 rb ok', 'Yes');
        Observer.Expect('wordC s6 rb byte', 'P');
        Observer.Expect('wordC s6 b eos', 'No');
        Observer.Expect('wordC s6 rt ok', 'Yes');
        Observer.Expect('wordC s6 rt text len', '4');
        Observer.Expect('wordC s6 c eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure S6_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Core: Codeunit "LT IHE Core";
    begin
        Core.Run(Observer, 'wordP s6', 5, false, 6);
        Observer.Expect('wordP s6 c1 len', '5894');
        Observer.Expect('wordP s6 a eos', 'No');
        Observer.Expect('wordP s6 rb ok', 'Yes');
        Observer.Expect('wordP s6 rb byte', 'P');
        Observer.Expect('wordP s6 b eos', 'No');
        Observer.Expect('wordP s6 rt ok', 'Yes');
        Observer.Expect('wordP s6 rt text len', '4');
        Observer.Expect('wordP s6 c eos', 'No');
        Observer.Verify();
    end;
}
