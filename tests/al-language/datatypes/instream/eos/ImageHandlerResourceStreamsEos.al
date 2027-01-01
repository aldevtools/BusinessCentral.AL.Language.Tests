// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-eos-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); System Application "Temp Blob"; Base Application "Image Handler Management" (5080); packaged resources under session/res;
//   the report "RXD Decl Word" (80040, datatypes/report/saveas/RxdDeclFixtures.al); helper codeunit 70927; test codeunits 70928 - 70932
// Probe (al-runner issue 10350, follow-up uses of ImageHandlerResourceStreams.al): what an InStream from NavApp.GetResource (greeting.txt, y18/high-bytes.bin,
//   trl/Y17LayR1.docx) or from Report.RdlcLayout / Report.WordLayout gives after ONE whole CopyStream into a Temp Blob, with the "Image Handler Management"
//   GetImageSize (the ImageHandler constructor) on it first (tag ...C) and without it (tag ...P). Per scenario: S1 copy, EOS, EOS, Position, EOS;
//   S2 copy, Position, EOS, EOS, Position; S3 copy, EOS, ReadText, EOS, Position, Read(Byte), EOS; S4 copy, EOS, second copy, EOS, Position;
//   S5 copy, second copy without an EOS between, EOS, Position; S6 copy, EOS, Read(Byte), EOS, ReadText, EOS.
// Object ids 70927 - 70935.
// Matrix (review round 5 of the runner change, codeunits 70933 - 70935), the same on BC 27.5, 28.5 and 29.0:
//   - Back to the start before a whole copy (H1; greeting.txt and the RDLC layout stream, with and without the constructor): ReadText(2) then ResetPosition,
//     ReadText(2) then Position := 1, a whole ReadText then ResetPosition, ResetPosition or Position := 1 on a fresh stream, CopyStream with a count of 5 then
//     ResetPosition. Every one: Position is 1 again, the copy is whole (28 / 2786 bytes), EOS No, Position 1, and a second whole copy again whole, EOS No, Position 1.
//   - ReadText to the end of the stream, then Read(Byte) (H2): fails with "Invalid data encountered in stream, unable to read text." (InvalidStreamData), EOS Yes,
//     with or without a whole copy before, for a text and a binary resource, a Temp Blob holding the same bytes, a file ending in LF, CR, NUL or CR LF
//     (ReadText returns 18 characters of the 19 / 20 bytes and Position is 20 / 21), with the constructor, and through a := copy of the InStream variable.
//     After a whole copy a Temp Blob stream is at its end (EOS Yes, ReadText returns an empty text); a resource stream is not (EOS No).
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

codeunit 70933 "LT IHE Matrix"
{
    // Source kinds: 1 greeting.txt, 2 y18/high-bytes.bin, 4 Report.RdlcLayout, 6 Temp Blob holding the 28 bytes of greeting.txt,
    // 7 Temp Blob holding 128 high bytes, 11 ih-eos/lf.txt, 12 ih-eos/cr.txt, 13 ih-eos/nul-byte.txt, 14 ih-eos/crlf.txt
    procedure Open(Kind: Integer; var InStr: InStream; var Blob: Codeunit "Temp Blob")
    var
        OutStr: OutStream;
        i: Integer;
        B: Byte;
    begin
        case Kind of
            1:
                NavApp.GetResource('greeting.txt', InStr);
            2:
                NavApp.GetResource('y18/high-bytes.bin', InStr);
            4:
                Report.RdlcLayout(Report::"RXD Decl Word", InStr);
            6:
                begin
                    Blob.CreateOutStream(OutStr);
                    OutStr.WriteText('Hello from packaged resource');
                    Blob.CreateInStream(InStr);
                end;
            7:
                begin
                    Blob.CreateOutStream(OutStr);
                    for i := 128 to 255 do begin
                        B := i;
                        OutStr.Write(B);
                    end;
                    Blob.CreateInStream(InStr);
                end;
            11:
                NavApp.GetResource('ih-eos/lf.txt', InStr);
            12:
                NavApp.GetResource('ih-eos/cr.txt', InStr);
            13:
                NavApp.GetResource('ih-eos/nul-byte.txt', InStr);
            14:
                NavApp.GetResource('ih-eos/crlf.txt', InStr);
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

    procedure Copy(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream; Count: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        if Count > 0 then
            CopyStream(OutStr, InStr, Count)
        else
            CopyStream(OutStr, InStr);
        Obs.Observe(Tag + ' len', Format(TempBlob.Length()));
    end;

    procedure Pos(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    begin
        Obs.Observe(Tag + ' pos', Format(InStr.Position()));
    end;

    procedure Eos(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    begin
        Obs.Observe(Tag + ' eos', Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryReadText(var InStr: InStream; var Txt: Text)
    begin
        InStr.ReadText(Txt);
    end;

    [TryFunction]
    local procedure TryReadByte(var InStr: InStream; var B: Byte)
    begin
        InStr.Read(B);
    end;

    procedure ReadAll(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    var
        Txt: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        Txt := 'x';
        Ok := TryReadText(InStr, Txt);
        Obs.Observe(Tag + ' ok', Format(Ok));
        Obs.Observe(Tag + ' text len', Format(StrLen(Txt)));
        if not Ok then
            Obs.ObserveError(Tag + ' err');
    end;

    procedure ReadOne(var Obs: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    var
        B: Byte;
        Ok: Boolean;
    begin
        ClearLastError();
        B := 77;
        Ok := TryReadByte(InStr, B);
        Obs.Observe(Tag + ' ok', Format(Ok));
        Obs.Observe(Tag + ' byte', Format(B));
        if not Ok then
            Obs.ObserveError(Tag + ' err');
    end;

    // Seq 1 ReadText(2) + ResetPosition; 2 ReadText(2) + Position := 1; 3 whole ReadText + ResetPosition; 4 ResetPosition on a fresh stream;
    // 5 Position := 1 on a fresh stream; 6 CopyStream with Count 5 + ResetPosition. Then a whole copy, EOS, Position, a second whole copy, EOS, Position.
    procedure RunReset(var Obs: Codeunit "Probe Observer"; Tag: Text; Kind: Integer; UseCtor: Boolean; Seq: Integer)
    var
        InStr: InStream;
        Blob: Codeunit "Temp Blob";
        Txt: Text;
    begin
        Open(Kind, InStr, Blob);
        if UseCtor then
            Ctor(InStr);
        case Seq of
            1:
                begin
                    InStr.ReadText(Txt, 2);
                    Obs.Observe(Tag + ' read len', Format(StrLen(Txt)));
                    Pos(Obs, Tag + ' p1', InStr);
                    InStr.ResetPosition();
                end;
            2:
                begin
                    InStr.ReadText(Txt, 2);
                    Obs.Observe(Tag + ' read len', Format(StrLen(Txt)));
                    Pos(Obs, Tag + ' p1', InStr);
                    InStr.Position := 1;
                end;
            3:
                begin
                    InStr.ReadText(Txt);
                    Obs.Observe(Tag + ' read len', Format(StrLen(Txt)));
                    Pos(Obs, Tag + ' p1', InStr);
                    InStr.ResetPosition();
                end;
            4:
                InStr.ResetPosition();
            5:
                InStr.Position := 1;
            6:
                begin
                    Copy(Obs, Tag + ' pre', InStr, 5);
                    Pos(Obs, Tag + ' p1', InStr);
                    InStr.ResetPosition();
                end;
        end;
        Pos(Obs, Tag + ' p2', InStr);
        Copy(Obs, Tag + ' c1', InStr, 0);
        Eos(Obs, Tag + ' a', InStr);
        Pos(Obs, Tag + ' a', InStr);
        Copy(Obs, Tag + ' c2', InStr, 0);
        Eos(Obs, Tag + ' b', InStr);
        Pos(Obs, Tag + ' b', InStr);
    end;

    // ReadText, EOS, Position, Read(Byte), EOS, with a whole copy before (WithCopy) or none. Share: 0 none, 1 ReadText and Read(Byte) through a :=
    // copy of the stream variable, 2 ReadText through the original and Read(Byte) through the copy.
    procedure RunRead(var Obs: Codeunit "Probe Observer"; Tag: Text; Kind: Integer; UseCtor: Boolean; WithCopy: Boolean; Share: Integer)
    var
        InStr: InStream;
        Alias: InStream;
        Blob: Codeunit "Temp Blob";
    begin
        Open(Kind, InStr, Blob);
        if UseCtor then
            Ctor(InStr);
        if Share > 0 then
            Alias := InStr;
        if WithCopy then begin
            Copy(Obs, Tag + ' c1', InStr, 0);
            Eos(Obs, Tag + ' a', InStr);
        end;
        if Share = 1 then begin
            ReadAll(Obs, Tag + ' rt', Alias);
            Eos(Obs, Tag + ' b', Alias);
            Pos(Obs, Tag + ' b', Alias);
            ReadOne(Obs, Tag + ' rb', Alias);
            Eos(Obs, Tag + ' c', Alias);
        end else begin
            ReadAll(Obs, Tag + ' rt', InStr);
            Eos(Obs, Tag + ' b', InStr);
            Pos(Obs, Tag + ' b', InStr);
            if Share = 2 then begin
                ReadOne(Obs, Tag + ' rb', Alias);
                Eos(Obs, Tag + ' c', Alias);
            end else begin
                ReadOne(Obs, Tag + ' rb', InStr);
                Eos(Obs, Tag + ' c', InStr);
            end;
        end;
    end;
}

codeunit 70934 "LT IHE Reset Matrix"
{
    Subtype = Test;

    [Test]
    procedure H1_Text_Ctor_ReadTwoReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textC h11', 1, true, 1);
        Observer.Expect('textC h11 read len', '2');
        Observer.Expect('textC h11 p1 pos', '3');
        Observer.Expect('textC h11 p2 pos', '1');
        Observer.Expect('textC h11 c1 len', '28');
        Observer.Expect('textC h11 a eos', 'No');
        Observer.Expect('textC h11 a pos', '1');
        Observer.Expect('textC h11 c2 len', '28');
        Observer.Expect('textC h11 b eos', 'No');
        Observer.Expect('textC h11 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Ctor_ReadTwoPositionOne()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textC h12', 1, true, 2);
        Observer.Expect('textC h12 read len', '2');
        Observer.Expect('textC h12 p1 pos', '3');
        Observer.Expect('textC h12 p2 pos', '1');
        Observer.Expect('textC h12 c1 len', '28');
        Observer.Expect('textC h12 a eos', 'No');
        Observer.Expect('textC h12 a pos', '1');
        Observer.Expect('textC h12 c2 len', '28');
        Observer.Expect('textC h12 b eos', 'No');
        Observer.Expect('textC h12 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Ctor_ReadTextReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textC h13', 1, true, 3);
        Observer.Expect('textC h13 read len', '28');
        Observer.Expect('textC h13 p1 pos', '29');
        Observer.Expect('textC h13 p2 pos', '1');
        Observer.Expect('textC h13 c1 len', '28');
        Observer.Expect('textC h13 a eos', 'No');
        Observer.Expect('textC h13 a pos', '1');
        Observer.Expect('textC h13 c2 len', '28');
        Observer.Expect('textC h13 b eos', 'No');
        Observer.Expect('textC h13 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Ctor_ResetFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textC h14', 1, true, 4);
        Observer.Expect('textC h14 p2 pos', '1');
        Observer.Expect('textC h14 c1 len', '28');
        Observer.Expect('textC h14 a eos', 'No');
        Observer.Expect('textC h14 a pos', '1');
        Observer.Expect('textC h14 c2 len', '28');
        Observer.Expect('textC h14 b eos', 'No');
        Observer.Expect('textC h14 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Ctor_PositionOneFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textC h15', 1, true, 5);
        Observer.Expect('textC h15 p2 pos', '1');
        Observer.Expect('textC h15 c1 len', '28');
        Observer.Expect('textC h15 a eos', 'No');
        Observer.Expect('textC h15 a pos', '1');
        Observer.Expect('textC h15 c2 len', '28');
        Observer.Expect('textC h15 b eos', 'No');
        Observer.Expect('textC h15 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Ctor_CountFiveReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textC h16', 1, true, 6);
        Observer.Expect('textC h16 pre len', '5');
        Observer.Expect('textC h16 p1 pos', '6');
        Observer.Expect('textC h16 p2 pos', '1');
        Observer.Expect('textC h16 c1 len', '28');
        Observer.Expect('textC h16 a eos', 'No');
        Observer.Expect('textC h16 a pos', '1');
        Observer.Expect('textC h16 c2 len', '28');
        Observer.Expect('textC h16 b eos', 'No');
        Observer.Expect('textC h16 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Plain_ReadTwoReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textP h11', 1, false, 1);
        Observer.Expect('textP h11 read len', '2');
        Observer.Expect('textP h11 p1 pos', '3');
        Observer.Expect('textP h11 p2 pos', '1');
        Observer.Expect('textP h11 c1 len', '28');
        Observer.Expect('textP h11 a eos', 'No');
        Observer.Expect('textP h11 a pos', '1');
        Observer.Expect('textP h11 c2 len', '28');
        Observer.Expect('textP h11 b eos', 'No');
        Observer.Expect('textP h11 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Plain_ReadTwoPositionOne()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textP h12', 1, false, 2);
        Observer.Expect('textP h12 read len', '2');
        Observer.Expect('textP h12 p1 pos', '3');
        Observer.Expect('textP h12 p2 pos', '1');
        Observer.Expect('textP h12 c1 len', '28');
        Observer.Expect('textP h12 a eos', 'No');
        Observer.Expect('textP h12 a pos', '1');
        Observer.Expect('textP h12 c2 len', '28');
        Observer.Expect('textP h12 b eos', 'No');
        Observer.Expect('textP h12 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Plain_ReadTextReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textP h13', 1, false, 3);
        Observer.Expect('textP h13 read len', '28');
        Observer.Expect('textP h13 p1 pos', '29');
        Observer.Expect('textP h13 p2 pos', '1');
        Observer.Expect('textP h13 c1 len', '28');
        Observer.Expect('textP h13 a eos', 'No');
        Observer.Expect('textP h13 a pos', '1');
        Observer.Expect('textP h13 c2 len', '28');
        Observer.Expect('textP h13 b eos', 'No');
        Observer.Expect('textP h13 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Plain_ResetFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textP h14', 1, false, 4);
        Observer.Expect('textP h14 p2 pos', '1');
        Observer.Expect('textP h14 c1 len', '28');
        Observer.Expect('textP h14 a eos', 'No');
        Observer.Expect('textP h14 a pos', '1');
        Observer.Expect('textP h14 c2 len', '28');
        Observer.Expect('textP h14 b eos', 'No');
        Observer.Expect('textP h14 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Plain_PositionOneFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textP h15', 1, false, 5);
        Observer.Expect('textP h15 p2 pos', '1');
        Observer.Expect('textP h15 c1 len', '28');
        Observer.Expect('textP h15 a eos', 'No');
        Observer.Expect('textP h15 a pos', '1');
        Observer.Expect('textP h15 c2 len', '28');
        Observer.Expect('textP h15 b eos', 'No');
        Observer.Expect('textP h15 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Text_Plain_CountFiveReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'textP h16', 1, false, 6);
        Observer.Expect('textP h16 pre len', '5');
        Observer.Expect('textP h16 p1 pos', '6');
        Observer.Expect('textP h16 p2 pos', '1');
        Observer.Expect('textP h16 c1 len', '28');
        Observer.Expect('textP h16 a eos', 'No');
        Observer.Expect('textP h16 a pos', '1');
        Observer.Expect('textP h16 c2 len', '28');
        Observer.Expect('textP h16 b eos', 'No');
        Observer.Expect('textP h16 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Ctor_ReadTwoReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcC h11', 4, true, 1);
        Observer.Expect('rdlcC h11 read len', '2');
        Observer.Expect('rdlcC h11 p1 pos', '3');
        Observer.Expect('rdlcC h11 p2 pos', '1');
        Observer.Expect('rdlcC h11 c1 len', '2786');
        Observer.Expect('rdlcC h11 a eos', 'No');
        Observer.Expect('rdlcC h11 a pos', '1');
        Observer.Expect('rdlcC h11 c2 len', '2786');
        Observer.Expect('rdlcC h11 b eos', 'No');
        Observer.Expect('rdlcC h11 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Ctor_ReadTwoPositionOne()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcC h12', 4, true, 2);
        Observer.Expect('rdlcC h12 read len', '2');
        Observer.Expect('rdlcC h12 p1 pos', '3');
        Observer.Expect('rdlcC h12 p2 pos', '1');
        Observer.Expect('rdlcC h12 c1 len', '2786');
        Observer.Expect('rdlcC h12 a eos', 'No');
        Observer.Expect('rdlcC h12 a pos', '1');
        Observer.Expect('rdlcC h12 c2 len', '2786');
        Observer.Expect('rdlcC h12 b eos', 'No');
        Observer.Expect('rdlcC h12 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Ctor_ReadTextReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcC h13', 4, true, 3);
        Observer.Expect('rdlcC h13 read len', '41');
        Observer.Expect('rdlcC h13 p1 pos', '44');
        Observer.Expect('rdlcC h13 p2 pos', '1');
        Observer.Expect('rdlcC h13 c1 len', '2786');
        Observer.Expect('rdlcC h13 a eos', 'No');
        Observer.Expect('rdlcC h13 a pos', '1');
        Observer.Expect('rdlcC h13 c2 len', '2786');
        Observer.Expect('rdlcC h13 b eos', 'No');
        Observer.Expect('rdlcC h13 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Ctor_ResetFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcC h14', 4, true, 4);
        Observer.Expect('rdlcC h14 p2 pos', '1');
        Observer.Expect('rdlcC h14 c1 len', '2786');
        Observer.Expect('rdlcC h14 a eos', 'No');
        Observer.Expect('rdlcC h14 a pos', '1');
        Observer.Expect('rdlcC h14 c2 len', '2786');
        Observer.Expect('rdlcC h14 b eos', 'No');
        Observer.Expect('rdlcC h14 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Ctor_PositionOneFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcC h15', 4, true, 5);
        Observer.Expect('rdlcC h15 p2 pos', '1');
        Observer.Expect('rdlcC h15 c1 len', '2786');
        Observer.Expect('rdlcC h15 a eos', 'No');
        Observer.Expect('rdlcC h15 a pos', '1');
        Observer.Expect('rdlcC h15 c2 len', '2786');
        Observer.Expect('rdlcC h15 b eos', 'No');
        Observer.Expect('rdlcC h15 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Ctor_CountFiveReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcC h16', 4, true, 6);
        Observer.Expect('rdlcC h16 pre len', '5');
        Observer.Expect('rdlcC h16 p1 pos', '6');
        Observer.Expect('rdlcC h16 p2 pos', '1');
        Observer.Expect('rdlcC h16 c1 len', '2786');
        Observer.Expect('rdlcC h16 a eos', 'No');
        Observer.Expect('rdlcC h16 a pos', '1');
        Observer.Expect('rdlcC h16 c2 len', '2786');
        Observer.Expect('rdlcC h16 b eos', 'No');
        Observer.Expect('rdlcC h16 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Plain_ReadTwoReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcP h11', 4, false, 1);
        Observer.Expect('rdlcP h11 read len', '2');
        Observer.Expect('rdlcP h11 p1 pos', '3');
        Observer.Expect('rdlcP h11 p2 pos', '1');
        Observer.Expect('rdlcP h11 c1 len', '2786');
        Observer.Expect('rdlcP h11 a eos', 'No');
        Observer.Expect('rdlcP h11 a pos', '1');
        Observer.Expect('rdlcP h11 c2 len', '2786');
        Observer.Expect('rdlcP h11 b eos', 'No');
        Observer.Expect('rdlcP h11 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Plain_ReadTwoPositionOne()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcP h12', 4, false, 2);
        Observer.Expect('rdlcP h12 read len', '2');
        Observer.Expect('rdlcP h12 p1 pos', '3');
        Observer.Expect('rdlcP h12 p2 pos', '1');
        Observer.Expect('rdlcP h12 c1 len', '2786');
        Observer.Expect('rdlcP h12 a eos', 'No');
        Observer.Expect('rdlcP h12 a pos', '1');
        Observer.Expect('rdlcP h12 c2 len', '2786');
        Observer.Expect('rdlcP h12 b eos', 'No');
        Observer.Expect('rdlcP h12 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Plain_ReadTextReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcP h13', 4, false, 3);
        Observer.Expect('rdlcP h13 read len', '41');
        Observer.Expect('rdlcP h13 p1 pos', '44');
        Observer.Expect('rdlcP h13 p2 pos', '1');
        Observer.Expect('rdlcP h13 c1 len', '2786');
        Observer.Expect('rdlcP h13 a eos', 'No');
        Observer.Expect('rdlcP h13 a pos', '1');
        Observer.Expect('rdlcP h13 c2 len', '2786');
        Observer.Expect('rdlcP h13 b eos', 'No');
        Observer.Expect('rdlcP h13 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Plain_ResetFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcP h14', 4, false, 4);
        Observer.Expect('rdlcP h14 p2 pos', '1');
        Observer.Expect('rdlcP h14 c1 len', '2786');
        Observer.Expect('rdlcP h14 a eos', 'No');
        Observer.Expect('rdlcP h14 a pos', '1');
        Observer.Expect('rdlcP h14 c2 len', '2786');
        Observer.Expect('rdlcP h14 b eos', 'No');
        Observer.Expect('rdlcP h14 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Plain_PositionOneFresh()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcP h15', 4, false, 5);
        Observer.Expect('rdlcP h15 p2 pos', '1');
        Observer.Expect('rdlcP h15 c1 len', '2786');
        Observer.Expect('rdlcP h15 a eos', 'No');
        Observer.Expect('rdlcP h15 a pos', '1');
        Observer.Expect('rdlcP h15 c2 len', '2786');
        Observer.Expect('rdlcP h15 b eos', 'No');
        Observer.Expect('rdlcP h15 b pos', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1_Rdlc_Plain_CountFiveReset()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunReset(Observer, 'rdlcP h16', 4, false, 6);
        Observer.Expect('rdlcP h16 pre len', '5');
        Observer.Expect('rdlcP h16 p1 pos', '6');
        Observer.Expect('rdlcP h16 p2 pos', '1');
        Observer.Expect('rdlcP h16 c1 len', '2786');
        Observer.Expect('rdlcP h16 a eos', 'No');
        Observer.Expect('rdlcP h16 a pos', '1');
        Observer.Expect('rdlcP h16 c2 len', '2786');
        Observer.Expect('rdlcP h16 b eos', 'No');
        Observer.Expect('rdlcP h16 b pos', '1');
        Observer.Verify();
    end;
}

codeunit 70935 "LT IHE Read Matrix"
{
    Subtype = Test;

    [Test]
    procedure H2_Text_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'text nocopy', 1, false, false, 0);
        Observer.Expect('text nocopy rt ok', 'Yes');
        Observer.Expect('text nocopy rt text len', '28');
        Observer.Expect('text nocopy b eos', 'Yes');
        Observer.Expect('text nocopy b pos', '29');
        Observer.Expect('text nocopy rb ok', 'No');
        Observer.Expect('text nocopy rb byte', 'M');
        Observer.Expect('text nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('text nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('text nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Text_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'text copy', 1, false, true, 0);
        Observer.Expect('text copy c1 len', '28');
        Observer.Expect('text copy a eos', 'No');
        Observer.Expect('text copy rt ok', 'Yes');
        Observer.Expect('text copy rt text len', '28');
        Observer.Expect('text copy b eos', 'Yes');
        Observer.Expect('text copy b pos', '29');
        Observer.Expect('text copy rb ok', 'No');
        Observer.Expect('text copy rb byte', 'M');
        Observer.Expect('text copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('text copy rb err|code', 'InvalidStreamData');
        Observer.Expect('text copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Binary_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'binary nocopy', 2, false, false, 0);
        Observer.Expect('binary nocopy rt ok', 'Yes');
        Observer.Expect('binary nocopy rt text len', '128');
        Observer.Expect('binary nocopy b eos', 'Yes');
        Observer.Expect('binary nocopy b pos', '129');
        Observer.Expect('binary nocopy rb ok', 'No');
        Observer.Expect('binary nocopy rb byte', 'M');
        Observer.Expect('binary nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('binary nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('binary nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Binary_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'binary copy', 2, false, true, 0);
        Observer.Expect('binary copy c1 len', '128');
        Observer.Expect('binary copy a eos', 'No');
        Observer.Expect('binary copy rt ok', 'Yes');
        Observer.Expect('binary copy rt text len', '128');
        Observer.Expect('binary copy b eos', 'Yes');
        Observer.Expect('binary copy b pos', '129');
        Observer.Expect('binary copy rb ok', 'No');
        Observer.Expect('binary copy rb byte', 'M');
        Observer.Expect('binary copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('binary copy rb err|code', 'InvalidStreamData');
        Observer.Expect('binary copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_BlobText_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'blobtext nocopy', 6, false, false, 0);
        Observer.Expect('blobtext nocopy rt ok', 'Yes');
        Observer.Expect('blobtext nocopy rt text len', '28');
        Observer.Expect('blobtext nocopy b eos', 'Yes');
        Observer.Expect('blobtext nocopy b pos', '29');
        Observer.Expect('blobtext nocopy rb ok', 'No');
        Observer.Expect('blobtext nocopy rb byte', 'M');
        Observer.Expect('blobtext nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('blobtext nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('blobtext nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_BlobText_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'blobtext copy', 6, false, true, 0);
        Observer.Expect('blobtext copy c1 len', '28');
        Observer.Expect('blobtext copy a eos', 'Yes');
        Observer.Expect('blobtext copy rt ok', 'Yes');
        Observer.Expect('blobtext copy rt text len', '0');
        Observer.Expect('blobtext copy b eos', 'Yes');
        Observer.Expect('blobtext copy b pos', '29');
        Observer.Expect('blobtext copy rb ok', 'No');
        Observer.Expect('blobtext copy rb byte', 'M');
        Observer.Expect('blobtext copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('blobtext copy rb err|code', 'InvalidStreamData');
        Observer.Expect('blobtext copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_BlobBinary_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'blobbinary nocopy', 7, false, false, 0);
        Observer.Expect('blobbinary nocopy rt ok', 'Yes');
        Observer.Expect('blobbinary nocopy rt text len', '128');
        Observer.Expect('blobbinary nocopy b eos', 'Yes');
        Observer.Expect('blobbinary nocopy b pos', '129');
        Observer.Expect('blobbinary nocopy rb ok', 'No');
        Observer.Expect('blobbinary nocopy rb byte', 'M');
        Observer.Expect('blobbinary nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('blobbinary nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('blobbinary nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_BlobBinary_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'blobbinary copy', 7, false, true, 0);
        Observer.Expect('blobbinary copy c1 len', '128');
        Observer.Expect('blobbinary copy a eos', 'Yes');
        Observer.Expect('blobbinary copy rt ok', 'Yes');
        Observer.Expect('blobbinary copy rt text len', '0');
        Observer.Expect('blobbinary copy b eos', 'Yes');
        Observer.Expect('blobbinary copy b pos', '129');
        Observer.Expect('blobbinary copy rb ok', 'No');
        Observer.Expect('blobbinary copy rb byte', 'M');
        Observer.Expect('blobbinary copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('blobbinary copy rb err|code', 'InvalidStreamData');
        Observer.Expect('blobbinary copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsLf_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endslf nocopy', 11, false, false, 0);
        Observer.Expect('endslf nocopy rt ok', 'Yes');
        Observer.Expect('endslf nocopy rt text len', '18');
        Observer.Expect('endslf nocopy b eos', 'Yes');
        Observer.Expect('endslf nocopy b pos', '20');
        Observer.Expect('endslf nocopy rb ok', 'No');
        Observer.Expect('endslf nocopy rb byte', 'M');
        Observer.Expect('endslf nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endslf nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('endslf nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsLf_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endslf copy', 11, false, true, 0);
        Observer.Expect('endslf copy c1 len', '19');
        Observer.Expect('endslf copy a eos', 'No');
        Observer.Expect('endslf copy rt ok', 'Yes');
        Observer.Expect('endslf copy rt text len', '18');
        Observer.Expect('endslf copy b eos', 'Yes');
        Observer.Expect('endslf copy b pos', '20');
        Observer.Expect('endslf copy rb ok', 'No');
        Observer.Expect('endslf copy rb byte', 'M');
        Observer.Expect('endslf copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endslf copy rb err|code', 'InvalidStreamData');
        Observer.Expect('endslf copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsCr_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endscr nocopy', 12, false, false, 0);
        Observer.Expect('endscr nocopy rt ok', 'Yes');
        Observer.Expect('endscr nocopy rt text len', '18');
        Observer.Expect('endscr nocopy b eos', 'Yes');
        Observer.Expect('endscr nocopy b pos', '20');
        Observer.Expect('endscr nocopy rb ok', 'No');
        Observer.Expect('endscr nocopy rb byte', 'M');
        Observer.Expect('endscr nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endscr nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('endscr nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsCr_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endscr copy', 12, false, true, 0);
        Observer.Expect('endscr copy c1 len', '19');
        Observer.Expect('endscr copy a eos', 'No');
        Observer.Expect('endscr copy rt ok', 'Yes');
        Observer.Expect('endscr copy rt text len', '18');
        Observer.Expect('endscr copy b eos', 'Yes');
        Observer.Expect('endscr copy b pos', '20');
        Observer.Expect('endscr copy rb ok', 'No');
        Observer.Expect('endscr copy rb byte', 'M');
        Observer.Expect('endscr copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endscr copy rb err|code', 'InvalidStreamData');
        Observer.Expect('endscr copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsNul_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endsnul nocopy', 13, false, false, 0);
        Observer.Expect('endsnul nocopy rt ok', 'Yes');
        Observer.Expect('endsnul nocopy rt text len', '18');
        Observer.Expect('endsnul nocopy b eos', 'Yes');
        Observer.Expect('endsnul nocopy b pos', '20');
        Observer.Expect('endsnul nocopy rb ok', 'No');
        Observer.Expect('endsnul nocopy rb byte', 'M');
        Observer.Expect('endsnul nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endsnul nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('endsnul nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsNul_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endsnul copy', 13, false, true, 0);
        Observer.Expect('endsnul copy c1 len', '19');
        Observer.Expect('endsnul copy a eos', 'No');
        Observer.Expect('endsnul copy rt ok', 'Yes');
        Observer.Expect('endsnul copy rt text len', '18');
        Observer.Expect('endsnul copy b eos', 'Yes');
        Observer.Expect('endsnul copy b pos', '20');
        Observer.Expect('endsnul copy rb ok', 'No');
        Observer.Expect('endsnul copy rb byte', 'M');
        Observer.Expect('endsnul copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endsnul copy rb err|code', 'InvalidStreamData');
        Observer.Expect('endsnul copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsCrLf_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endscrlf nocopy', 14, false, false, 0);
        Observer.Expect('endscrlf nocopy rt ok', 'Yes');
        Observer.Expect('endscrlf nocopy rt text len', '18');
        Observer.Expect('endscrlf nocopy b eos', 'Yes');
        Observer.Expect('endscrlf nocopy b pos', '21');
        Observer.Expect('endscrlf nocopy rb ok', 'No');
        Observer.Expect('endscrlf nocopy rb byte', 'M');
        Observer.Expect('endscrlf nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endscrlf nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('endscrlf nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_EndsCrLf_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'endscrlf copy', 14, false, true, 0);
        Observer.Expect('endscrlf copy c1 len', '20');
        Observer.Expect('endscrlf copy a eos', 'No');
        Observer.Expect('endscrlf copy rt ok', 'Yes');
        Observer.Expect('endscrlf copy rt text len', '18');
        Observer.Expect('endscrlf copy b eos', 'Yes');
        Observer.Expect('endscrlf copy b pos', '21');
        Observer.Expect('endscrlf copy rb ok', 'No');
        Observer.Expect('endscrlf copy rb byte', 'M');
        Observer.Expect('endscrlf copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('endscrlf copy rb err|code', 'InvalidStreamData');
        Observer.Expect('endscrlf copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Text_Ctor_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'textC nocopy', 1, true, false, 0);
        Observer.Expect('textC nocopy rt ok', 'Yes');
        Observer.Expect('textC nocopy rt text len', '28');
        Observer.Expect('textC nocopy b eos', 'Yes');
        Observer.Expect('textC nocopy b pos', '29');
        Observer.Expect('textC nocopy rb ok', 'No');
        Observer.Expect('textC nocopy rb byte', 'M');
        Observer.Expect('textC nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('textC nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('textC nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Binary_Ctor_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'binaryC nocopy', 2, true, false, 0);
        Observer.Expect('binaryC nocopy rt ok', 'Yes');
        Observer.Expect('binaryC nocopy rt text len', '128');
        Observer.Expect('binaryC nocopy b eos', 'Yes');
        Observer.Expect('binaryC nocopy b pos', '129');
        Observer.Expect('binaryC nocopy rb ok', 'No');
        Observer.Expect('binaryC nocopy rb byte', 'M');
        Observer.Expect('binaryC nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('binaryC nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('binaryC nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Text_Shared1_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'shared1 nocopy', 1, false, false, 1);
        Observer.Expect('shared1 nocopy rt ok', 'Yes');
        Observer.Expect('shared1 nocopy rt text len', '28');
        Observer.Expect('shared1 nocopy b eos', 'Yes');
        Observer.Expect('shared1 nocopy b pos', '29');
        Observer.Expect('shared1 nocopy rb ok', 'No');
        Observer.Expect('shared1 nocopy rb byte', 'M');
        Observer.Expect('shared1 nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('shared1 nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('shared1 nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Text_Shared2_NoCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'shared2 nocopy', 1, false, false, 2);
        Observer.Expect('shared2 nocopy rt ok', 'Yes');
        Observer.Expect('shared2 nocopy rt text len', '28');
        Observer.Expect('shared2 nocopy b eos', 'Yes');
        Observer.Expect('shared2 nocopy b pos', '29');
        Observer.Expect('shared2 nocopy rb ok', 'No');
        Observer.Expect('shared2 nocopy rb byte', 'M');
        Observer.Expect('shared2 nocopy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('shared2 nocopy rb err|code', 'InvalidStreamData');
        Observer.Expect('shared2 nocopy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Text_Shared1_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'shared1 copy', 1, false, true, 1);
        Observer.Expect('shared1 copy c1 len', '28');
        Observer.Expect('shared1 copy a eos', 'No');
        Observer.Expect('shared1 copy rt ok', 'Yes');
        Observer.Expect('shared1 copy rt text len', '28');
        Observer.Expect('shared1 copy b eos', 'Yes');
        Observer.Expect('shared1 copy b pos', '29');
        Observer.Expect('shared1 copy rb ok', 'No');
        Observer.Expect('shared1 copy rb byte', 'M');
        Observer.Expect('shared1 copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('shared1 copy rb err|code', 'InvalidStreamData');
        Observer.Expect('shared1 copy c eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H2_Text_Shared2_AfterCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: Codeunit "LT IHE Matrix";
    begin
        M.RunRead(Observer, 'shared2 copy', 1, false, true, 2);
        Observer.Expect('shared2 copy c1 len', '28');
        Observer.Expect('shared2 copy a eos', 'No');
        Observer.Expect('shared2 copy rt ok', 'Yes');
        Observer.Expect('shared2 copy rt text len', '28');
        Observer.Expect('shared2 copy b eos', 'Yes');
        Observer.Expect('shared2 copy b pos', '29');
        Observer.Expect('shared2 copy rb ok', 'No');
        Observer.Expect('shared2 copy rb byte', 'M');
        Observer.Expect('shared2 copy rb err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('shared2 copy rb err|code', 'InvalidStreamData');
        Observer.Expect('shared2 copy c eos', 'Yes');
        Observer.Verify();
    end;
}
