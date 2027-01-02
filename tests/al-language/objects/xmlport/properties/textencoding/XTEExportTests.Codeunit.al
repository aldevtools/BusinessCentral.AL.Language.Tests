// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-textencoding-method
// Scope: in-scope
// Fixtures used: table 60008 "ALT Blob" (temporary, the destination stream), Assert; table 77306 and ports 77307-77315 (XTEFixtures.al).
// local object: see XTEFixtures.al.
// Probe: written against BC 28.5 (al-runner issue 12402, and 11640): which encoding an XmlPort export writes with.
//   - Format = VariableText and FixedText: the encoding set last (on the variable or in a trigger) decides; with none set, the declared
//     TextEncoding; with neither, MSDos. Unlike an import, a call made per record during the export counts.
//   - UTF8 writes the byte order mark EF BB BF, UTF16 FF FE and little endian, Windows and MSDos none.
//   - A character the code page lacks is written as a best-fit character or '?'.
//   - Format = Xml: TextEncoding(...) has no effect.
// The Windows and MSDos code pages are settings of the server; the expected bytes are those of a server with Windows code page 1252 and the
//   OEM table of the sandbox containers.
// Values: the exported bytes in decimal, each followed by a comma. The data is one row, A = 'é€ß' and B = 'Ω漢░ø'.
// BC versions: 27, 28, 29 (corpus CI)

codeunit 77317 "XTE Export Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        P: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone;
        E: Option Unset,MSDos,UTF8,UTF16,Windows;

    [Test]
    procedure NothingSet_TheDeclaredEncodingDecides_ElseMsDos()
    begin
        CheckExport(P::VarNone, E::Unset, E::Unset, QuotedMsDos());
        CheckExport(P::VarUtf8, E::Unset, E::Unset, QuotedUtf8());
        CheckExport(P::VarWindows, E::Unset, E::Unset, QuotedWindows());
        CheckExport(P::VarMsDos, E::Unset, E::Unset, QuotedMsDos());
        CheckExport(P::VarUtf16, E::Unset, E::Unset, QuotedUtf16());
    end;

    [Test]
    procedure SetOnTheVariable_WinsOverTheDeclared()
    begin
        CheckExport(P::VarNone, E::MSDos, E::Unset, QuotedMsDos());
        CheckExport(P::VarNone, E::UTF8, E::Unset, QuotedUtf8());
        CheckExport(P::VarNone, E::UTF16, E::Unset, QuotedUtf16());
        CheckExport(P::VarNone, E::Windows, E::Unset, QuotedWindows());
        CheckExport(P::VarUtf8, E::MSDos, E::Unset, QuotedMsDos());
        CheckExport(P::VarUtf8, E::Windows, E::Unset, QuotedWindows());
        CheckExport(P::VarWindows, E::MSDos, E::Unset, QuotedMsDos());
        CheckExport(P::VarWindows, E::UTF8, E::Unset, QuotedUtf8());
        CheckExport(P::VarWindows, E::UTF16, E::Unset, QuotedUtf16());
        CheckExport(P::VarMsDos, E::UTF8, E::Unset, QuotedUtf8());
        CheckExport(P::VarUtf16, E::MSDos, E::Unset, QuotedMsDos());
        CheckExport(P::VarUtf16, E::UTF8, E::Unset, QuotedUtf8());
    end;

    [Test]
    procedure SetInOnPreXmlPort_WinsOverTheDeclaredAndTheVariable()
    begin
        CheckExport(P::VarNone, E::Unset, E::MSDos, QuotedMsDos());
        CheckExport(P::VarNone, E::Unset, E::UTF8, QuotedUtf8());
        CheckExport(P::VarNone, E::Unset, E::Windows, QuotedWindows());
        CheckExport(P::VarWindows, E::Unset, E::MSDos, QuotedMsDos());
        CheckExport(P::VarWindows, E::Unset, E::UTF8, QuotedUtf8());
        CheckExport(P::VarNone, E::UTF8, E::Windows, QuotedWindows());
        CheckExport(P::VarNone, E::Windows, E::UTF8, QuotedUtf8());
        CheckExport(P::VarWindows, E::Windows, E::UTF8, QuotedUtf8());
    end;

    [Test]
    procedure SetInOnInitXmlPort_ALaterSetWins()
    begin
        CheckExport(P::VarInit, E::Unset, E::Unset, QuotedUtf8());
        CheckExport(P::VarInit, E::Windows, E::Unset, QuotedWindows());
    end;

    [Test]
    procedure SetBeforeSetDestination_StaysInForce()
    begin
        Assert.AreEqual(QuotedUtf8(), ExportOtherMoment(true, E::UTF8), '');
    end;

    [Test]
    procedure SetPerRecordDuringTheExport_Counts()
    begin
        Assert.AreEqual(QuotedUtf8(), ExportOtherMoment(false, E::UTF8), 'no TextEncoding declared');
        Assert.AreEqual(QuotedUtf8(), ExportWindowsPortPerRecord(E::UTF8), 'WINDOWS declared');
    end;

    [Test]
    procedure FixedText_SameRule()
    begin
        CheckExport(P::FixNone, E::Unset, E::Unset, BareMsDos());
        CheckExport(P::FixNone, E::UTF8, E::Unset, BareUtf8());
        CheckExport(P::FixNone, E::UTF16, E::Unset, BareUtf16());
        CheckExport(P::FixNone, E::Windows, E::Unset, BareWindows());
        CheckExport(P::FixNone, E::Unset, E::UTF8, BareUtf8());
        CheckExport(P::FixWindows, E::Unset, E::Unset, BareWindows());
        CheckExport(P::FixWindows, E::MSDos, E::Unset, BareMsDos());
        CheckExport(P::FixWindows, E::UTF8, E::Unset, BareUtf8());
        CheckExport(P::FixWindows, E::Unset, E::UTF8, BareUtf8());
    end;

    [Test]
    procedure Xml_TextEncodingHasNoEffect()
    begin
        CheckExport(P::XmlNone, E::Unset, E::Unset, XmlUtf16());
        CheckExport(P::XmlNone, E::MSDos, E::Unset, XmlUtf16());
        CheckExport(P::XmlNone, E::UTF8, E::Unset, XmlUtf16());
        CheckExport(P::XmlNone, E::Windows, E::Unset, XmlUtf16());
        CheckExport(P::XmlNone, E::Unset, E::UTF8, XmlUtf16());
    end;

    local procedure CheckExport(Port: Option VarNone,VarUtf8,VarWindows,VarMsDos,VarUtf16,VarInit,FixNone,FixWindows,XmlNone; OnVariable: Option Unset,MSDos,UTF8,UTF16,Windows; InTrigger: Option Unset,MSDos,UTF8,UTF16,Windows; Expected: Text)
    var
        Dest: Record "ALT Blob" temporary;
        VarNone: XmlPort "XTE Var None";
        VarUtf8: XmlPort "XTE Var Utf8";
        VarWindows: XmlPort "XTE Var Windows";
        VarMsDos: XmlPort "XTE Var MsDos";
        VarUtf16: XmlPort "XTE Var Utf16";
        VarInit: XmlPort "XTE Var Init";
        FixNone: XmlPort "XTE Fix None";
        FixWindows: XmlPort "XTE Fix Windows";
        XmlNone: XmlPort "XTE Xml None";
        OutS: OutStream;
    begin
        SeedRow();
        Dest.Data.CreateOutStream(OutS);
        case Port of
            P::VarNone:
                begin
                    VarNone.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        VarNone.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        VarNone.SetInTrigger(Enc(InTrigger));
                    VarNone.Export();
                end;
            P::VarUtf8:
                begin
                    VarUtf8.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        VarUtf8.TextEncoding(Enc(OnVariable));
                    VarUtf8.Export();
                end;
            P::VarWindows:
                begin
                    VarWindows.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        VarWindows.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        VarWindows.SetInTrigger(Enc(InTrigger));
                    VarWindows.Export();
                end;
            P::VarMsDos:
                begin
                    VarMsDos.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        VarMsDos.TextEncoding(Enc(OnVariable));
                    VarMsDos.Export();
                end;
            P::VarUtf16:
                begin
                    VarUtf16.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        VarUtf16.TextEncoding(Enc(OnVariable));
                    VarUtf16.Export();
                end;
            P::VarInit:
                begin
                    VarInit.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        VarInit.TextEncoding(Enc(OnVariable));
                    VarInit.Export();
                end;
            P::FixNone:
                begin
                    FixNone.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        FixNone.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        FixNone.SetInTrigger(Enc(InTrigger));
                    FixNone.Export();
                end;
            P::FixWindows:
                begin
                    FixWindows.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        FixWindows.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        FixWindows.SetInTrigger(Enc(InTrigger));
                    FixWindows.Export();
                end;
            P::XmlNone:
                begin
                    XmlNone.SetDestination(OutS);
                    if OnVariable <> E::Unset then
                        XmlNone.TextEncoding(Enc(OnVariable));
                    if InTrigger <> E::Unset then
                        XmlNone.SetInTrigger(Enc(InTrigger));
                    XmlNone.Export();
                end;
        end;
        Assert.AreEqual(Expected, ReadBytes(Dest), StrSubstNo('port %1, variable %2, trigger %3', Port, OnVariable, InTrigger));
    end;

    // The port without a declared TextEncoding: set before SetDestination, or per record.
    local procedure ExportOtherMoment(BeforeDestination: Boolean; Value: Option Unset,MSDos,UTF8,UTF16,Windows): Text
    var
        Dest: Record "ALT Blob" temporary;
        Port: XmlPort "XTE Var None";
        OutS: OutStream;
    begin
        SeedRow();
        Dest.Data.CreateOutStream(OutS);
        if BeforeDestination then
            Port.TextEncoding(Enc(Value));
        Port.SetDestination(OutS);
        if not BeforeDestination then
            Port.SetPerRecord(Enc(Value));
        Port.Export();
        exit(ReadBytes(Dest));
    end;

    local procedure ExportWindowsPortPerRecord(Value: Option Unset,MSDos,UTF8,UTF16,Windows): Text
    var
        Dest: Record "ALT Blob" temporary;
        Port: XmlPort "XTE Var Windows";
        OutS: OutStream;
    begin
        SeedRow();
        Dest.Data.CreateOutStream(OutS);
        Port.SetDestination(OutS);
        Port.SetPerRecord(Enc(Value));
        Port.Export();
        exit(ReadBytes(Dest));
    end;

    local procedure SeedRow()
    var
        Row: Record "XTE Row";
    begin
        Row.DeleteAll();
        Row.A := 'é€ß';
        Row.B := 'Ω漢░ø';
        Row.Insert();
    end;

    local procedure ReadBytes(var Dest: Record "ALT Blob" temporary) Result: Text
    var
        InS: InStream;
        Value: Byte;
        N: Integer;
    begin
        Dest.Data.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(Value);
            N := Value;
            Result += Format(N, 0, 9) + ',';
        end;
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

    local procedure QuotedMsDos(): Text
    begin
        exit('34,130,177,225,34,59,34,79,63,221,251,34,');
    end;

    local procedure QuotedUtf8(): Text
    begin
        exit('239,187,191,34,195,169,226,130,172,195,159,34,59,34,206,169,230,188,162,226,150,145,195,184,34,');
    end;

    local procedure QuotedUtf16(): Text
    begin
        exit('255,254,34,0,233,0,172,32,223,0,34,0,59,0,34,0,169,3,34,111,145,37,248,0,34,0,');
    end;

    // Ω is written as O and ░ as the byte 166.
    local procedure QuotedWindows(): Text
    begin
        exit('34,233,128,223,34,59,34,79,63,166,248,34,');
    end;

    local procedure BareMsDos(): Text
    begin
        exit('130,177,225,79,63,221,251,');
    end;

    local procedure BareUtf8(): Text
    begin
        exit('239,187,191,195,169,226,130,172,195,159,206,169,230,188,162,226,150,145,195,184,');
    end;

    local procedure BareUtf16(): Text
    begin
        exit('255,254,233,0,172,32,223,0,169,3,34,111,145,37,248,0,');
    end;

    local procedure BareWindows(): Text
    begin
        exit('233,128,223,79,63,166,248,');
    end;

    // UTF-16 little endian with byte order mark: <?xml version="1.0" encoding="UTF-16" standalone="no"?> and the elements root/Row/A, B.
    local procedure XmlUtf16(): Text
    begin
        exit('255,254,60,0,63,0,120,0,109,0,108,0,32,0,118,0,101,0,114,0,115,0,105,0,111,0,110,0,61,0,34,0,49,0,46,0,48,0,34,0,32,0,101,0,110,0,' +
            '99,0,111,0,100,0,105,0,110,0,103,0,61,0,34,0,85,0,84,0,70,0,45,0,49,0,54,0,34,0,32,0,115,0,116,0,97,0,110,0,100,0,97,0,108,0,111,0' +
            ',110,0,101,0,61,0,34,0,110,0,111,0,34,0,63,0,62,0,13,0,10,0,60,0,114,0,111,0,111,0,116,0,62,0,13,0,10,0,32,0,32,0,60,0,82,0,111,0,' +
            '119,0,62,0,13,0,10,0,32,0,32,0,32,0,32,0,60,0,65,0,62,0,233,0,172,32,223,0,60,0,47,0,65,0,62,0,13,0,10,0,32,0,32,0,32,0,32,0,60,0,' +
            '66,0,62,0,169,3,34,111,145,37,248,0,60,0,47,0,66,0,62,0,13,0,10,0,32,0,32,0,60,0,47,0,82,0,111,0,119,0,62,0,13,0,10,0,60,0,47,0,11' +
            '4,0,111,0,111,0,116,0,62,0,');
    end;
}
