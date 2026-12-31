// Batch 7 probes: xmlport container text element triggers, MinOccurs / MaxOccurs on import, a refused guarded import, declared Encoding, Xmlport.Run. Observe only.
codeunit 68622 "W7 XP Run Import"
{
    trigger OnRun()
    begin
        Xmlport.Run(Xmlport::"W7 XP Occ Rows", false, true);
    end;
}

codeunit 68520 "W7 XmlPort Probes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure XmlSource(Content: Text; var TempBlob: Codeunit "Temp Blob"; var InS: InStream)
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Content);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
    end;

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

    [TryFunction]
    local procedure TryImportContainer(Content: Text; var XP: XmlPort "W7 XP Container")
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        XmlSource(Content, TempBlob, InS);
        XP.SetSource(InS);
        XP.Import();
    end;

    [Test]
    procedure ContainerTextElement_Import_TriggerOrder()
    var
        Observer: Codeunit "Probe Observer";
        XP: XmlPort "W7 XP Container";
        XP2: XmlPort "W7 XP Container";
        XP3: XmlPort "W7 XP Container";
    begin
        Observer.Observe('child only ok', Format(TryImportContainer('<Root><Cont><Leaf>abc</Leaf></Cont></Root>', XP)));
        Observer.ObserveError('child only');
        Observer.Observe('child only log', XP.GetLog());
        Observer.Observe('text in the container ok', Format(TryImportContainer('<Root><Cont>direct<Leaf>abc</Leaf></Cont></Root>', XP2)));
        Observer.ObserveError('text in the container');
        Observer.Observe('text in the container log', XP2.GetLog());
        Observer.Observe('empty container ok', Format(TryImportContainer('<Root><Cont/></Root>', XP3)));
        Observer.ObserveError('empty container');
        Observer.Observe('empty container log', XP3.GetLog());
        Observer.Expect('child only ok', 'Yes');
        Observer.Expect('child only|text', '');
        Observer.Expect('child only|code', '');
        Observer.Expect('child only log', 'Pre;Leaf.AfterAssign=abc;Cont.AfterAssign=;Post;');
        Observer.Expect('text in the container ok', 'Yes');
        Observer.Expect('text in the container|text', '');
        Observer.Expect('text in the container|code', '');
        Observer.Expect('text in the container log', 'Pre;Leaf.AfterAssign=abc;Cont.AfterAssign=direct;Post;');
        Observer.Expect('empty container ok', 'No');
        Observer.Expect('empty container|text', 'Imported XML cannot validate with the schema: The element ''Cont'' has incomplete content. List of possible elements expected: ''Leaf''.');
        Observer.Expect('empty container|code', 'XmlPortInvalidXml');
        Observer.Expect('empty container log', 'Pre;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryImportOccurrence(Content: Text; var XP: XmlPort "W7 XP Occurrence")
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        XmlSource(Content, TempBlob, InS);
        XP.SetSource(InS);
        XP.Import();
    end;

    local procedure ObserveOccurrence(var Observer: Codeunit "Probe Observer"; Name: Text; Content: Text)
    var
        XP: XmlPort "W7 XP Occurrence";
    begin
        Observer.Observe(Name + ' ok', Format(TryImportOccurrence(Content, XP)));
        Observer.ObserveError(Name);
        Observer.Observe(Name + ' log', XP.GetLog());
    end;

    [Test]
    procedure Occurrence_TextElements_MissingAndOptional()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveOccurrence(Observer, 'all present', '<Root><Req>r</Req><Opt>o</Opt><Once>1</Once><Many>a</Many><Many>b</Many></Root>');
        ObserveOccurrence(Observer, 'only required', '<Root><Req>r</Req><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'required missing', '<Root><Opt>o</Opt><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'once-element missing', '<Root><Req>r</Req><Opt>o</Opt></Root>');
        ObserveOccurrence(Observer, 'empty root', '<Root/>');
        Observer.Expect('all present ok', 'Yes');
        Observer.Expect('all present|text', '');
        Observer.Expect('all present|code', '');
        Observer.Expect('all present log', 'Req=r;Opt=o;Once=1;Many=a;Many=b;Post;');
        Observer.Expect('only required ok', 'Yes');
        Observer.Expect('only required|text', '');
        Observer.Expect('only required|code', '');
        Observer.Expect('only required log', 'Req=r;Once=1;Post;');
        Observer.Expect('required missing ok', 'No');
        Observer.Expect('required missing|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Opt''. List of possible elements expected: ''Req''.');
        Observer.Expect('required missing|code', 'XmlPortInvalidXml');
        Observer.Expect('required missing log', '');
        Observer.Expect('once-element missing ok', 'No');
        Observer.Expect('once-element missing|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''Opt, Once''.');
        Observer.Expect('once-element missing|code', 'XmlPortInvalidXml');
        Observer.Expect('once-element missing log', 'Req=r;Opt=o;');
        Observer.Expect('empty root ok', 'No');
        Observer.Expect('empty root|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''Req''.');
        Observer.Expect('empty root|code', 'XmlPortInvalidXml');
        Observer.Expect('empty root log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Occurrence_TextElements_RepeatedAndMisplaced()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveOccurrence(Observer, 'once-element twice', '<Root><Req>r</Req><Once>1</Once><Once>2</Once></Root>');
        ObserveOccurrence(Observer, 'required twice', '<Root><Req>r</Req><Req>s</Req><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'unbounded three times', '<Root><Req>r</Req><Once>1</Once><Many>a</Many><Many>b</Many><Many>c</Many></Root>');
        ObserveOccurrence(Observer, 'order swapped', '<Root><Opt>o</Opt><Req>r</Req><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'unknown element', '<Root><Req>r</Req><Once>1</Once><Extra>x</Extra></Root>');
        ObserveOccurrence(Observer, 'unknown element first', '<Root><Extra>x</Extra><Req>r</Req><Once>1</Once></Root>');
        Observer.Expect('once-element twice ok', 'No');
        Observer.Expect('once-element twice|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Once''. List of possible elements expected: ''Many''.');
        Observer.Expect('once-element twice|code', 'XmlPortInvalidXml');
        Observer.Expect('once-element twice log', 'Req=r;Once=1;');
        Observer.Expect('required twice ok', 'Yes');
        Observer.Expect('required twice|text', '');
        Observer.Expect('required twice|code', '');
        Observer.Expect('required twice log', 'Req=r;Req=s;Once=1;Post;');
        Observer.Expect('unbounded three times ok', 'Yes');
        Observer.Expect('unbounded three times|text', '');
        Observer.Expect('unbounded three times|code', '');
        Observer.Expect('unbounded three times log', 'Req=r;Once=1;Many=a;Many=b;Many=c;Post;');
        Observer.Expect('order swapped ok', 'No');
        Observer.Expect('order swapped|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Opt''. List of possible elements expected: ''Req''.');
        Observer.Expect('order swapped|code', 'XmlPortInvalidXml');
        Observer.Expect('order swapped log', '');
        Observer.Expect('unknown element ok', 'No');
        Observer.Expect('unknown element|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Extra''. List of possible elements expected: ''Many''.');
        Observer.Expect('unknown element|code', 'XmlPortInvalidXml');
        Observer.Expect('unknown element log', 'Req=r;Once=1;');
        Observer.Expect('unknown element first ok', 'No');
        Observer.Expect('unknown element first|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Extra''. List of possible elements expected: ''Req''.');
        Observer.Expect('unknown element first|code', 'XmlPortInvalidXml');
        Observer.Expect('unknown element first log', '');
        Observer.Verify();
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "W7 XP Row";
    begin
        exit(Row.Count());
    end;

    local procedure ImportRows(Id: Integer; Content: Text; var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Row: Record "W7 XP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Imported: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        XmlSource(Content, TempBlob, InS);
        ClearLastError();
        Imported := Xmlport.Import(Id, InS);
        Observer.Observe(Name + ' imported', Format(Imported));
        Observer.ObserveError(Name);
        Commit();
        Observer.Observe(Name + ' rows', Format(RowCount()));
    end;

    [Test]
    procedure Occurrence_TableElement_ZeroOnceAndTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ImportRows(Xmlport::"W7 XP Occ Rows", '<Root/>', Observer, 'optional, no row');
        ImportRows(Xmlport::"W7 XP Occ Rows", '<Root><T><Id>1</Id><Txt>a</Txt></T></Root>', Observer, 'optional, one row');
        ImportRows(Xmlport::"W7 XP Occ Rows", '<Root><T><Id>1</Id><Txt>a</Txt></T><T><Id>2</Id><Txt>b</Txt></T></Root>', Observer, 'optional, two rows');
        ImportRows(Xmlport::"W7 XP Rows", '<Root/>', Observer, 'default, no row');
        ImportRows(Xmlport::"W7 XP Rows", '<Root><T><Id>1</Id><Txt>a</Txt></T><T><Id>2</Id><Txt>b</Txt></T></Root>', Observer, 'default, two rows');
        Observer.Expect('optional, no row imported', 'Yes');
        Observer.Expect('optional, no row|text', '');
        Observer.Expect('optional, no row|code', '');
        Observer.Expect('optional, no row rows', '0');
        Observer.Expect('optional, one row imported', 'Yes');
        Observer.Expect('optional, one row|text', '');
        Observer.Expect('optional, one row|code', '');
        Observer.Expect('optional, one row rows', '1');
        Observer.Expect('optional, two rows imported', 'No');
        Observer.Expect('optional, two rows|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''T''.');
        Observer.Expect('optional, two rows|code', 'XmlPortInvalidXml');
        Observer.Expect('optional, two rows rows', '0');
        Observer.Expect('default, no row imported', 'No');
        Observer.Expect('default, no row|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''T''.');
        Observer.Expect('default, no row|code', 'XmlPortInvalidXml');
        Observer.Expect('default, no row rows', '0');
        Observer.Expect('default, two rows imported', 'Yes');
        Observer.Expect('default, two rows|text', '');
        Observer.Expect('default, two rows|code', '');
        Observer.Expect('default, two rows rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GuardedStaticImport_RefusedBecauseAWriteIsPending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 XP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Imported: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        Row.Id := 100;
        Row.Insert();
        XmlSource('<Root><T><Id>1</Id><Txt>a</Txt></T></Root>', TempBlob, InS);
        ClearLastError();
        Imported := Xmlport.Import(Xmlport::"W7 XP Rows", InS);
        Observer.Observe('imported', Format(Imported));
        Observer.ObserveError('refused import');
        Observer.Observe('rows while the write is pending', Format(RowCount()));
        Observer.Observe('pending row still there', Format(Row.Get(100)));

        Commit();
        Clear(TempBlob);
        XmlSource('<Root><T><Id>1</Id><Txt>a</Txt></T></Root>', TempBlob, InS);
        Imported := Xmlport.Import(Xmlport::"W7 XP Rows", InS);
        Observer.Observe('imported after commit', Format(Imported));
        Observer.ObserveError('import after commit');
        Commit();
        Observer.Observe('rows after the second import', Format(RowCount()));
        Observer.Expect('imported', 'No');
        Observer.Expect('refused import|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('refused import|code', 'DB:Ok');
        Observer.Expect('rows while the write is pending', '1');
        Observer.Expect('pending row still there', 'Yes');
        Observer.Expect('imported after commit', 'Yes');
        Observer.Expect('import after commit|text', '');
        Observer.Expect('import after commit|code', '');
        Observer.Expect('rows after the second import', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GuardedStaticImport_BadDocumentWhileAWriteIsPending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 XP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Imported: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        Row.Id := 100;
        Row.Insert();
        XmlSource('<Root><Unknown/></Root>', TempBlob, InS);
        ClearLastError();
        Imported := Xmlport.Import(Xmlport::"W7 XP Rows", InS);
        Observer.Observe('imported', Format(Imported));
        Observer.ObserveError('refused import of a bad document');
        Observer.Expect('imported', 'No');
        Observer.Expect('refused import of a bad document|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('refused import of a bad document|code', 'DB:Ok');
        Observer.Verify();
    end;

    local procedure MetaEncoding(Id: Integer): Text
    var
        Meta: Record "XmlPort Metadata";
    begin
        if not Meta.Get(Id) then
            exit('no row');
        exit(Format(Meta.Encoding) + ' (' + Format(Meta.Encoding, 0, 9) + ') format=' + Format(Meta.Format));
    end;

    [Test]
    procedure XmlPortMetadata_DeclaredEncoding()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('xml, Encoding = UTF8', MetaEncoding(Xmlport::"W7 XP Enc Utf8"));
        Observer.Observe('xml, Encoding = UTF16', MetaEncoding(Xmlport::"W7 XP Enc Utf16"));
        Observer.Observe('variable text, TextEncoding = MSDOS', MetaEncoding(Xmlport::"W7 XP Enc Vt Msdos"));
        Observer.Observe('variable text, TextEncoding = Windows', MetaEncoding(Xmlport::"W7 XP Enc Vt Windows"));
        Observer.Observe('variable text, TextEncoding = UTF8', MetaEncoding(Xmlport::"W7 XP Enc Vt Utf8"));
        Observer.Observe('variable text, TextEncoding = UTF16', MetaEncoding(Xmlport::"W7 XP Enc Vt Utf16"));
        Observer.Observe('variable text, none declared', MetaEncoding(Xmlport::"W7 XP Enc Vt None"));
        Observer.Observe('xml, none declared', MetaEncoding(Xmlport::"W7 XP Rows"));
        Observer.Expect('xml, Encoding = UTF8', 'UTF8 (0) format=Xml');
        Observer.Expect('xml, Encoding = UTF16', 'UTF16 (1) format=Xml');
        Observer.Expect('variable text, TextEncoding = MSDOS', 'UTF16 (1) format=VariableText');
        Observer.Expect('variable text, TextEncoding = Windows', 'UTF16 (1) format=VariableText');
        Observer.Expect('variable text, TextEncoding = UTF8', 'UTF16 (1) format=VariableText');
        Observer.Expect('variable text, TextEncoding = UTF16', 'UTF16 (1) format=VariableText');
        Observer.Expect('variable text, none declared', 'UTF16 (1) format=VariableText');
        Observer.Expect('xml, none declared', 'UTF16 (1) format=Xml');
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

    [TryFunction]
    local procedure TryRunExport()
    begin
        Xmlport.Run(Xmlport::"W7 XP Export", false, false);
    end;

    [TryFunction]
    local procedure TryRunExportWithRecord(var Row: Record "W7 XP Row")
    begin
        Xmlport.Run(Xmlport::"W7 XP Export", false, false, Row);
    end;

    [Test]
    procedure XmlportRun_ImportWithoutASource()
    var
        Observer: Codeunit "Probe Observer";
        RunOk: Boolean;
    begin
        Commit();
        RunOk := Codeunit.Run(Codeunit::"W7 XP Run Import");
        // Windows: ok=No, NotSupportedFileDialogProvider (batch XP); fixed on Linux by bc-linux #141
        Observer.Observe('run import ok', Format(RunOk));
        Observer.ObserveError('run import');
        Observer.Expect('run import ok', 'No');
        Observer.Expect('run import|text', 'The operation cannot complete because it uses a feature that is not supported (AL File function.)');
        Observer.Expect('run import|code', 'NotSupportedFileDialogProvider:NotSupportedFileDialogProvider');
        Observer.Verify();
    end;

    // XmlPortExport_NonCp437Chars_*: the bytes a VariableText export writes for one Text field value 'x' followed by a character
    // that code page 437 lacks or that only a best fit maps (subscript and superscript digits, euro, typographic quote and dash,
    // Greek, Cyrillic, Japanese, registered, copyright, trade mark, OE ligature, a character outside the basic plane), per
    // declared TextEncoding: none, MSDOS, Windows, UTF8. One row per export (Id 1), default separators and delimiters.
    // XmlPortExport_BytesPerDeclaredEncoding above pins the same ports for a character code page 437 has (e acute).
    // Measured on BC 27.5, 28.5 and 29.0, identical on all three. No TextEncoding and MSDOS write the same bytes, and they are
    // not one code page 437 best fit: subscripts and Greek map to ASCII (32, 30, 61) but U+00B9 writes D8, euro B1, U+2019 C2,
    // en dash C6, registered D3, copyright D1, trade mark C9, OE BC. Cyrillic, Hiragana and each surrogate write 3F.
    // Not measured: FixedText ports, TextEncoding = UTF16, and field types other than Text (Code, BigText, a Blob through a
    // stream); the import direction (the export table is not one to one, so import cannot be read from it); the five code
    // points code page 1252 leaves undefined (U+0081, U+008D, U+008F, U+0090, U+009D).
    local procedure ExportOneChar(PortId: Integer; First: Integer; Second: Integer): Text
    var
        Row: Record "W7 XP Row";
        A: Text[1];
        B: Text[1];
    begin
        A[1] := First;
        Row.DeleteAll();
        Row.Id := 1;
        if Second = 0 then
            Row.Txt := 'x' + A
        else begin
            B[1] := Second;
            Row.Txt := 'x' + A + B;
        end;
        Row.Insert();
        exit(ExportHead(PortId));
    end;

    local procedure ObserveNonCp437Chars(var Observer: Codeunit "Probe Observer"; PortId: Integer)
    begin
        Observer.Observe('U+2082 subscript two', ExportOneChar(PortId, 8322, 0));
        Observer.Observe('U+2080 subscript zero', ExportOneChar(PortId, 8320, 0));
        Observer.Observe('U+00B2 superscript two', ExportOneChar(PortId, 178, 0));
        Observer.Observe('U+00B9 superscript one', ExportOneChar(PortId, 185, 0));
        Observer.Observe('U+20AC euro sign', ExportOneChar(PortId, 8364, 0));
        Observer.Observe('U+2019 right single quotation mark', ExportOneChar(PortId, 8217, 0));
        Observer.Observe('U+2013 en dash', ExportOneChar(PortId, 8211, 0));
        Observer.Observe('U+03B1 greek small alpha', ExportOneChar(PortId, 945, 0));
        Observer.Observe('U+0410 cyrillic capital A', ExportOneChar(PortId, 1040, 0));
        Observer.Observe('U+3042 hiragana A', ExportOneChar(PortId, 12354, 0));
        Observer.Observe('U+00AE registered sign', ExportOneChar(PortId, 174, 0));
        Observer.Observe('U+00A9 copyright sign', ExportOneChar(PortId, 169, 0));
        Observer.Observe('U+2122 trade mark sign', ExportOneChar(PortId, 8482, 0));
        Observer.Observe('U+0152 latin capital OE', ExportOneChar(PortId, 338, 0));
        Observer.Observe('U+1F600 outside the basic plane', ExportOneChar(PortId, 55357, 56832));
    end;

    [Test]
    procedure XmlPortExport_NonCp437Chars_NoTextEncoding()
    // CLAIM: a VariableText export with no TextEncoding (the default) writes these bytes for each character.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveNonCp437Chars(Observer, Xmlport::"W7 XP Enc Vt None");
        Observer.Expect('U+2082 subscript two', '22 31 22 2C 22 78 32 22');
        Observer.Expect('U+2080 subscript zero', '22 31 22 2C 22 78 30 22');
        Observer.Expect('U+00B2 superscript two', '22 31 22 2C 22 78 FD 22');
        Observer.Expect('U+00B9 superscript one', '22 31 22 2C 22 78 D8 22');
        Observer.Expect('U+20AC euro sign', '22 31 22 2C 22 78 B1 22');
        Observer.Expect('U+2019 right single quotation mark', '22 31 22 2C 22 78 C2 22');
        Observer.Expect('U+2013 en dash', '22 31 22 2C 22 78 C6 22');
        Observer.Expect('U+03B1 greek small alpha', '22 31 22 2C 22 78 61 22');
        Observer.Expect('U+0410 cyrillic capital A', '22 31 22 2C 22 78 3F 22');
        Observer.Expect('U+3042 hiragana A', '22 31 22 2C 22 78 3F 22');
        Observer.Expect('U+00AE registered sign', '22 31 22 2C 22 78 D3 22');
        Observer.Expect('U+00A9 copyright sign', '22 31 22 2C 22 78 D1 22');
        Observer.Expect('U+2122 trade mark sign', '22 31 22 2C 22 78 C9 22');
        Observer.Expect('U+0152 latin capital OE', '22 31 22 2C 22 78 BC 22');
        Observer.Expect('U+1F600 outside the basic plane', '22 31 22 2C 22 78 3F 3F 22');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExport_NonCp437Chars_Msdos()
    // CLAIM: a VariableText export with TextEncoding = MSDOS writes these bytes for each character.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveNonCp437Chars(Observer, Xmlport::"W7 XP Enc Vt Msdos");
        Observer.Expect('U+2082 subscript two', '22 31 22 2C 22 78 32 22');
        Observer.Expect('U+2080 subscript zero', '22 31 22 2C 22 78 30 22');
        Observer.Expect('U+00B2 superscript two', '22 31 22 2C 22 78 FD 22');
        Observer.Expect('U+00B9 superscript one', '22 31 22 2C 22 78 D8 22');
        Observer.Expect('U+20AC euro sign', '22 31 22 2C 22 78 B1 22');
        Observer.Expect('U+2019 right single quotation mark', '22 31 22 2C 22 78 C2 22');
        Observer.Expect('U+2013 en dash', '22 31 22 2C 22 78 C6 22');
        Observer.Expect('U+03B1 greek small alpha', '22 31 22 2C 22 78 61 22');
        Observer.Expect('U+0410 cyrillic capital A', '22 31 22 2C 22 78 3F 22');
        Observer.Expect('U+3042 hiragana A', '22 31 22 2C 22 78 3F 22');
        Observer.Expect('U+00AE registered sign', '22 31 22 2C 22 78 D3 22');
        Observer.Expect('U+00A9 copyright sign', '22 31 22 2C 22 78 D1 22');
        Observer.Expect('U+2122 trade mark sign', '22 31 22 2C 22 78 C9 22');
        Observer.Expect('U+0152 latin capital OE', '22 31 22 2C 22 78 BC 22');
        Observer.Expect('U+1F600 outside the basic plane', '22 31 22 2C 22 78 3F 3F 22');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExport_NonCp437Chars_Windows()
    // CLAIM: a VariableText export with TextEncoding = Windows writes these bytes for each character.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveNonCp437Chars(Observer, Xmlport::"W7 XP Enc Vt Windows");
        Observer.Expect('U+2082 subscript two', '22 31 22 2C 22 78 32 22');
        Observer.Expect('U+2080 subscript zero', '22 31 22 2C 22 78 30 22');
        Observer.Expect('U+00B2 superscript two', '22 31 22 2C 22 78 B2 22');
        Observer.Expect('U+00B9 superscript one', '22 31 22 2C 22 78 B9 22');
        Observer.Expect('U+20AC euro sign', '22 31 22 2C 22 78 80 22');
        Observer.Expect('U+2019 right single quotation mark', '22 31 22 2C 22 78 92 22');
        Observer.Expect('U+2013 en dash', '22 31 22 2C 22 78 96 22');
        Observer.Expect('U+03B1 greek small alpha', '22 31 22 2C 22 78 61 22');
        Observer.Expect('U+0410 cyrillic capital A', '22 31 22 2C 22 78 3F 22');
        Observer.Expect('U+3042 hiragana A', '22 31 22 2C 22 78 3F 22');
        Observer.Expect('U+00AE registered sign', '22 31 22 2C 22 78 AE 22');
        Observer.Expect('U+00A9 copyright sign', '22 31 22 2C 22 78 A9 22');
        Observer.Expect('U+2122 trade mark sign', '22 31 22 2C 22 78 99 22');
        Observer.Expect('U+0152 latin capital OE', '22 31 22 2C 22 78 8C 22');
        Observer.Expect('U+1F600 outside the basic plane', '22 31 22 2C 22 78 3F 3F 22');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExport_NonCp437Chars_Utf8()
    // CLAIM: a VariableText export with TextEncoding = UTF8 writes these bytes for each character.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveNonCp437Chars(Observer, Xmlport::"W7 XP Enc Vt Utf8");
        Observer.Expect('U+2082 subscript two', 'EF BB BF 22 31 22 2C 22 78 E2 82 82 22');
        Observer.Expect('U+2080 subscript zero', 'EF BB BF 22 31 22 2C 22 78 E2 82 80 22');
        Observer.Expect('U+00B2 superscript two', 'EF BB BF 22 31 22 2C 22 78 C2 B2 22');
        Observer.Expect('U+00B9 superscript one', 'EF BB BF 22 31 22 2C 22 78 C2 B9 22');
        Observer.Expect('U+20AC euro sign', 'EF BB BF 22 31 22 2C 22 78 E2 82 AC 22');
        Observer.Expect('U+2019 right single quotation mark', 'EF BB BF 22 31 22 2C 22 78 E2 80 99 22');
        Observer.Expect('U+2013 en dash', 'EF BB BF 22 31 22 2C 22 78 E2 80 93 22');
        Observer.Expect('U+03B1 greek small alpha', 'EF BB BF 22 31 22 2C 22 78 CE B1 22');
        Observer.Expect('U+0410 cyrillic capital A', 'EF BB BF 22 31 22 2C 22 78 D0 90 22');
        Observer.Expect('U+3042 hiragana A', 'EF BB BF 22 31 22 2C 22 78 E3 81 82 22');
        Observer.Expect('U+00AE registered sign', 'EF BB BF 22 31 22 2C 22 78 C2 AE 22');
        Observer.Expect('U+00A9 copyright sign', 'EF BB BF 22 31 22 2C 22 78 C2 A9 22');
        Observer.Expect('U+2122 trade mark sign', 'EF BB BF 22 31 22 2C 22 78 E2 84 A2 22');
        Observer.Expect('U+0152 latin capital OE', 'EF BB BF 22 31 22 2C 22 78 C5 92 22');
        Observer.Expect('U+1F600 outside the basic plane', 'EF BB BF 22 31 22 2C 22 78 F0 9F 98 80 22');
        Observer.Verify();
    end;

    // XmlPortExport_CodePageSweep_*: the bytes a VariableText export writes for one Text field value 'x' followed by 16
    // characters (the last observation 14), for every character code page 1252 has above 7F: U+00A0 to U+00FF and the 27
    // characters at 80 to 9F, then U+2591, U+03A3 and U+2248 (code page 437 has them, 1252 lacks them). Per declared
    // TextEncoding: none and MSDOS, the two that XmlPortExport_NonCp437Chars_* found to follow no named code page.
    // Each observation key names its first two and last code point and the count; the characters run in this order:
    // A0..FF ascending, then 80 82 83 84 85 86 87 88 89 8A 8B 8C 8E 91 92 93 94 95 96 97 98 99 9A 9B 9C 9E 9F as 1252
    // maps them, then U+2591, U+03A3, U+2248.
    // Measured on BC 27.5, 28.5 and 29.0: the same bytes on all three versions and for both ports (none and MSDOS).
    // Not code page 437 alone: 437 characters keep their 437 byte, and the 1252 characters 437 lacks write bytes that 437 gives
    // to characters 1252 lacks (U+00F0 writes F7, which is U+2248 in 437, while U+2248 itself writes C8; U+00A6 writes DD,
    // which is U+258C in 437; also U+00A4 -> 0F, U+20AC -> B1). The three 437-only characters do not keep
    // their 437 byte: U+2591 -> DD (not B0), U+03A3 -> 53 (S), U+2248 -> C8 (not F7).
    // One rule gives every byte of this sweep, of XmlPortExport_Cp437OnlySweep_* and of XmlPortExport_NonCp437Chars_* (none and MSDOS):
    // first the best fit to code page 1252 (Microsoft's table bestfit1252.txt; U+2591 -> U+00A6, U+03A3 -> S, U+2248 -> U+02DC), then the
    // byte that this sweep shows for that 1252 character (U+00A6 -> DD, U+02DC -> C8). An ASCII best fit writes its own ASCII byte
    // (S -> 53). A character without a best fit writes 3F.
    local procedure ExportChars(PortId: Integer; Points: List of [Integer]): Text
    var
        Row: Record "W7 XP Row";
        C: Text[1];
        S: Text;
        P: Integer;
    begin
        S := 'x';
        foreach P in Points do begin
            C[1] := P;
            S += C;
        end;
        Row.DeleteAll();
        Row.Id := 1;
        Row.Txt := CopyStr(S, 1, MaxStrLen(Row.Txt));
        Row.Insert();
        exit(ExportHead(PortId));
    end;

    local procedure ObserveCodePageSweep(var Observer: Codeunit "Probe Observer"; PortId: Integer)
    var
        Points: List of [Integer];
    begin
        Clear(Points);
        Points.Add(160); Points.Add(161); Points.Add(162); Points.Add(163); Points.Add(164); Points.Add(165); Points.Add(166); Points.Add(167);
        Points.Add(168); Points.Add(169); Points.Add(170); Points.Add(171); Points.Add(172); Points.Add(173); Points.Add(174); Points.Add(175);
        Observer.Observe('U+00A0 U+00A1 ... U+00AF (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(176); Points.Add(177); Points.Add(178); Points.Add(179); Points.Add(180); Points.Add(181); Points.Add(182); Points.Add(183);
        Points.Add(184); Points.Add(185); Points.Add(186); Points.Add(187); Points.Add(188); Points.Add(189); Points.Add(190); Points.Add(191);
        Observer.Observe('U+00B0 U+00B1 ... U+00BF (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(192); Points.Add(193); Points.Add(194); Points.Add(195); Points.Add(196); Points.Add(197); Points.Add(198); Points.Add(199);
        Points.Add(200); Points.Add(201); Points.Add(202); Points.Add(203); Points.Add(204); Points.Add(205); Points.Add(206); Points.Add(207);
        Observer.Observe('U+00C0 U+00C1 ... U+00CF (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(208); Points.Add(209); Points.Add(210); Points.Add(211); Points.Add(212); Points.Add(213); Points.Add(214); Points.Add(215);
        Points.Add(216); Points.Add(217); Points.Add(218); Points.Add(219); Points.Add(220); Points.Add(221); Points.Add(222); Points.Add(223);
        Observer.Observe('U+00D0 U+00D1 ... U+00DF (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(224); Points.Add(225); Points.Add(226); Points.Add(227); Points.Add(228); Points.Add(229); Points.Add(230); Points.Add(231);
        Points.Add(232); Points.Add(233); Points.Add(234); Points.Add(235); Points.Add(236); Points.Add(237); Points.Add(238); Points.Add(239);
        Observer.Observe('U+00E0 U+00E1 ... U+00EF (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(240); Points.Add(241); Points.Add(242); Points.Add(243); Points.Add(244); Points.Add(245); Points.Add(246); Points.Add(247);
        Points.Add(248); Points.Add(249); Points.Add(250); Points.Add(251); Points.Add(252); Points.Add(253); Points.Add(254); Points.Add(255);
        Observer.Observe('U+00F0 U+00F1 ... U+00FF (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(8364); Points.Add(8218); Points.Add(402); Points.Add(8222); Points.Add(8230); Points.Add(8224); Points.Add(8225); Points.Add(710);
        Points.Add(8240); Points.Add(352); Points.Add(8249); Points.Add(338); Points.Add(381); Points.Add(8216); Points.Add(8217); Points.Add(8220);
        Observer.Observe('U+20AC U+201A ... U+201C (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(8221); Points.Add(8226); Points.Add(8211); Points.Add(8212); Points.Add(732); Points.Add(8482); Points.Add(353); Points.Add(8250);
        Points.Add(339); Points.Add(382); Points.Add(376); Points.Add(9617); Points.Add(931); Points.Add(8776);
        Observer.Observe('U+201D U+2022 ... U+2248 (14)', ExportChars(PortId, Points));
    end;

    [Test]
    procedure XmlPortExport_CodePageSweep_NoTextEncoding()
    // CLAIM: a VariableText export with no TextEncoding (the default) writes these bytes for every code page 1252 character above 7F.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCodePageSweep(Observer, Xmlport::"W7 XP Enc Vt None");
        Observer.Expect('U+00A0 U+00A1 ... U+00AF (16)', '22 31 22 2C 22 78 FF AD 9B 9C 0F 9D DD 15 D0 D1 A6 AE AA D2 D3 D4 22');
        Observer.Expect('U+00B0 U+00B1 ... U+00BF (16)', '22 31 22 2C 22 78 F8 F1 FD D5 D6 E6 14 FA D7 D8 A7 AF AC AB D9 A8 22');
        Observer.Expect('U+00C0 U+00C1 ... U+00CF (16)', '22 31 22 2C 22 78 DA DB DC DE 8E 8F 92 80 DF 90 E0 E2 E3 E4 E5 E7 22');
        Observer.Expect('U+00D0 U+00D1 ... U+00DF (16)', '22 31 22 2C 22 78 E8 A5 E9 EA EB EC 99 ED EE EF F0 F2 9A F3 F4 E1 22');
        Observer.Expect('U+00E0 U+00E1 ... U+00EF (16)', '22 31 22 2C 22 78 85 A0 83 F5 84 86 91 87 8A 82 88 89 8D A1 8C 8B 22');
        Observer.Expect('U+00F0 U+00F1 ... U+00FF (16)', '22 31 22 2C 22 78 F7 A4 95 A2 93 F9 94 F6 FB 97 A3 96 81 FC FE 98 22');
        Observer.Expect('U+20AC U+201A ... U+201C (16)', '22 31 22 2C 22 78 B1 B3 9F B4 B5 B6 B7 B8 B9 BA BB BC BE C1 C2 C3 22');
        Observer.Expect('U+201D U+2022 ... U+2248 (14)', '22 31 22 2C 22 78 C4 C5 C6 C7 C8 C9 CA CB CC CE CF DD 53 C8 22');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExport_CodePageSweep_Msdos()
    // CLAIM: a VariableText export with TextEncoding = MSDOS writes these bytes for every code page 1252 character above 7F.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCodePageSweep(Observer, Xmlport::"W7 XP Enc Vt Msdos");
        Observer.Expect('U+00A0 U+00A1 ... U+00AF (16)', '22 31 22 2C 22 78 FF AD 9B 9C 0F 9D DD 15 D0 D1 A6 AE AA D2 D3 D4 22');
        Observer.Expect('U+00B0 U+00B1 ... U+00BF (16)', '22 31 22 2C 22 78 F8 F1 FD D5 D6 E6 14 FA D7 D8 A7 AF AC AB D9 A8 22');
        Observer.Expect('U+00C0 U+00C1 ... U+00CF (16)', '22 31 22 2C 22 78 DA DB DC DE 8E 8F 92 80 DF 90 E0 E2 E3 E4 E5 E7 22');
        Observer.Expect('U+00D0 U+00D1 ... U+00DF (16)', '22 31 22 2C 22 78 E8 A5 E9 EA EB EC 99 ED EE EF F0 F2 9A F3 F4 E1 22');
        Observer.Expect('U+00E0 U+00E1 ... U+00EF (16)', '22 31 22 2C 22 78 85 A0 83 F5 84 86 91 87 8A 82 88 89 8D A1 8C 8B 22');
        Observer.Expect('U+00F0 U+00F1 ... U+00FF (16)', '22 31 22 2C 22 78 F7 A4 95 A2 93 F9 94 F6 FB 97 A3 96 81 FC FE 98 22');
        Observer.Expect('U+20AC U+201A ... U+201C (16)', '22 31 22 2C 22 78 B1 B3 9F B4 B5 B6 B7 B8 B9 BA BB BC BE C1 C2 C3 22');
        Observer.Expect('U+201D U+2022 ... U+2248 (14)', '22 31 22 2C 22 78 C4 C5 C6 C7 C8 C9 CA CB CC CE CF DD 53 C8 22');
        Observer.Verify();
    end;

    // XmlPortExport_Cp437OnlySweep_*: the same export as XmlPortExport_CodePageSweep_* (ExportChars) for every character
    // code page 437 has at 80 to FF that code page 1252 lacks (74: U+20A7, U+2310, the shades, the box drawing and block
    // characters, Greek, the math signs, U+207F, U+25A0), 16 per observation (the last 10), in 437 byte order:
    // 9E A9 B0 B1 B2 B3 B4 B5 B6 B7 B8 B9 BA BB BC BD BE BF C0 C1 C2 C3 C4 C5 C6 C7 C8 C9 CA CB CC CD CE CF D0 D1 D2 D3
    // D4 D5 D6 D7 D8 D9 DA DB DC DD DE DF E0 E2 E3 E4 E5 E7 E8 E9 EA EB EC ED EE EF F0 F2 F3 F4 F5 F7 F9 FB FC FE
    // U+2591, U+03A3 and U+2248 repeat the three of XmlPortExport_CodePageSweep_*.
    // Measured on BC 27.5, 28.5 and 29.0: no TextEncoding and MSDOS write the same bytes, and only U+258C keeps its code
    // page 437 byte (DD); the other 73 get a single-byte replacement (box drawing mostly to 2B or 2D, shades and blocks
    // mostly to DD, Greek letters and math signs to ASCII letters or signs, U+2248 to C8 as in the 2033 sweep, U+2219 to
    // FA). Exceptions to that rule of thumb: nine box drawing characters write DD (U+2502, U+2524, U+2551, U+255E to
    // U+2563), two blocks do not write DD (U+2584 writes 5F, U+2580 writes D4), U+20A7 writes 50 and U+2310 writes AA.
    local procedure ObserveCp437OnlySweep(var Observer: Codeunit "Probe Observer"; PortId: Integer)
    var
        Points: List of [Integer];
    begin
        Clear(Points);
        Points.Add(8359); Points.Add(8976); Points.Add(9617); Points.Add(9618); Points.Add(9619); Points.Add(9474); Points.Add(9508); Points.Add(9569);
        Points.Add(9570); Points.Add(9558); Points.Add(9557); Points.Add(9571); Points.Add(9553); Points.Add(9559); Points.Add(9565); Points.Add(9564);
        Observer.Observe('U+20A7 U+2310 ... U+255C (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(9563); Points.Add(9488); Points.Add(9492); Points.Add(9524); Points.Add(9516); Points.Add(9500); Points.Add(9472); Points.Add(9532);
        Points.Add(9566); Points.Add(9567); Points.Add(9562); Points.Add(9556); Points.Add(9577); Points.Add(9574); Points.Add(9568); Points.Add(9552);
        Observer.Observe('U+255B U+2510 ... U+2550 (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(9580); Points.Add(9575); Points.Add(9576); Points.Add(9572); Points.Add(9573); Points.Add(9561); Points.Add(9560); Points.Add(9554);
        Points.Add(9555); Points.Add(9579); Points.Add(9578); Points.Add(9496); Points.Add(9484); Points.Add(9608); Points.Add(9604); Points.Add(9612);
        Observer.Observe('U+256C U+2567 ... U+258C (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(9616); Points.Add(9600); Points.Add(945); Points.Add(915); Points.Add(960); Points.Add(931); Points.Add(963); Points.Add(964);
        Points.Add(934); Points.Add(920); Points.Add(937); Points.Add(948); Points.Add(8734); Points.Add(966); Points.Add(949); Points.Add(8745);
        Observer.Observe('U+2590 U+2580 ... U+2229 (16)', ExportChars(PortId, Points));
        Clear(Points);
        Points.Add(8801); Points.Add(8805); Points.Add(8804); Points.Add(8992); Points.Add(8993); Points.Add(8776); Points.Add(8729); Points.Add(8730);
        Points.Add(8319); Points.Add(9632);
        Observer.Observe('U+2261 U+2265 ... U+25A0 (10)', ExportChars(PortId, Points));
    end;

    [Test]
    procedure XmlPortExport_Cp437OnlySweep_NoTextEncoding()
    // CLAIM: a VariableText export with no TextEncoding (the default) writes these bytes for every code page 437 character above 7F that 1252 lacks.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCp437OnlySweep(Observer, Xmlport::"W7 XP Enc Vt None");
        Observer.Expect('U+20A7 U+2310 ... U+255C (16)', '22 31 22 2C 22 78 50 AA DD DD DD DD DD DD DD 2B 2B DD DD 2B 2B 2B 22');
        Observer.Expect('U+255B U+2510 ... U+2550 (16)', '22 31 22 2C 22 78 2B 2B 2B 2D 2D 2B 2D 2B DD DD 2B 2B 2D 2D DD 2D 22');
        Observer.Expect('U+256C U+2567 ... U+258C (16)', '22 31 22 2C 22 78 2B 2D 2D 2D 2D 2B 2B 2B 2B 2B 2B 2B 2B DD 5F DD 22');
        Observer.Expect('U+2590 U+2580 ... U+2229 (16)', '22 31 22 2C 22 78 DD D4 61 47 70 53 73 74 46 54 4F 64 38 66 65 6E 22');
        Observer.Expect('U+2261 U+2265 ... U+25A0 (10)', '22 31 22 2C 22 78 3D 3D 3D 28 29 C8 FA 76 6E DD 22');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExport_Cp437OnlySweep_Msdos()
    // CLAIM: a VariableText export with TextEncoding = MSDOS writes these bytes for every code page 437 character above 7F that 1252 lacks.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCp437OnlySweep(Observer, Xmlport::"W7 XP Enc Vt Msdos");
        Observer.Expect('U+20A7 U+2310 ... U+255C (16)', '22 31 22 2C 22 78 50 AA DD DD DD DD DD DD DD 2B 2B DD DD 2B 2B 2B 22');
        Observer.Expect('U+255B U+2510 ... U+2550 (16)', '22 31 22 2C 22 78 2B 2B 2B 2D 2D 2B 2D 2B DD DD 2B 2B 2D 2D DD 2D 22');
        Observer.Expect('U+256C U+2567 ... U+258C (16)', '22 31 22 2C 22 78 2B 2D 2D 2D 2D 2B 2B 2B 2B 2B 2B 2B 2B DD 5F DD 22');
        Observer.Expect('U+2590 U+2580 ... U+2229 (16)', '22 31 22 2C 22 78 DD D4 61 47 70 53 73 74 46 54 4F 64 38 66 65 6E 22');
        Observer.Expect('U+2261 U+2265 ... U+25A0 (10)', '22 31 22 2C 22 78 3D 3D 3D 28 29 C8 FA 76 6E DD 22');
        Observer.Verify();
    end;
}
