// Batch 7 probes: xmlport container text element triggers, MinOccurs / MaxOccurs on import, a refused guarded import, declared Encoding, Xmlport.Run. Observe only.
codeunit 57181 "W7 XmlPort Probes Export"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ContainerTextElement_Export_TriggerOrder()
    var
        Observer: Codeunit "Probe Observer";
        Util: Codeunit "W7 Stream Util";
        TempBlob: Codeunit "Temp Blob";
        XP: XmlPort "W7 XP Container";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        XP.SetDestination(OutS);
        XP.Export();
        Observer.Observe('log', XP.GetLog());
        Observer.Observe('xml', Util.Lines(TempBlob, TextEncoding::UTF16));
        Observer.Expect('log', 'Pre;Cont.BeforePass;Leaf.BeforePass;Post;');
        Observer.Expect('xml', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|  <Cont>|    <Leaf>leafvalue</Leaf>|  </Cont>|</Root>|');
        Observer.Verify();
    end;

    local procedure ExportHead(Id: Integer): Text
    var
        Util: Codeunit "W7 Stream Util";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Id, OutS);
        exit(CopyStr(Util.Hex(TempBlob), 1, 150));
    end;

    [Test]
    procedure XmlPortExport_BytesPerDeclaredEncoding()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 XP Row";
        Accent: Text[1];
    begin
        Accent[1] := 233;
        Row.DeleteAll();
        Row.Id := 1;
        Row.Txt := 'x' + Accent;
        Row.Insert();
        Observer.Observe('xml, Encoding = UTF8', ExportHead(Xmlport::"W7 XP Enc Utf8"));
        Observer.Observe('xml, Encoding = UTF16', ExportHead(Xmlport::"W7 XP Enc Utf16"));
        Observer.Observe('variable text, MSDOS', ExportHead(Xmlport::"W7 XP Enc Vt Msdos"));
        Observer.Observe('variable text, Windows', ExportHead(Xmlport::"W7 XP Enc Vt Windows"));
        Observer.Observe('variable text, UTF8', ExportHead(Xmlport::"W7 XP Enc Vt Utf8"));
        Observer.Observe('variable text, UTF16', ExportHead(Xmlport::"W7 XP Enc Vt Utf16"));
        Observer.Observe('variable text, none declared', ExportHead(Xmlport::"W7 XP Enc Vt None"));
        Observer.Expect('xml, Encoding = UTF8', '3C 3F 78 6D 6C 20 76 65 72 73 69 6F 6E 3D 22 31 2E 30 22 20 65 6E 63 6F 64 69 6E 67 3D 22 55 54 46 2D 38 22 20 73 74 61 6E 64 61 6C 6F 6E 65 3D 22 6E ');
        Observer.Expect('xml, Encoding = UTF16', 'FF FE 3C 00 3F 00 78 00 6D 00 6C 00 20 00 76 00 65 00 72 00 73 00 69 00 6F 00 6E 00 3D 00 22 00 31 00 2E 00 30 00 22 00 20 00 65 00 6E 00 63 00 6F 00 ');
        Observer.Expect('variable text, MSDOS', '22 31 22 2C 22 78 82 22');
        Observer.Expect('variable text, Windows', '22 31 22 2C 22 78 E9 22');
        Observer.Expect('variable text, UTF8', 'EF BB BF 22 31 22 2C 22 78 C3 A9 22');
        Observer.Expect('variable text, UTF16', 'FF FE 22 00 31 00 22 00 2C 00 22 00 78 00 E9 00 22 00');
        Observer.Expect('variable text, none declared', '22 31 22 2C 22 78 82 22');
        Observer.Verify();
    end;
}
