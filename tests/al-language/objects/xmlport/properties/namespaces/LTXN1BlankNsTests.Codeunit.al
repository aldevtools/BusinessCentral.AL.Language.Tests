// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of XpBlankNsSettingPorts.al, XpBlankNsEntryPorts.al, XpBlankNsRootTablePorts.al,
// XpBlankNsImportPorts.al and XpBlankNsPrefixPorts.al
// Probe: NamespacePrefix = '' under the namespace settings of a port (aldevtools/BusinessCentral.AL.Runner#12531). Line breaks of the exported text are shown as |.
// PB/PO = root 'ns1', every node below with NamespacePrefix '' / without the property; RB/RO = the root '' / without too; TB/TO = table element root.
// Not measured: Direction = Both under the settings, import of table and field elements under a setting, UTF16.
// BC versions: 27-29

codeunit 69221 "LT XN1 Blank Ns Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    // %1 in an expected text is the id of the port: BC generates a default namespace from it.
    local procedure Export(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer; Expected: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryExport(XmlPortId, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name + ' error');
        Observer.Expect(Name, StrSubstNo(Expected, Format(XmlPortId, 0, 9)));
    end;

    // First is the PB port of a setting; PO, RB and RO follow it. TableFirst is its TB port; TO follows it.
    local procedure Setting(First: Integer; TableFirst: Integer; PrefixedPB: Text; PrefixedPO: Text; RootBlank: Text; TableRoot: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'PB', First, PrefixedPB);
        Export(Observer, 'PO', First + 1, PrefixedPO);
        Export(Observer, 'RB', First + 2, RootBlank);
        Export(Observer, 'RO', First + 3, RootBlank);
        Export(Observer, 'TB', TableFirst, TableRoot);
        Export(Observer, 'TO', TableFirst + 1, TableRoot);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_PrefixOnly_BlankAsOmitted_RootKeepsPrefix()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:lt-xn" RA="">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</ns1:Root>|';
        Setting(69220, 69252, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_DefaultNamespaceUnused_BlankAsOmitted_RootKeepsPrefix()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:lt-xn" RA="">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</ns1:Root>|';
        Setting(69224, 69254, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_DefaultNamespaceUsed_PrefixedRootWrittenWithoutPrefix()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn">|  <T TA="" xmlns="urn:lt-xn-d" />|  <R FA="1" RTA="" xmlns="urn:lt-xn-d">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|';
        Setting(69228, 69256, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn-d">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="" xmlns="urn:lt-xn-d">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_UseDefaultNamespaceAlone_GeneratedNamespace_PrefixedRootWrittenWithoutPrefix()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn">|  <T TA="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|  <R FA="1" RTA="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|';
        Setting(69232, 69258, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_PrefixedRootWrittenWithoutPrefix()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|';
        Setting(69236, 69260, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn-e">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="" xmlns="urn:lt-xn-e">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntryAndUnusedDefaultNamespace_AsEntryAlone()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|';
        Setting(69240, 69262, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn-e">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="" xmlns="urn:lt-xn-e">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntryAndUsedDefaultNamespace_AsDefaultNamespaceAlone()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn">|  <T TA="" xmlns="urn:lt-xn-d" />|  <R FA="1" RTA="" xmlns="urn:lt-xn-d">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|';
        Setting(69244, 69264, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn-d">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="" xmlns="urn:lt-xn-d">|  <F>1</F>|</Root>|');
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntryAndUseDefaultNamespace_GeneratedNamespace()
    var
        Prefixed: Text;
    begin
        Prefixed := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:lt-xn">|  <T TA="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|  <R FA="1" RTA="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|';
        Setting(69248, 69266, Prefixed, Prefixed,
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" RA="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|  <T TA="" />|  <R FA="1" RTA="">|    <F>1</F>|    <I />|    <S>|      <G>2</G>|    </S>|  </R>|</Root>|',
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" A="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|  <F>1</F>|</Root>|');
    end;

    // The import ports end in Error('got %1', value) from the trigger of the element that was read, so a successful read shows the value.
    [TryFunction]
    local procedure TryImport(XmlPortId: Integer; Document: Text)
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

    local procedure Import(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer; Document: Text; Expected: Text)
    begin
        ClearLastError();
        if TryImport(XmlPortId, Document) then
            Observer.Observe(Name, 'no element read')
        else
            if GetLastErrorText().StartsWith('got ') then
                Observer.Observe(Name, GetLastErrorText())
            else
                Observer.Observe(Name, GetLastErrorCode() + ': ' + GetLastErrorText());
        Observer.Expect(Name, Expected);
    end;

    local procedure PrefixNotDefined(): Text
    begin
        exit('XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort.');
    end;

    local procedure RootNotFound(): Text
    begin
        exit('XmlPortElementNotFound: The element <Root> cannot be found in the object description.');
    end;

    local procedure RootNotDeclared(): Text
    begin
        exit('XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:lt-xn:Root'' element is not declared.');
    end;

    [Test]
    procedure XpNs_PortWithoutDirection_PrefixedRoot_ExportKeepsPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
    begin
        Expected := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:lt-xn">|  <C>c</C>|</ns1:Root>|';
        Export(Observer, 'blank child', Xmlport::"LT XN1 Both PB", Expected);
        Export(Observer, 'omitted child', Xmlport::"LT XN1 Both PO", Expected);
        Export(Observer, 'explicit Both, blank child', Xmlport::"LT XN1 Expl PB", Expected);
        Export(Observer, 'explicit Both, omitted child', Xmlport::"LT XN1 Expl PO", Expected);
        Observer.Verify();
    end;

    local procedure ImportIntoPrefixedRootPorts(Name: Text; Document: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Import(Observer, Name + ', blank child', Xmlport::"LT XN1 Both PB", Document, PrefixNotDefined());
        Import(Observer, Name + ', omitted child', Xmlport::"LT XN1 Both PO", Document, PrefixNotDefined());
        Import(Observer, Name + ', explicit Both, blank child', Xmlport::"LT XN1 Expl PB", Document, PrefixNotDefined());
        Import(Observer, Name + ', explicit Both, omitted child', Xmlport::"LT XN1 Expl PO", Document, PrefixNotDefined());
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_PortWithoutDirection_PrefixedRoot_ImportPrefixedRootFails()
    begin
        ImportIntoPrefixedRootPorts('prefixed root', '<ns1:Root xmlns:ns1="urn:lt-xn"><C>x</C></ns1:Root>');
    end;

    [Test]
    procedure XpNs_PortWithoutDirection_PrefixedRoot_ImportPrefixedChildFails()
    begin
        ImportIntoPrefixedRootPorts('prefixed child', '<ns1:Root xmlns:ns1="urn:lt-xn"><ns1:C>x</ns1:C></ns1:Root>');
    end;

    [Test]
    procedure XpNs_PortWithoutDirection_PrefixedRoot_ImportUnprefixedDocumentFails()
    begin
        ImportIntoPrefixedRootPorts('unprefixed', '<Root><C>x</C></Root>');
    end;

    [Test]
    procedure XpNs_PortWithoutDirection_BlankRoot_ExportWritesNoPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
    begin
        Expected := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn">|  <C>c</C>|</Root>|';
        Export(Observer, 'blank', Xmlport::"LT XN1 Both RB", Expected);
        Export(Observer, 'omitted', Xmlport::"LT XN1 Both RO", Expected);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_PortWithoutDirection_BlankRoot_ImportReadsOnlyUnprefixedDocument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Import(Observer, 'blank, unprefixed', Xmlport::"LT XN1 Both RB", '<Root><C>x</C></Root>', 'got x');
        Import(Observer, 'omitted, unprefixed', Xmlport::"LT XN1 Both RO", '<Root><C>x</C></Root>', 'got x');
        Import(Observer, 'blank, prefixed root', Xmlport::"LT XN1 Both RB", '<ns1:Root xmlns:ns1="urn:lt-xn"><C>x</C></ns1:Root>', RootNotDeclared());
        Import(Observer, 'omitted, prefixed root', Xmlport::"LT XN1 Both RO", '<ns1:Root xmlns:ns1="urn:lt-xn"><C>x</C></ns1:Root>', RootNotDeclared());
        Import(Observer, 'blank, prefixed both', Xmlport::"LT XN1 Both RB", '<ns1:Root xmlns:ns1="urn:lt-xn"><ns1:C>x</ns1:C></ns1:Root>', RootNotDeclared());
        Import(Observer, 'omitted, prefixed both', Xmlport::"LT XN1 Both RO", '<ns1:Root xmlns:ns1="urn:lt-xn"><ns1:C>x</ns1:C></ns1:Root>', RootNotDeclared());
        Observer.Verify();
    end;

    // The blank port (BlankId) and the omitted port (OmittedId) of one setting read the same four documents.
    local procedure SettingImports(BlankId: Integer; OmittedId: Integer; NoXmlns: Text; XmlnsDefault: Text; XmlnsEntry: Text)
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
    begin
        for Id := BlankId to OmittedId do begin
            Import(Observer, Format(Id) + ' none', Id, '<Root><C>x</C></Root>', NoXmlns);
            Import(Observer, Format(Id) + ' xmlns d', Id, '<Root xmlns="urn:lt-xn-d"><C>x</C></Root>', XmlnsDefault);
            Import(Observer, Format(Id) + ' xmlns ns1uri', Id, '<Root xmlns="urn:lt-xn"><C>x</C></Root>', RootNotDeclared());
            Import(Observer, Format(Id) + ' xmlns e', Id, '<Root xmlns="urn:lt-xn-e"><C>x</C></Root>', XmlnsEntry);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_DefaultNamespaceUsed_ImportReadsOnlyDefaultNamespaceDocument()
    begin
        SettingImports(69280, 69281, RootNotFound(), 'got x', RootNotFound());
    end;

    [Test]
    procedure XpNs_UseDefaultNamespaceAlone_ImportReadsNoneOfTheNamedNamespaces()
    begin
        SettingImports(69282, 69283, RootNotFound(), RootNotFound(), RootNotFound());
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_ImportReadsNoNamespaceAndEntryNamespace()
    begin
        SettingImports(69284, 69285, 'got x', RootNotFound(), 'got x');
    end;

    local procedure ReadRows() Result: Text
    var
        Row: Record "LT XN1 Row";
        Sub: Record "LT XN1 Sub";
    begin
        if Row.FindSet() then
            repeat
                Result += 'row(' + Row.Code + ',' + Format(Row.Id) + ',' + Row.Val + ',' + Row.Att + ',' + Row.Note + ')';
            until Row.Next() = 0;
        if Sub.FindSet() then
            repeat
                Result += 'sub(' + Sub.Code + ',' + Sub.Val + ')';
            until Sub.Next() = 0;
        Row.DeleteAll();
        Sub.DeleteAll();
    end;

    local procedure ImportRows(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer; Document: Text; Expected: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Document);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Xmlport.Import(XmlPortId, InS);
        Observer.Observe(Name, ReadRows());
        Observer.Expect(Name, Expected);
    end;

    [Test]
    procedure XpNs_TableAndFieldPorts_ImportUnprefixedDocument_WritesRows()
    var
        Observer: Codeunit "Probe Observer";
        Document: Text;
        Expected: Text;
    begin
        ReadRows();
        Document := '<Root><Row K="a" A="t"><Id>1</Id><Val>v</Val><Note>n</Note><Sub SK="s"><SV>w</SV></Sub></Row><Row K="b" A="u"><Id>2</Id><Val>x</Val><Note>m</Note><Sub SK="s2"><SV>y</SV></Sub></Row></Root>';
        Expected := 'row(A,1,v,t,n)row(B,2,x,u,m)sub(S,w)sub(S2,y)';
        ImportRows(Observer, 'blank, import', Xmlport::"LT XN1 Tab Imp B", Document, Expected);
        ImportRows(Observer, 'omitted, import', Xmlport::"LT XN1 Tab Imp O", Document, Expected);
        ImportRows(Observer, 'blank, both', Xmlport::"LT XN1 Tab Both B", Document, Expected);
        ImportRows(Observer, 'omitted, both', Xmlport::"LT XN1 Tab Both O", Document, Expected);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_TableAndFieldPorts_ImportPrefixedRow_Fails()
    var
        Observer: Codeunit "Probe Observer";
        Document: Text;
        Expected: Text;
    begin
        Document := '<Root xmlns:ns1="urn:lt-xn"><ns1:Row K="a"><Id>1</Id></ns1:Row></Root>';
        Expected := 'XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Row'' in namespace ''urn:lt-xn''. List of possible elements expected: ''Row''.';
        Import(Observer, 'blank, import', Xmlport::"LT XN1 Tab Imp B", Document, Expected);
        Import(Observer, 'omitted, import', Xmlport::"LT XN1 Tab Imp O", Document, Expected);
        Import(Observer, 'blank, both', Xmlport::"LT XN1 Tab Both B", Document, Expected);
        Import(Observer, 'omitted, both', Xmlport::"LT XN1 Tab Both O", Document, Expected);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_TableAndFieldPorts_DirectionBoth_ExportWritesNoPrefix()
    var
        Row: Record "LT XN1 Row";
        Sub: Record "LT XN1 Sub";
        Observer: Codeunit "Probe Observer";
        Expected: Text;
    begin
        ReadRows();
        Row.Code := 'a';
        Row.Id := 1;
        Row.Val := 'v';
        Row.Att := 't';
        Row.Note := 'n';
        Row.Insert();
        Sub.Code := 's';
        Sub.Val := 'w';
        Sub.Insert();
        Expected := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn">|  <Row K="A" A="t">|    <Id>1</Id>|    <Val>v</Val>|    <Note>n</Note>|    <Sub SK="S">|      <SV>w</SV>|    </Sub>|  </Row>|</Root>|';
        Export(Observer, 'blank', Xmlport::"LT XN1 Tab Both B", Expected);
        Export(Observer, 'omitted', Xmlport::"LT XN1 Tab Both O", Expected);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_TwoNamedPrefixes_RootLosesPrefix_ChildrenKeepTheirs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'root ns1', Xmlport::"LT XN1 Two Root1",
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn">|  <ns2:Other />|  <ns1:Same />|  <None />|</Root>|');
        Export(Observer, 'root ns2', Xmlport::"LT XN1 Two Root2",
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn2">|  <ns1:Other />|  <ns2:Same />|  <None />|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_TwoPrefixesWithOneUri_ChildrenKeepTheirPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Export(Observer, 'root ns1', Xmlport::"LT XN1 OneUri Root1",
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn" xmlns="urn:lt-xn">|  <ns2:Other />|  <ns1:Same />|  <None />|</Root>|');
        Export(Observer, 'root ns2', Xmlport::"LT XN1 OneUri Root2",
            '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn" xmlns="urn:lt-xn">|  <ns1:Other />|  <ns2:Same />|  <None />|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_PrefixWithUriOfEmptyPrefixEntry_ChildKeepsPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
    begin
        Expected := '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:lt-xn-e" xmlns="urn:lt-xn-e">|  <ns1:Same />|  <None />|</Root>|';
        Export(Observer, 'prefixed root', Xmlport::"LT XN1 EUri Root", Expected);
        Export(Observer, 'unprefixed root', Xmlport::"LT XN1 EUri Child", Expected);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_ImportWithoutNamespaces_BlankAsOmitted()
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
    begin
        for Id := Xmlport::"LT XN1 NoNs Imp B" to Xmlport::"LT XN1 NoNs Imp O" do begin
            Import(Observer, Format(Id) + ' none', Id, '<Root><C>x</C></Root>', 'got x');
            Import(Observer, Format(Id) + ' xmlns', Id, '<Root xmlns="urn:lt-xn"><C>x</C></Root>', RootNotFound());
            Import(Observer, Format(Id) + ' prefixed', Id, '<ns1:Root xmlns:ns1="urn:lt-xn"><C>x</C></ns1:Root>', RootNotFound());
        end;
        Observer.Verify();
    end;
}
