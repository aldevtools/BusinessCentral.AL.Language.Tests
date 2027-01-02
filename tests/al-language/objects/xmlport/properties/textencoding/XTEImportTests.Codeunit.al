// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-textencoding-method
// Scope: in-scope
// Fixtures used: table 60008 "ALT Blob" (temporary, the source stream), Assert; table 77306 and ports 77307-77315 (XTEFixtures.al).
// local object: see XTEFixtures.al.
// Probe: written against BC 28.5 (al-runner issue 12402): which encoding an XmlPort import reads its source with.
//   - Format = VariableText and FixedText: the encoding set last (on the variable or in a trigger) decides; with none set, the declared
//     TextEncoding; with neither, MSDos. A call made per record during the import has no effect.
//   - UTF8 and UTF16 both take a byte order mark (UTF-8, UTF-16 little or big endian) and without one read UTF-8, bad bytes as U+FFFD.
//   - Windows and MSDos take no byte order mark; a UTF-16 source then fails on its zero bytes.
//   - Format = Xml: TextEncoding(...) has no effect.
// The Windows and MSDos code pages are settings of the server. The expected values are those of a server with Windows code page 1252 and the
//   OEM table of the sandbox containers; the reporter's tests use only characters that both code pages of common locales have.
// Values: "[A|B]" per imported row, each field as the codes of its characters.
// BC versions: 27, 28, 29 (corpus CI)

codeunit 77316 "XTE Import Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        P: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone;
        E: Option Unset,MSDos,UTF8,UTF16,Windows;

    // The reporter's eight shapes: 'Müller;Größe' written with one stream encoding, read with the encoding the program sets.
    [Test]
    procedure Trigger_WrittenUtf8_ReadUtf8()
    begin
        CheckUmlaut(TextEncoding::UTF8, E::Unset, E::UTF8, Plain());
    end;

    [Test]
    procedure Trigger_WrittenWindows_ReadWindows()
    begin
        CheckUmlaut(TextEncoding::Windows, E::Unset, E::Windows, Plain());
    end;

    [Test]
    procedure Trigger_WrittenMsDos_ReadMsDos()
    begin
        CheckUmlaut(TextEncoding::MSDos, E::Unset, E::MSDos, Plain());
    end;

    [Test]
    procedure Trigger_WrittenUtf8_ReadWindows()
    begin
        CheckUmlaut(TextEncoding::UTF8, E::Unset, E::Windows, Mojibake());
    end;

    [Test]
    procedure Variable_WrittenUtf8_ReadUtf8()
    begin
        CheckUmlaut(TextEncoding::UTF8, E::UTF8, E::Unset, Plain());
    end;

    [Test]
    procedure Variable_WrittenWindows_ReadWindows()
    begin
        CheckUmlaut(TextEncoding::Windows, E::Windows, E::Unset, Plain());
    end;

    [Test]
    procedure Variable_WrittenMsDos_ReadMsDos()
    begin
        CheckUmlaut(TextEncoding::MSDos, E::MSDos, E::Unset, Plain());
    end;

    [Test]
    procedure Variable_WrittenUtf8_ReadWindows()
    begin
        CheckUmlaut(TextEncoding::UTF8, E::Windows, E::Unset, Mojibake());
    end;

    [Test]
    procedure NothingSet_TheDeclaredEncodingDecides_ElseMsDos()
    begin
        CheckImport(P::VarNone, E::Unset, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarUtf8, E::Unset, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarWindows, E::Unset, E::Unset, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarMsDos, E::Unset, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarUtf16, E::Unset, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarNone, E::Unset, E::Unset, K1(), '[77,8220,338,203,233,188|120]');
        CheckImport(P::VarUtf16, E::Unset, E::Unset, K1(), '[77,252,8364|120]');
    end;

    [Test]
    procedure SetOnTheVariable_WinsOverTheDeclared()
    begin
        CheckImport(P::VarNone, E::MSDos, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarNone, E::UTF8, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarNone, E::UTF16, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarNone, E::Windows, E::Unset, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarUtf8, E::MSDos, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarUtf8, E::Windows, E::Unset, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarWindows, E::MSDos, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarWindows, E::UTF8, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarMsDos, E::Windows, E::Unset, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarMsDos, E::UTF8, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarUtf16, E::MSDos, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarUtf16, E::Windows, E::Unset, K6(), '[77,252,8364,129,376|120]');
    end;

    [Test]
    procedure SetInOnPreXmlPort_WinsOverTheDeclared()
    begin
        CheckImport(P::VarWindows, E::Unset, E::MSDos, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarWindows, E::Unset, E::UTF8, K6(), '[77,65533,65533,65533,65533|120]');
    end;

    [Test]
    procedure SetOnTheVariableThenInTheTrigger_TheTriggerWins()
    begin
        CheckImport(P::VarNone, E::MSDos, E::Windows, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarNone, E::Windows, E::MSDos, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarWindows, E::MSDos, E::Windows, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarWindows, E::Windows, E::MSDos, K6(), '[77,253,199,252,402|120]');
    end;

    [Test]
    procedure SetInOnInitXmlPort_ALaterSetWins()
    begin
        CheckImport(P::VarInit, E::Unset, E::Unset, K6(), '[77,65533,65533,65533,65533|120]');
        CheckImport(P::VarInit, E::Windows, E::Unset, K6(), '[77,252,8364,129,376|120]');
        CheckImport(P::VarInit, E::MSDos, E::Unset, K6(), '[77,253,199,252,402|120]');
        CheckImport(P::VarInit, E::Unset, E::Windows, K6(), '[77,252,8364,129,376|120]');
    end;

    [Test]
    procedure SetTwiceOnTheVariable_TheSecondWins()
    var
        Src: Record "ALT Blob" temporary;
        Row: Record "XTE Row";
        Port: XmlPort "XTE Var None";
        InS: InStream;
    begin
        Row.DeleteAll();
        WriteBytes(Src, K6(), InS);
        Port.SetSource(InS);
        Port.TextEncoding(TextEncoding::UTF8);
        Port.TextEncoding(TextEncoding::Windows);
        Port.Import();
        Assert.AreEqual('[77,252,8364,129,376|120]', Rows(), '');
    end;

    [Test]
    procedure SetBeforeSetSource_StaysInForce()
    begin
        CheckBeforeSetSource(P::VarNone, E::UTF8, K6(), '[77,65533,65533,65533,65533|120]');
        CheckBeforeSetSource(P::VarNone, E::Windows, K6(), '[77,252,8364,129,376|120]');
        CheckBeforeSetSource(P::VarWindows, E::UTF8, K6(), '[77,65533,65533,65533,65533|120]');
    end;

    [Test]
    procedure SetPerRecordDuringTheImport_NoEffect()
    begin
        CheckPerRecord(P::VarNone, E::UTF8, K6(), '[77,253,199,252,402|120]');
        CheckPerRecord(P::VarNone, E::Windows, K6(), '[77,253,199,252,402|120]');
        CheckPerRecord(P::VarWindows, E::UTF8, K6(), '[77,252,8364,129,376|120]');
    end;

    [Test]
    procedure Utf8AndUtf16_TakeAByteOrderMark_ElseReadUtf8()
    begin
        CheckImport(P::VarNone, E::UTF8, E::Unset, K2(), '[77,252,8364|120]');
        CheckImport(P::VarNone, E::UTF16, E::Unset, K2(), '[77,252,8364|120]');
        CheckImport(P::VarNone, E::UTF8, E::Unset, K3(), '[77,252,8364|120]');
        CheckImport(P::VarNone, E::UTF16, E::Unset, K3(), '[77,252,8364|120]');
        CheckImport(P::VarNone, E::UTF8, E::Unset, K5(), '[77,252,8364|120]');
        CheckImport(P::VarNone, E::UTF16, E::Unset, K5(), '[77,252,8364|120]');
        CheckImport(P::VarNone, E::UTF16, E::Unset, K1(), '[77,252,8364|120]');
        CheckImport(P::VarUtf8, E::Unset, E::Unset, K2(), '[77,252,8364|120]');
    end;

    [Test]
    procedure WindowsAndMsDos_ReadAUtf8ByteOrderMarkAsCharacters()
    begin
        CheckImport(P::VarNone, E::Unset, E::Unset, K2(), '[217,8249,143,77,8220,338,203,233,188|120]');
        CheckImport(P::VarNone, E::MSDos, E::Unset, K2(), '[217,8249,143,77,8220,338,203,233,188|120]');
        CheckImport(P::VarNone, E::Windows, E::Unset, K2(), '[239,187,191,77,195,188,226,8218,172|120]');
        CheckImport(P::VarWindows, E::Unset, E::Unset, K2(), '[239,187,191,77,195,188,226,8218,172|120]');
    end;

    [Test]
    procedure WindowsAndMsDos_FailOnAUtf16Source()
    begin
        CheckImportError(P::VarNone, E::Unset, K3(), NulError(74));
        CheckImportError(P::VarNone, E::Windows, K3(), NulError(74));
        CheckImportError(P::VarNone, E::Unset, K5(), NulError(73));
        CheckImportError(P::VarNone, E::Windows, K5(), NulError(73));
    end;

    [Test]
    procedure Utf16WithoutAByteOrderMark_FailsWithEveryEncoding()
    begin
        CheckImportError(P::VarNone, E::MSDos, K4(), NulError(72));
        CheckImportError(P::VarNone, E::UTF8, K4(), NulError(72));
        CheckImportError(P::VarNone, E::UTF16, K4(), NulError(72));
        CheckImportError(P::VarNone, E::Windows, K4(), NulError(72));
        CheckImportError(P::VarUtf16, E::Unset, K4(), NulError(72));
    end;

    [Test]
    procedure AllHighBytes_Windows()
    begin
        // Bytes without a character in code page 1252 (81, 8D, 8F, 90, 9D) come in as the same code.
        CheckImport(P::VarNone, E::Windows, E::Unset, K7(), '[8364,129,8218,402,8222,8230,8224,8225,710,8240,352,8249,338,141,381,143,' +
            '144,8216,8217,8220,8221,8226,8211,8212,732,8482,353,8250,339,157,382,376,32,161,162,163,164,165,166,167,168,169,170,171,172,' +
            '173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,' +
            '204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,' +
            '235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255|120]');
    end;

    [Test]
    procedure AllHighBytes_MsDos_Fails()
    var
        Src: Record "ALT Blob" temporary;
        Port: XmlPort "XTE Var None";
        InS: InStream;
    begin
        // One byte decodes to the control character 0F, which the import rejects. The message holds that character, so only the rest is asserted.
        WriteBytes(Src, K7(), InS);
        Port.SetSource(InS);
        asserterror Port.Import();
        Assert.IsTrue(StrPos(GetLastErrorText(), ', hexadecimal value 0x0F, is an invalid character. Line 1, position 101.') > 0,
            GetLastErrorText());
    end;

    [Test]
    procedure FixedText_SameRule()
    begin
        CheckImport(P::FixNone, E::Unset, E::Unset, F6(), '[77,253,199|252,402,120]');
        CheckImport(P::FixNone, E::MSDos, E::Unset, F6(), '[77,253,199|252,402,120]');
        CheckImport(P::FixNone, E::UTF8, E::Unset, F6(), '[77,65533,65533|65533,65533,120]');
        CheckImport(P::FixNone, E::Windows, E::Unset, F6(), '[77,252,8364|129,376,120]');
        CheckImport(P::FixNone, E::Unset, E::UTF8, F6(), '[77,65533,65533|65533,65533,120]');
        CheckImport(P::FixWindows, E::Unset, E::Unset, F6(), '[77,252,8364|129,376,120]');
        CheckImport(P::FixWindows, E::MSDos, E::Unset, F6(), '[77,253,199|252,402,120]');
        CheckImport(P::FixWindows, E::Unset, E::UTF8, F6(), '[77,65533,65533|65533,65533,120]');
        CheckImport(P::FixNone, E::UTF8, E::Unset, F2(), '[77,252,8364|120]');
        CheckImport(P::FixNone, E::UTF8, E::Unset, F3(), '[77,252,8364|120]');
        CheckImport(P::FixWindows, E::Unset, E::Unset, F2(), '[239,187,191|77,195,188,226]');
        CheckImportError(P::FixNone, E::Windows, F3(), NulError(81));
    end;

    [Test]
    procedure Xml_TextEncodingHasNoEffect()
    begin
        CheckImport(P::XmlNone, E::Unset, E::Unset, XmlBytes('77,195,188,226,130,172'), '[77,252,8364|120]');
        CheckImport(P::XmlNone, E::MSDos, E::Unset, XmlBytes('77,195,188,226,130,172'), '[77,252,8364|120]');
        CheckImport(P::XmlNone, E::Windows, E::Unset, XmlBytes('77,195,188,226,130,172'), '[77,252,8364|120]');
        CheckImport(P::XmlNone, E::Unset, E::Windows, XmlBytes('77,195,188,226,130,172'), '[77,252,8364|120]');
        CheckImportError(P::XmlNone, E::Unset, XmlBytes('77,252,128,129,159'), 'Invalid character in the given encoding. Line 1, position 16.');
        CheckImportError(P::XmlNone, E::Windows, XmlBytes('77,252,128,129,159'), 'Invalid character in the given encoding. Line 1, position 16.');
    end;

    local procedure CheckImport(Port: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone; OnVariable: Option Unset,MSDos,UTF8,UTF16,Windows; InTrigger: Option Unset,MSDos,UTF8,UTF16,Windows; Bytes: Text; Expected: Text)
    begin
        Import(Port, E::Unset, OnVariable, InTrigger, E::Unset, Bytes);
        Assert.AreEqual(Expected, Rows(), StrSubstNo('port %1, variable %2, trigger %3', Port, OnVariable, InTrigger));
    end;

    local procedure CheckBeforeSetSource(Port: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone; Enc: Option Unset,MSDos,UTF8,UTF16,Windows; Bytes: Text; Expected: Text)
    begin
        Import(Port, Enc, E::Unset, E::Unset, E::Unset, Bytes);
        Assert.AreEqual(Expected, Rows(), StrSubstNo('port %1, before SetSource %2', Port, Enc));
    end;

    local procedure CheckPerRecord(Port: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone; Enc: Option Unset,MSDos,UTF8,UTF16,Windows; Bytes: Text; Expected: Text)
    begin
        Import(Port, E::Unset, E::Unset, E::Unset, Enc, Bytes);
        Assert.AreEqual(Expected, Rows(), StrSubstNo('port %1, per record %2', Port, Enc));
    end;

    local procedure CheckImportError(Port: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone; OnVariable: Option Unset,MSDos,UTF8,UTF16,Windows; Bytes: Text; ExpectedError: Text)
    begin
        asserterror Import(Port, E::Unset, OnVariable, E::Unset, E::Unset, Bytes);
        Assert.AreEqual(ExpectedError, GetLastErrorText(), StrSubstNo('port %1, variable %2', Port, OnVariable));
    end;

    local procedure Import(Port: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone; Before: Option Unset,MSDos,UTF8,UTF16,Windows; OnVariable: Option Unset,MSDos,UTF8,UTF16,Windows; InTrigger: Option Unset,MSDos,UTF8,UTF16,Windows; PerRecord: Option Unset,MSDos,UTF8,UTF16,Windows; Bytes: Text)
    var
        Src: Record "ALT Blob" temporary;
        Row: Record "XTE Row";
        VarNone: XmlPort "XTE Var None";
        VarUtf8: XmlPort "XTE Var Utf8";
        VarWindows: XmlPort "XTE Var Windows";
        VarMsDos: XmlPort "XTE Var MsDos";
        VarUtf16: XmlPort "XTE Var Utf16";
        VarInit: XmlPort "XTE Var Init";
        FixNone: XmlPort "XTE Fix None";
        FixWindows: XmlPort "XTE Fix Windows";
        XmlNone: XmlPort "XTE Xml None";
        InS: InStream;
    begin
        Row.DeleteAll();
        WriteBytes(Src, Bytes, InS);
        case Port of
            P::VarNone:
                begin
                    if Before <> E::Unset then
                        VarNone.TextEncoding(Enc(Before));
                    VarNone.SetSource(InS);
                    if OnVariable <> E::Unset then
                        VarNone.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        VarNone.SetInTrigger(Enc(InTrigger));
                    if PerRecord <> E::Unset then
                        VarNone.SetPerRecord(Enc(PerRecord));
                    VarNone.Import();
                end;
            P::VarUtf8:
                begin
                    VarUtf8.SetSource(InS);
                    if OnVariable <> E::Unset then
                        VarUtf8.TextEncoding(Enc(OnVariable));
                    VarUtf8.Import();
                end;
            P::VarWindows:
                begin
                    if Before <> E::Unset then
                        VarWindows.TextEncoding(Enc(Before));
                    VarWindows.SetSource(InS);
                    if OnVariable <> E::Unset then
                        VarWindows.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        VarWindows.SetInTrigger(Enc(InTrigger));
                    if PerRecord <> E::Unset then
                        VarWindows.SetPerRecord(Enc(PerRecord));
                    VarWindows.Import();
                end;
            P::VarMsDos:
                begin
                    VarMsDos.SetSource(InS);
                    if OnVariable <> E::Unset then
                        VarMsDos.TextEncoding(Enc(OnVariable));
                    VarMsDos.Import();
                end;
            P::VarUtf16:
                begin
                    VarUtf16.SetSource(InS);
                    if OnVariable <> E::Unset then
                        VarUtf16.TextEncoding(Enc(OnVariable));
                    VarUtf16.Import();
                end;
            P::VarInit:
                begin
                    VarInit.SetSource(InS);
                    if OnVariable <> E::Unset then
                        VarInit.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        VarInit.SetInTrigger(Enc(InTrigger));
                    VarInit.Import();
                end;
            P::FixNone:
                begin
                    FixNone.SetSource(InS);
                    if OnVariable <> E::Unset then
                        FixNone.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        FixNone.SetInTrigger(Enc(InTrigger));
                    FixNone.Import();
                end;
            P::FixWindows:
                begin
                    FixWindows.SetSource(InS);
                    if OnVariable <> E::Unset then
                        FixWindows.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        FixWindows.SetInTrigger(Enc(InTrigger));
                    FixWindows.Import();
                end;
            P::XmlNone:
                begin
                    XmlNone.SetSource(InS);
                    if OnVariable <> E::Unset then
                        XmlNone.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        XmlNone.SetInTrigger(Enc(InTrigger));
                    XmlNone.Import();
                end;
        end;
    end;

    local procedure CheckUmlaut(WrittenWith: TextEncoding; OnVariable: Option Unset,MSDos,UTF8,UTF16,Windows; InTrigger: Option Unset,MSDos,UTF8,UTF16,Windows; Expected: Text)
    var
        Src: Record "ALT Blob" temporary;
        Row: Record "XTE Row";
        Port: XmlPort "XTE Var None";
        OutS: OutStream;
        InS: InStream;
    begin
        Row.DeleteAll();
        Src.Data.CreateOutStream(OutS, WrittenWith);
        OutS.WriteText('Müller;Größe');
        Src.Data.CreateInStream(InS);
        Port.SetSource(InS);
        if OnVariable <> E::Unset then
            Port.TextEncoding(Enc(OnVariable));
        if InTrigger <> E::Unset then
            Port.SetInTrigger(Enc(InTrigger));
        Port.Import();
        Assert.AreEqual(Expected, Rows(), '');
    end;

    local procedure Plain(): Text
    begin
        exit('[77,252,108,108,101,114|71,114,246,223,101]');
    end;

    local procedure Mojibake(): Text
    begin
        exit('[77,195,188,108,108,101,114|71,114,195,182,195,376,101]');
    end;

    local procedure Enc(Value: Option Unset,MSDos,UTF8,UTF16,Windows): TextEncoding
    begin
        case Value of
            E::MSDos:
                exit(TextEncoding::MSDos);
            E::UTF8:
                exit(TextEncoding::UTF8);
            E::UTF16:
                exit(TextEncoding::UTF16);
        end;
        exit(TextEncoding::Windows);
    end;

    local procedure NulError(Position: Integer): Text
    begin
        exit(StrSubstNo('''.'', hexadecimal value 0x00, is an invalid character. Line 1, position %1.', Position));
    end;

    // UTF-8 "Mü€;x"
    local procedure K1(): Text
    begin
        exit('77,195,188,226,130,172,59,120');
    end;

    // the same after a UTF-8 byte order mark
    local procedure K2(): Text
    begin
        exit('239,187,191,' + K1());
    end;

    // UTF-16 little endian with byte order mark
    local procedure K3(): Text
    begin
        exit('255,254,' + K4());
    end;

    // UTF-16 little endian without
    local procedure K4(): Text
    begin
        exit('77,0,252,0,172,32,59,0,120,0');
    end;

    // UTF-16 big endian with byte order mark
    local procedure K5(): Text
    begin
        exit('254,255,0,77,0,252,32,172,0,59,0,120');
    end;

    local procedure K6(): Text
    begin
        exit('77,252,128,129,159,59,120');
    end;

    // every byte from 128 to 255, then ";x"
    local procedure K7() Bytes: Text
    var
        High: Integer;
    begin
        for High := 128 to 255 do
            Bytes += Format(High, 0, 9) + ',';
        Bytes += '59,120';
    end;

    local procedure F2(): Text
    begin
        exit('239,187,191,77,195,188,226,130,172,120');
    end;

    local procedure F3(): Text
    begin
        exit('255,254,77,0,252,0,172,32,120,0');
    end;

    local procedure F6(): Text
    begin
        exit('77,252,128,129,159,120');
    end;

    // <root><Row><A>...</A><B>x</B></Row></root>
    local procedure XmlBytes(FieldA: Text): Text
    begin
        exit(Ascii('<root><Row><A>') + FieldA + ',' + Ascii('</A><B>') + '120,' + Ascii('</B></Row></root>'));
    end;

    local procedure Ascii(Value: Text) Bytes: Text
    var
        I: Integer;
        C: Char;
        N: Integer;
    begin
        for I := 1 to StrLen(Value) do begin
            C := Value[I];
            N := C;
            Bytes += Format(N, 0, 9) + ',';
        end;
    end;

    local procedure WriteBytes(var Src: Record "ALT Blob" temporary; Bytes: Text; var InS: InStream)
    var
        OutS: OutStream;
        Part: Text;
        N: Integer;
        Value: Byte;
    begin
        Src.Init();
        Src.Code := 'SRC';
        Src.Data.CreateOutStream(OutS);
        foreach Part in Bytes.Split(',') do
            if Part <> '' then begin
                Evaluate(N, Part);
                Value := N;
                OutS.Write(Value);
            end;
        Src.Data.CreateInStream(InS);
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XTE Row";
    begin
        if Row.FindSet() then
            repeat
                Result += '[' + Codes(Row.A) + '|' + Codes(Row.B) + ']';
            until Row.Next() = 0;
    end;

    local procedure Codes(Value: Text) Result: Text
    var
        I: Integer;
        N: Integer;
        C: Char;
    begin
        for I := 1 to StrLen(Value) do begin
            C := Value[I];
            N := C;
            if I > 1 then
                Result += ',';
            Result += Format(N, 0, 9);
        end;
    end;
}
