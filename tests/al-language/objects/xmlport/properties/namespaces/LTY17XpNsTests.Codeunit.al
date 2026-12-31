// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of Y17XmlPortNamespaces.al and XpEmptyNsPrefixPorts.al
// Probe: gap cycle 1, G15 (corpus writer Y17). See Y17XmlPortNamespaces.al for the facts. Line breaks of the exported text are shown as |.
// BC versions: 27-29

codeunit 91836 "LT Y17 Xp Ns Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y17 Ns Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Amount := 0;
        Row.Insert();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Amount := 1.5;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryExport(XmlPortId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
    begin
        Result := '';
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
    end;

    local procedure Export(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryExport(XmlPortId, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name + ' error');
        exit(Result);
    end;

    [Test]
    procedure XpNs_EmptyPrefixAmongSeveral_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'export', Xmlport::"LT Y17 Ns Empty First");
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Doc xmlns:a="urn:lt-a" xmlns:b="urn:lt-b" xmlns:u="urn:lt-unused" xmlns="urn:lt-d">|  <b:DocId>D1</b:DocId>|  <a:Party>|    <b:EndpointID schemeID="0088">E1</b:EndpointID>|    <Plain>p</Plain>|  </a:Party>|  <a:Line>|    <b:Id>1</b:Id>|    <b:Amount>1.50</b:Amount>|    <Name>one</Name>|  </a:Line>|  <a:Line>|    <b:Id>2</b:Id>|    <b:Amount>0.00</b:Amount>|    <Name>two</Name>|  </a:Line>|</Doc>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixLast_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'export', Xmlport::"LT Y17 Ns Empty Last");
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Doc xmlns:a="urn:lt-a" xmlns:b="urn:lt-b" xmlns:u="urn:lt-unused" xmlns="urn:lt-d">|  <b:DocId>D1</b:DocId>|  <a:Party>|    <b:EndpointID schemeID="0088">E1</b:EndpointID>|    <Plain>p</Plain>|  </a:Party>|  <a:Line>|    <b:Id>1</b:Id>|    <b:Amount>1.50</b:Amount>|    <Name>one</Name>|  </a:Line>|  <a:Line>|    <b:Id>2</b:Id>|    <b:Amount>0.00</b:Amount>|    <Name>two</Name>|  </a:Line>|</Doc>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixAmongSeveral_UseDefault()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'export', Xmlport::"LT Y17 Ns Empty UseDefault");
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Doc xmlns:a="urn:lt-a" xmlns:b="urn:lt-b" xmlns:u="urn:lt-unused" xmlns="urn:lt-dflt">|  <b:DocId>D1</b:DocId>|  <a:Party>|    <b:EndpointID schemeID="0088">E1</b:EndpointID>|    <Plain>p</Plain>|  </a:Party>|  <a:Line>|    <b:Id>1</b:Id>|    <b:Amount>1.50</b:Amount>|    <Name>one</Name>|  </a:Line>|  <a:Line>|    <b:Id>2</b:Id>|    <b:Amount>0.00</b:Amount>|    <Name>two</Name>|  </a:Line>|</Doc>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_PrefixedOnly_UnprefixedRoot()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'export', Xmlport::"LT Y17 Ns Prefixed Only");
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Doc xmlns:a="urn:lt-a" xmlns:b="urn:lt-b" xmlns:u="urn:lt-unused">|  <b:DocId>D1</b:DocId>|  <a:Party>|    <b:EndpointID schemeID="0088">E1</b:EndpointID>|    <Plain>p</Plain>|  </a:Party>|  <a:Line>|    <b:Id>1</b:Id>|    <b:Amount>1.50</b:Amount>|    <Name>one</Name>|  </a:Line>|  <a:Line>|    <b:Id>2</b:Id>|    <b:Amount>0.00</b:Amount>|    <Name>two</Name>|  </a:Line>|</Doc>|');
        Observer.Verify();
    end;

    local procedure Find(var Observer: Codeunit "Probe Observer"; Doc: XmlDocument; NsMgr: XmlNamespaceManager; XPath: Text)
    var
        Node: XmlNode;
    begin
        if Doc.SelectSingleNode(XPath, NsMgr, Node) then
            Observer.Observe(XPath, 'found ' + Node.AsXmlElement().InnerText())
        else
            Observer.Observe(XPath, 'not found');
    end;

    [Test]
    procedure XpNs_EmptyPrefixAmongSeveral_ParseBack()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        NsMgr: XmlNamespaceManager;
        Text: Text;
    begin
        Seed();
        Observer.Observe('export ok', Format(TryExport(Xmlport::"LT Y17 Ns Empty First", Text)));
        Observer.Observe('read', Format(XmlDocument.ReadFrom(Text.Replace('|', ''), Doc)));
        Doc.GetRoot(Root);
        Observer.Observe('root uri', Root.NamespaceUri());
        Observer.Observe('root local name', Root.LocalName());
        NsMgr.NameTable(Doc.NameTable());
        NsMgr.AddNamespace('d', 'urn:lt-d');
        NsMgr.AddNamespace('a', 'urn:lt-a');
        NsMgr.AddNamespace('b', 'urn:lt-b');
        Find(Observer, Doc, NsMgr, '/d:Doc/a:Party/b:EndpointID');
        Find(Observer, Doc, NsMgr, '/d:Doc/a:Party/d:Plain');
        Find(Observer, Doc, NsMgr, '/d:Doc/a:Party/Plain');
        Find(Observer, Doc, NsMgr, '/d:Doc/a:Line/d:Name');
        Find(Observer, Doc, NsMgr, '/d:Doc/a:Line/Name');
        Find(Observer, Doc, NsMgr, '/Doc');
        Observer.Expect('export ok', 'Yes');
        Observer.Expect('read', 'Yes');
        Observer.Expect('root uri', 'urn:lt-d');
        Observer.Expect('root local name', 'Doc');
        Observer.Expect('/d:Doc/a:Party/b:EndpointID', 'found E1');
        Observer.Expect('/d:Doc/a:Party/d:Plain', 'found p');
        Observer.Expect('/d:Doc/a:Party/Plain', 'not found');
        Observer.Expect('/d:Doc/a:Line/d:Name', 'found one');
        Observer.Expect('/d:Doc/a:Line/Name', 'not found');
        Observer.Expect('/Doc', 'not found');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryImport(var Port: XmlPort "LT Y17 Ns Empty Import"; InS: InStream)
    begin
        Port.SetSource(InS);
        Port.Import();
    end;

    // The import port keeps its rows in a temporary table element, so a failed import writes nothing.
    local procedure Import(var Observer: Codeunit "Probe Observer"; Name: Text; Xml: Text)
    var
        Port: XmlPort "LT Y17 Ns Empty Import";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Xml);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        ClearLastError();
        if TryImport(Port, InS) then
            Observer.Observe(Name, 'ok ' + Port.Got())
        else
            Observer.ObserveError(Name + ' error');
        Observer.Observe(Name + ' rows', Port.Rows());
    end;

    [Test]
    procedure XpNs_EmptyPrefixAmongSeveral_Import()
    var
        Observer: Codeunit "Probe Observer";
        Text: Text;
    begin
        Seed();
        Observer.Observe('export ok', Format(TryExport(Xmlport::"LT Y17 Ns Empty First", Text)));
        Text := Text.Replace('|', '');
        Import(Observer, 'as exported', Text);
        Observer.Observe('without xmlns removed', Format(StrPos(Text.Replace(' xmlns="urn:lt-d"', ''), 'xmlns="') = 0));
        Import(Observer, 'without xmlns', Text.Replace(' xmlns="urn:lt-d"', ''));
        Observer.Expect('export ok', 'Yes');
        Observer.Expect('as exported error|text', 'The ''urn:lt-d:Name'' element is not declared.');
        Observer.Expect('as exported error|code', 'XmlPortImport:XmlSchema');
        Observer.Expect('as exported rows', '');
        Observer.Expect('without xmlns removed', 'Yes');
        Observer.Expect('without xmlns error|text', 'The ''urn:lt-d:Name'' element is not declared.');
        Observer.Expect('without xmlns error|code', 'XmlPortImport:XmlSchema');
        Observer.Expect('without xmlns rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_BlankPrefixElements_BelowPrefixedRoot_WrittenWithoutPrefix()
    // CLAIM: in export, a text element with NamespacePrefix = '' below a root with a prefix is written without a prefix, like its sibling without the property; so is such a group and the child with '' inside it, and a child of that group with 'ns1' is written with the prefix.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'elements', Xmlport::"LT XN0 Elements");
        Observer.Expect('elements', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:lt-xn">|  <Blank>blank</Blank>|  <Omitted>omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <Grp>|    <InnerOmitted>inneromitted</InnerOmitted>|    <ns1:InnerPrefixed>innerprefixed</ns1:InnerPrefixed>|    <InnerBlank>innerblank</InnerBlank>|  </Grp>|</ns1:Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_BlankPrefixTableAndFieldNodes_BelowPrefixedRoot_WrittenAsWithoutProperty()
    // CLAIM: in export, a table element and field elements with NamespacePrefix = '' are written without a prefix like those without the property, children with 'ns1' below the '' table element are written with the prefix, and no text or field attribute is written with a prefix.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'table', Xmlport::"LT XN0 Table");
        Observer.Expect('table', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:lt-xn">|  <RowBlank TextAttBlank="textattblank" TextAttPrefixed="textattprefixed" FldAttBlank="1" FldAttOmitted="1" FldAttPrefixed="1">|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|    <ns1:FldPrefixed>1</ns1:FldPrefixed>|    <ns1:TextPrefixed>textprefixed</ns1:TextPrefixed>|  </RowBlank>|  <RowOmitted>|    <FldBlank2>2</FldBlank2>|    <FldOmitted2>2</FldOmitted2>|  </RowOmitted>|  <After>after</After>|</ns1:Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_BlankPrefixRoot_WithNamespaces_WrittenWithoutPrefix()
    // CLAIM: in export, a text element root and a table element root with NamespacePrefix = '' are written without a prefix, the same text as the port without the property on the root: xmlns:ns1 is declared and a child with 'ns1' is written with the prefix.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'text root', Xmlport::"LT XN0 Root Text");
        Export(Observer, 'table root', Xmlport::"LT XN0 Root Table");
        Export(Observer, 'text root omitted', Xmlport::"LT XN0 Root Text Omit");
        Export(Observer, 'table root omitted', Xmlport::"LT XN0 Root Table Omit");
        Observer.Expect('text root', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn">|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <Omitted>omitted</Omitted>|  <Blank>blank</Blank>|</Root>|');
        Observer.Expect('table root', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn">|  <ns1:FldPrefixed>1</ns1:FldPrefixed>|  <FldOmitted>1</FldOmitted>|  <FldBlank>1</FldBlank>|</Root>|');
        Observer.Expect('text root omitted', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn">|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <Omitted>omitted</Omitted>|  <Blank>blank</Blank>|</Root>|');
        Observer.Expect('table root omitted', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn">|  <ns1:FldPrefixed>1</ns1:FldPrefixed>|  <FldOmitted>1</FldOmitted>|  <FldBlank>1</FldBlank>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_BlankPrefix_DefaultNamespaceSettings_WrittenAsWithoutProperty()
    // CLAIM: in export, with DefaultNamespace and UseDefaultNamespace = false or true, with UseDefaultNamespace = true alone and with a "" entry in Namespaces, an element with NamespacePrefix = '' gets the same xmlns declaration (or none) as its sibling without the property.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'default unused', Xmlport::"LT XN0 Def Unused");
        Export(Observer, 'default used', Xmlport::"LT XN0 Def Used");
        Export(Observer, 'default generated', Xmlport::"LT XN0 Def Generated");
        Export(Observer, 'empty entry', Xmlport::"LT XN0 Empty Entry");
        Export(Observer, 'default blank root', Xmlport::"LT XN0 Def Root Blank");
        Export(Observer, 'empty entry blank root', Xmlport::"LT XN0 Entry Root Blank");
        Observer.Expect('default unused', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:lt-xn">|  <Blank>blank</Blank>|  <Omitted>omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <RowBlank>|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|  </RowBlank>|</ns1:Root>|');
        Observer.Expect('default used', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <Blank xmlns="urn:lt-xn-d">blank</Blank>|  <Omitted xmlns="urn:lt-xn-d">omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <RowBlank xmlns="urn:lt-xn-d">|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|  </RowBlank>|</Root>|');
        Observer.Expect('default generated', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <Blank xmlns="urn:microsoft-dynamics-nav/xmlports/x69206">blank</Blank>|  <Omitted xmlns="urn:microsoft-dynamics-nav/xmlports/x69206">omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <RowBlank xmlns="urn:microsoft-dynamics-nav/xmlports/x69206">|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|  </RowBlank>|</Root>|');
        Observer.Expect('empty entry', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <Blank>blank</Blank>|  <Omitted>omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <RowBlank>|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|  </RowBlank>|</Root>|');
        Observer.Expect('default blank root', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn-d">|  <Blank>blank</Blank>|  <Omitted>omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <RowBlank>|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|  </RowBlank>|</Root>|');
        Observer.Expect('empty entry blank root', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn-e">|  <Blank>blank</Blank>|  <Omitted>omitted</Omitted>|  <ns1:Prefixed>prefixed</ns1:Prefixed>|  <RowBlank>|    <FldBlank>1</FldBlank>|    <FldOmitted>1</FldOmitted>|  </RowBlank>|</Root>|');
        Observer.Verify();
    end;

    // The import ports end in Error('got %1', value) from the trigger of the element that was read, so a successful read shows the value.
    [TryFunction]
    local procedure TryImportDocument(XmlPortId: Integer; Document: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Document);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Xmlport.Import(XmlPortId, InS);
    end;

    local procedure ImportOutcome(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer; Document: Text)
    begin
        ClearLastError();
        if TryImportDocument(XmlPortId, Document) then
            Observer.Observe(Name, 'no element read')
        else
            if GetLastErrorText().StartsWith('got ') then
                Observer.Observe(Name, GetLastErrorText())
            else
                Observer.Observe(Name, GetLastErrorCode());
    end;

    [Test]
    procedure XpNs_BlankPrefix_Import_SameOutcomeAsWithoutProperty()
    // CLAIM: in import, below a root with 'ns1' a child or a table element with NamespacePrefix = '' stops with XmlPortNodeProcess like one without the property, while a child with 'ns1' is read; below a root without a prefix, a child is read with '' and without the property.
    var
        Observer: Codeunit "Probe Observer";
        Prefixed: Text;
        Unprefixed: Text;
        PrefixedRow: Text;
    begin
        Prefixed := '<ns1:Root xmlns:ns1="urn:lt-xn"><Child>x</Child></ns1:Root>';
        Unprefixed := '<Root><Child>x</Child></Root>';
        PrefixedRow := '<ns1:Root xmlns:ns1="urn:lt-xn"><Row><Val>x</Val></Row></ns1:Root>';
        ImportOutcome(Observer, 'blank child', Xmlport::"LT XN0 Imp Blank", Prefixed);
        ImportOutcome(Observer, 'omitted child', Xmlport::"LT XN0 Imp Omitted", Prefixed);
        ImportOutcome(Observer, 'prefixed child', Xmlport::"LT XN0 Imp Prefixed", '<ns1:Root xmlns:ns1="urn:lt-xn"><ns1:Child>x</ns1:Child></ns1:Root>');
        ImportOutcome(Observer, 'blank root and child', Xmlport::"LT XN0 Imp Root Blank", Unprefixed);
        ImportOutcome(Observer, 'omitted root and child', Xmlport::"LT XN0 Imp Root Omitted", Unprefixed);
        ImportOutcome(Observer, 'blank table', Xmlport::"LT XN0 Imp Table Blank", PrefixedRow);
        ImportOutcome(Observer, 'omitted table', Xmlport::"LT XN0 Imp Table Omitted", PrefixedRow);
        Observer.Expect('blank child', 'XmlPortNodeProcess');
        Observer.Expect('omitted child', 'XmlPortNodeProcess');
        Observer.Expect('prefixed child', 'got x');
        Observer.Expect('blank root and child', 'got x');
        Observer.Expect('omitted root and child', 'got x');
        Observer.Expect('blank table', 'XmlPortNodeProcess');
        Observer.Expect('omitted table', 'XmlPortNodeProcess');
        Observer.Verify();
    end;
}
