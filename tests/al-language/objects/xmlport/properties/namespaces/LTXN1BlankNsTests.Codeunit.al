// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of XpBlankNsSettingPorts.al, XpBlankNsEntryPorts.al, XpBlankNsRootTablePorts.al,
// XpBlankNsImportPorts.al, XpBlankNsPrefixPorts.al, XpBlankNsCountPorts.al, XpBlankNsBodyPorts.al and LTXN1Buf.Table.al
// Probe: NamespacePrefix = '' under the namespace settings of a port (aldevtools/BusinessCentral.AL.Runner#12531). Line breaks of the exported text are shown as |.
// PB/PO = root 'ns1', every node below with NamespacePrefix '' / without the property; RB/RO = the root '' / without too; TB/TO = table element root.
// Ports 69320-69386 are named after their id: 1 to 4 named prefixes, own text of containers, imports of Direction = Both and Import.
// Not measured: UTF16.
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

    // The exports below name their cells after the port id. Body is the exported text after the XML declaration.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; XmlPortId: Integer; Body: Text)
    begin
        Export(Observer, Format(XmlPortId, 0, 9), XmlPortId, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|' + Body);
    end;

    // Ports with several named prefixes, a "" entry and the root '' or omitted.
    local procedure BlankRootCells(var Observer: Codeunit "Probe Observer")
    var
        ThreeWithGroup: Text;
    begin
        ThreeWithGroup := '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|  <ns2:G>|    <ns3:GN />|    <GB />|    <GO />|  </ns2:G>|</Root>|';
        Cell(Observer, 69322, ThreeWithGroup);
        Cell(Observer, 69323, ThreeWithGroup);
        Cell(Observer, 69326, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn2" xmlns:ns4="urn:lt-xn4" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <ns4:N4 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69329, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <ns2:N2 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69330, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69332, '<Root xmlns:ns1="urn:lt-xn-e" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69335, '<Root xmlns:ns1="urn:lt-xn-e" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn-e" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69338, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn-e">|  <ns1:F1>1</ns1:F1>|  <ns3:F3>1</ns3:F3>|  <FB>1</FB>|  <FO>1</FO>|</Root>|');
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_FourNamedPrefixes_RootLosesPrefix_ChildrenKeepTheirs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69320, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|  <ns2:G>|    <ns3:GN />|    <GB />|    <GO />|  </ns2:G>|</Root>|');
        Cell(Observer, 69321, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn3">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69324, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn" xmlns:ns4="urn:lt-xn4" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <ns4:N4 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69325, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn2" xmlns:ns4="urn:lt-xn4" xmlns="urn:lt-xn4">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <ns4:N4 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69327, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69328, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69331, '<Root xmlns:ns1="urn:lt-xn-e" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69333, '<Root xmlns:ns1="urn:lt-xn-e" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn-e" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69334, '<Root xmlns:ns1="urn:lt-xn-e" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn-e" xmlns="urn:lt-xn2">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|</Root>|');
        BlankRootCells(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_SeveralPrefixes_BlankRoot_DeclaresEntryNamespace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BlankRootCells(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_NamedTableElement_KeepsPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69336, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn">|  <ns2:RN K="1">|    <ns1:F1>1</ns1:F1>|    <ns3:F3>1</ns3:F3>|    <FB>1</FB>|    <FO>1</FO>|  </ns2:RN>|  <RB>|    <ns2:BN>2</ns2:BN>|    <BB>2</BB>|  </RB>|</Root>|');
        Cell(Observer, 69351, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn">|  <ns2:RN>|    <ns1:F1>1</ns1:F1>|    <FB xmlns="urn:lt-xn-d">1</FB>|    <FO xmlns="urn:lt-xn-d">1</FO>|  </ns2:RN>|  <RB xmlns="urn:lt-xn-d">|    <ns2:BN>2</ns2:BN>|    <BB>2</BB>|  </RB>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_TableRootWithPrefix_WrittenWithoutPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69337, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <ns1:FN>1</ns1:FN>|  <FB>1</FB>|  <FO>1</FO>|</Root>|');
        // No "" entry here: the DefaultNamespace is in use.
        Cell(Observer, 69352, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <ns1:FN>1</ns1:FN>|  <FB xmlns="urn:lt-xn-d">1</FB>|  <FO xmlns="urn:lt-xn-d">1</FO>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_SeveralPrefixes_NoEmptyEntry_DefaultNamespaceNotInUse_RootKeepsPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69340, '<ns3:Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|</ns3:Root>|');
        Cell(Observer, 69341, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69342, '<ns1:Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2">|  <ns1:N1 />|  <ns2:N2 />|  <B />|  <O />|</ns1:Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_EmptyPrefixEntry_UnusedDefaultNamespace_SeveralPrefixes_AsEntryAlone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69346, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <B />|  <O />|</Root>|');
        Cell(Observer, 69347, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn-e">|  <ns1:N1 />|  <ns2:N2 />|  <B />|  <O />|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_UsedDefaultNamespace_NamedChildren_KeepTheirPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69348, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B xmlns="urn:lt-xn-d" />|  <O xmlns="urn:lt-xn-d" />|  <ns2:G>|    <ns3:GN />|    <GB xmlns="urn:lt-xn-d" />|    <GO xmlns="urn:lt-xn-d" />|  </ns2:G>|</Root>|');
        Cell(Observer, 69350, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <ns1:N1 />|  <B xmlns="urn:lt-xn-d" />|  <O xmlns="urn:lt-xn-d" />|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_NamespaceInUse_SeveralPrefixes_RootLosesPrefix_UnprefixedChildrenGetDefault()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 69343: DefaultNamespace in use, no "" entry. 69345: UseDefaultNamespace alone. 69349: root '' with a "" entry.
        Cell(Observer, 69343, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B xmlns="urn:lt-xn-d" />|  <O xmlns="urn:lt-xn-d" />|  <ns2:G>|    <ns3:GN />|    <GB xmlns="urn:lt-xn-d" />|    <GO xmlns="urn:lt-xn-d" />|  </ns2:G>|</Root>|');
        Cell(Observer, 69345, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns="urn:lt-xn">|  <ns1:N1 />|  <ns2:N2 />|  <B xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|  <O xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|</Root>|');
        Cell(Observer, 69349, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn2" xmlns:ns3="urn:lt-xn3" xmlns="urn:lt-xn-d">|  <ns1:N1 />|  <ns2:N2 />|  <ns3:N3 />|  <B />|  <O />|  <ns2:G>|    <ns3:GN />|    <GB />|    <GO />|  </ns2:G>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_UsedDefaultNamespace_TwoPrefixesWithOneUri_BlankRoot_ChildWrittenWithOtherPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69344, '<Root xmlns:ns1="urn:lt-xn" xmlns:ns2="urn:lt-xn" xmlns="urn:lt-xn-d">|  <ns2:N1 />|  <ns2:N2 />|  <B />|  <O />|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_ContainerOwnText_BelowRewrittenRoot_FollowsLastChild()
    var
        Observer: Codeunit "Probe Observer";
        Below: Text;
    begin
        Below := '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <G xmlns="urn:lt-xn-d">|    <C>c</C>own</G>|</Root>|';
        Cell(Observer, 69380, Below);
        Cell(Observer, 69381, Below);
        Cell(Observer, 69382, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn-d">|  <G>|    <C>c</C>own</G>|</Root>|');
        Cell(Observer, 69383, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <ns1:G>|    <C xmlns="urn:lt-xn-d">c</C>own</ns1:G>|</Root>|');
        Cell(Observer, 69384, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <G xmlns="urn:lt-xn-d">|    <H>|      <C>c</C>in&amp;ner</H>own</G>|</Root>|');
        Cell(Observer, 69385, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <C xmlns="urn:lt-xn-d">c</C>own</Root>|');
        Cell(Observer, 69386, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <G>|    <C>c</C>own</G>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_DirectionBoth_EmptyPrefixEntry_ExportWritesNoPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 69372, '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn">|  <C>c</C>|</Root>|');
        Observer.Verify();
    end;

    local procedure NotDeclared(Uri: Text): Text
    begin
        exit('XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''' + Uri + ':Root'' element is not declared.');
    end;

    // One port, six documents: Root without xmlns, in the uri of ns1, of ns2, with the prefix ns1, in the DefaultNamespace uri
    // and in the "" entry uri. Inner is the content of Root.
    local procedure SixDocuments(var Observer: Codeunit "Probe Observer"; XmlPortId: Integer; Inner: Text; NoXmlns: Text; Ns1: Text; Ns2: Text; Prefixed: Text; DefaultUri: Text; EntryUri: Text)
    var
        Name: Text;
    begin
        Name := Format(XmlPortId, 0, 9);
        Import(Observer, Name + ' none', XmlPortId, '<Root>' + Inner + '</Root>', NoXmlns);
        Import(Observer, Name + ' ns1', XmlPortId, '<Root xmlns="urn:lt-xn">' + Inner + '</Root>', Ns1);
        Import(Observer, Name + ' ns2', XmlPortId, '<Root xmlns="urn:lt-xn2">' + Inner + '</Root>', Ns2);
        Import(Observer, Name + ' prefixed', XmlPortId, '<ns1:Root xmlns:ns1="urn:lt-xn">' + Inner + '</ns1:Root>', Prefixed);
        Import(Observer, Name + ' d', XmlPortId, '<Root xmlns="urn:lt-xn-d">' + Inner + '</Root>', DefaultUri);
        Import(Observer, Name + ' e', XmlPortId, '<Root xmlns="urn:lt-xn-e">' + Inner + '</Root>', EntryUri);
    end;

    // The documents in the uri of a declared, unused prefix are not declared; other foreign or missing uris are not found.
    local procedure UnusedPrefixDocuments(var Observer: Codeunit "Probe Observer"; XmlPortId: Integer; Inner: Text; DefaultUri: Text)
    begin
        SixDocuments(Observer, XmlPortId, Inner, RootNotFound(), RootNotDeclared(), RootNotFound(), RootNotDeclared(), DefaultUri, RootNotFound());
    end;

    [Test]
    procedure XpNs_DirectionBoth_UseDefaultNamespace_ImportOfNamedNamespaceNotDeclared()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
        TextNode: Text;
        Row: Text;
        Id: Integer;
    begin
        // 69360-69363 are Direction = Both: their exports.
        Written := '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:lt-xn-d">|  <C>c</C>|</Root>|';
        Cell(Observer, 69360, Written);
        Cell(Observer, 69361, Written);
        Written := '<Root xmlns:ns1="urn:lt-xn" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|  <C>c</C>|</Root>|';
        Cell(Observer, 69362, Written);
        Cell(Observer, 69363, Written);

        TextNode := '<C>x</C>';
        Row := '<Row><F>7</F></Row>';
        // DefaultNamespace in use (69360, 69361, 69364-69366) or UseDefaultNamespace alone (69362, 69363, 69367, 69368).
        for Id := 69360 to 69361 do
            UnusedPrefixDocuments(Observer, Id, TextNode, 'got x');
        for Id := 69362 to 69363 do
            UnusedPrefixDocuments(Observer, Id, TextNode, RootNotFound());
        for Id := 69364 to 69366 do
            UnusedPrefixDocuments(Observer, Id, Row, 'got 7');
        for Id := 69367 to 69368 do
            UnusedPrefixDocuments(Observer, Id, Row, RootNotFound());
        // Two declared prefixes.
        SixDocuments(Observer, 69369, TextNode,RootNotFound(), RootNotDeclared(), NotDeclared('urn:lt-xn2'), RootNotDeclared(), 'got x', RootNotFound());
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_UsedDefaultNamespace_TableRootPort_ImportOfNamedNamespaceNotDeclared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnusedPrefixDocuments(Observer, 69370, '<F>7</F>', 'got 7');
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_UsedDefaultNamespace_NamedRootBlankChild_ImportFailsForEveryDocument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SixDocuments(Observer, 69371, '<C>x</C>', PrefixNotDefined(), PrefixNotDefined(), PrefixNotDefined(), PrefixNotDefined(), PrefixNotDefined(), PrefixNotDefined());
        Observer.Verify();
    end;

    [Test]
    procedure XpNs_DirectionBoth_EmptyPrefixEntry_ImportReadsNoDocument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SixDocuments(Observer, 69372, '<C>x</C>', RootNotFound(), RootNotFound(), RootNotFound(),
            'XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:lt-xn'' has invalid child element ''C''. List of possible elements expected: ''C'' in namespace ''urn:lt-xn-e''.',
            RootNotFound(), NotDeclared('urn:lt-xn-e'));
        Observer.Verify();
    end;
}
