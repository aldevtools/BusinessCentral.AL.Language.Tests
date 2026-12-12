// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: self-contained table 71777 and 71792, xmlports 71778 to 71784, test codeunits 71785 to 71790, helper 71791, Probe Observer 69160; Temp Blob of the System Application
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlPort import of a document whose elements carry the namespace prefix the port declares (Namespaces = p = 'urn:xp', NamespacePrefix = 'p'), corpus issue 10045.
// Five ports differ in which elements carry NamespacePrefix (all, root only, table element only, field elements only, root and table element); each imports the same
// documents (prefixed p, prefixed x for the same uri, default namespace, no namespace, prefix declared but unused, other uri, and a document that prefixes only some elements)
// and its own export (a port with Namespaces exports UTF-16, as XpTNamespaces.al pins; the export is read and imported again as UTF-16). The rows after the import and the error text and code say what BC reads. XpTNamespaces.al pins the ports whose field elements have no prefix.
// Measured on 27.5, 28.5 and 29.0 alike: the port with NamespacePrefix on every element imports the prefixed document (and its own export), and nothing else (another prefix, a
// default namespace, no namespace and another uri all fail with the element-not-found or schema error). A port with an element that has no prefix fails at once with
// 'The prefix  is not defined in the Namespaces property of the XMLPort.' for every document, even the one it exports; the exception is the port that prefixes only the field elements.
// BC versions: 27, 28, 29

table 71777 "LT XpP Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

xmlport 71778 "LT XpP All"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpP Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 71779 "LT XpP Root Only"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpP Item")
            {
                    fieldelement(Code; Item.Code) { }
                fieldelement(Name; Item.Name) { }
            }
        }
    }
}

xmlport 71780 "LT XpP Table Only"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "LT XpP Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { }
                fieldelement(Name; Item.Name) { }
            }
        }
    }
}

xmlport 71781 "LT XpP Fields Only"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "LT XpP Item")
            {
                    fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 71782 "LT XpP Root Table"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpP Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { }
                fieldelement(Name; Item.Name) { }
            }
        }
    }
}

xmlport 71783 "LT XpP Two Prefixes"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp', q = 'urn:xq';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpP Item")
            {
                NamespacePrefix = 'q';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
            }
        }
    }
}

// Prefix on an attribute and on the element: the attribute carries its own prefix.
xmlport 71784 "LT XpP Attribute"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpP Item")
            {
                NamespacePrefix = 'p';
                fieldattribute(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
            }
        }
    }
}

table 71792 "LT XpP Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 71791 "LT XpP Helper"
{
    procedure Wipe()
    var
        Item: Record "LT XpP Item";
    begin
        Item.DeleteAll();
    end;

    procedure DumpRows(): Text
    var
        Item: Record "LT XpP Item";
        Result: Text;
    begin
        if Item.FindSet() then
            repeat
                Result += Item.Code + '=' + Item.Name + ';';
            until Item.Next() = 0;
        exit(Result);
    end;

    // The import of Doc through the xmlport with the id; the rows read inside the call, because the call is rolled back by the asserterror.
    procedure ImportOutcome(PortId: Integer; Doc: Text): Text
    begin
        exit(ImportOutcomeEnc(PortId, Doc, TextEncoding::UTF8));
    end;

    procedure ImportOutcomeEnc(PortId: Integer; Doc: Text; Enc: TextEncoding): Text
    var
        TB: Codeunit "Temp Blob";
        OS: OutStream;
        InS: InStream;
        Rows: Text;
    begin
        Wipe();
        TB.CreateOutStream(OS, Enc);
        OS.WriteText(Doc);
        TB.CreateInStream(InS);
        ClearLastError();
        asserterror begin
            Xmlport.Import(PortId, InS);
            Rows := DumpRows();
            Error('imported');
        end;
        if GetLastErrorText() = 'imported' then
            exit('ok:' + Rows);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure ExportText(PortId: Integer): Text
    var
        Item: Record "LT XpP Item";
        TB: Record "LT XpP Blob" temporary;
        OS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        Wipe();
        Item.Code := 'E1';
        Item.Name := 'en';
        Item.Insert();
        TB.Data.CreateOutStream(OS);
        ClearLastError();
        asserterror begin
            Xmlport.Export(PortId, OS);
            TB.Data.CreateInStream(InS, TextEncoding::UTF16);
            while not InS.EOS() do begin
                InS.ReadText(Line);
                Result += Line;
            end;
            Error('exported');
        end;
        if GetLastErrorText() = 'exported' then
            exit(Result);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // Documents: kind 1 prefixed p on every element, 2 prefixed x (same uri), 3 default namespace, 4 no namespace, 5 p declared and unused,
    // 6 other uri under p, 7 root only, 8 item only, 9 fields only, 10 root and item, 11 prefixed p with whitespace between the elements.
    procedure Doc(Kind: Integer): Text
    begin
        case Kind of
            1:
                exit('<p:Items xmlns:p=''urn:xp''><p:Item><p:Code>Q1</p:Code><p:Name>n</p:Name></p:Item></p:Items>');
            2:
                exit('<x:Items xmlns:x=''urn:xp''><x:Item><x:Code>Q1</x:Code><x:Name>n</x:Name></x:Item></x:Items>');
            3:
                exit('<Items xmlns=''urn:xp''><Item><Code>Q1</Code><Name>n</Name></Item></Items>');
            4:
                exit('<Items><Item><Code>Q1</Code><Name>n</Name></Item></Items>');
            5:
                exit('<Items xmlns:p=''urn:xp''><Item><Code>Q1</Code><Name>n</Name></Item></Items>');
            6:
                exit('<p:Items xmlns:p=''urn:other''><p:Item><p:Code>Q1</p:Code><p:Name>n</p:Name></p:Item></p:Items>');
            7:
                exit('<p:Items xmlns:p=''urn:xp''><Item><Code>Q1</Code><Name>n</Name></Item></p:Items>');
            8:
                exit('<Items xmlns:p=''urn:xp''><p:Item><Code>Q1</Code><Name>n</Name></p:Item></Items>');
            9:
                exit('<Items xmlns:p=''urn:xp''><Item><p:Code>Q1</p:Code><p:Name>n</p:Name></Item></Items>');
            10:
                exit('<p:Items xmlns:p=''urn:xp''><p:Item><Code>Q1</Code><Name>n</Name></p:Item></p:Items>');
            11:
                exit('<p:Items xmlns:p=''urn:xp''>' + '<p:Item>' + '<p:Code>Q1</p:Code>' + '<p:Name>n</p:Name>' + '</p:Item>' + '<p:Item>' + '<p:Code>Q2</p:Code>' + '<p:Name>m</p:Name>' + '</p:Item>' + '</p:Items>');
        end;
    end;
}

codeunit 71785 "LT XpP Import All"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Import_Documents_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Kind: Integer;
    begin
        for Kind := 1 to 10 do
            Observer.Observe('doc ' + Format(Kind), Helper.ImportOutcome(71778, Helper.Doc(Kind)));
        Observer.Expect('doc 1', 'ok:Q1=n;');
        Observer.Expect('doc 2', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 3', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 4', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 5', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 6', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 7', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml');
        Observer.Expect('doc 8', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 9', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 10', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TwoRows_AndExportRoundTrip()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Observer.Observe('two rows', Helper.ImportOutcome(71778, Helper.Doc(11)));
        Exported := Helper.ExportText(71778);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71778, Exported, TextEncoding::UTF16));
        Observer.Expect('two rows', 'ok:Q1=n;Q2=m;');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok:E1=en;');
        Observer.Verify();
    end;
}

codeunit 71786 "LT XpP Import Root Only"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Import_Documents_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Kind: Integer;
    begin
        for Kind := 1 to 10 do
            Observer.Observe('doc ' + Format(Kind), Helper.ImportOutcome(71779, Helper.Doc(Kind)));
        Observer.Expect('doc 1', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 2', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 3', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 4', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 5', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 6', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 7', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 8', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 9', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 10', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TwoRows_AndExportRoundTrip()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Observer.Observe('two rows', Helper.ImportOutcome(71779, Helper.Doc(11)));
        Exported := Helper.ExportText(71779);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71779, Exported, TextEncoding::UTF16));
        Observer.Expect('two rows', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <Item>    <Code>E1</Code>    <Name>en</Name>  </Item></p:Items>');
        Observer.Expect('reimport of export', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Verify();
    end;
}

codeunit 71787 "LT XpP Import Table Only"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Import_Documents_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Kind: Integer;
    begin
        for Kind := 1 to 10 do
            Observer.Observe('doc ' + Format(Kind), Helper.ImportOutcome(71780, Helper.Doc(Kind)));
        Observer.Expect('doc 1', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 2', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 3', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 4', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 5', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 6', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 7', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 8', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 9', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 10', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TwoRows_AndExportRoundTrip()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Observer.Observe('two rows', Helper.ImportOutcome(71780, Helper.Doc(11)));
        Exported := Helper.ExportText(71780);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71780, Exported, TextEncoding::UTF16));
        Observer.Expect('two rows', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><Items xmlns:p="urn:xp">  <p:Item>    <Code>E1</Code>    <Name>en</Name>  </p:Item></Items>');
        Observer.Expect('reimport of export', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Verify();
    end;
}

codeunit 71788 "LT XpP Import Fields Only"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Import_Documents_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Kind: Integer;
    begin
        for Kind := 1 to 10 do
            Observer.Observe('doc ' + Format(Kind), Helper.ImportOutcome(71781, Helper.Doc(Kind)));
        Observer.Expect('doc 1', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml');
        Observer.Expect('doc 2', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml');
        Observer.Expect('doc 3', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml');
        Observer.Expect('doc 4', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml');
        Observer.Expect('doc 5', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml');
        Observer.Expect('doc 6', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('doc 7', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml');
        Observer.Expect('doc 8', 'error:Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item''.|XmlPortInvalidXml');
        Observer.Expect('doc 9', 'ok:Q1=n;');
        Observer.Expect('doc 10', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TwoRows_AndExportRoundTrip()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Observer.Observe('two rows', Helper.ImportOutcome(71781, Helper.Doc(11)));
        Exported := Helper.ExportText(71781);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71781, Exported, TextEncoding::UTF16));
        Observer.Expect('two rows', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><Items xmlns:p="urn:xp">  <Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>  </Item></Items>');
        Observer.Expect('reimport of export', 'ok:E1=en;');
        Observer.Verify();
    end;
}

codeunit 71789 "LT XpP Import Root Table"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Import_Documents_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Kind: Integer;
    begin
        for Kind := 1 to 10 do
            Observer.Observe('doc ' + Format(Kind), Helper.ImportOutcome(71782, Helper.Doc(Kind)));
        Observer.Expect('doc 1', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 2', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 3', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 4', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 5', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 6', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 7', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 8', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 9', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('doc 10', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Verify();
    end;

    [Test]
    procedure Import_TwoRows_AndExportRoundTrip()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Observer.Observe('two rows', Helper.ImportOutcome(71782, Helper.Doc(11)));
        Exported := Helper.ExportText(71782);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71782, Exported, TextEncoding::UTF16));
        Observer.Expect('two rows', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <Code>E1</Code>    <Name>en</Name>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Verify();
    end;
}

codeunit 71790 "LT XpP Import Mixed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TwoPrefixes_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Exported := Helper.ExportText(71783);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71783, Exported, TextEncoding::UTF16));
        Observer.Observe('doc p everywhere', Helper.ImportOutcome(71783, Helper.Doc(1)));
        Observer.Observe('doc p root q rest', Helper.ImportOutcome(71783, '<p:Items xmlns:p=''urn:xp'' xmlns:q=''urn:xq''><q:Item><q:Code>Q1</q:Code><p:Name>n</p:Name></q:Item></p:Items>'));
        Observer.Observe('doc q uri on p', Helper.ImportOutcome(71783, '<p:Items xmlns:p=''urn:xq'' xmlns:q=''urn:xp''><q:Item><q:Code>Q1</q:Code><p:Name>n</p:Name></q:Item></p:Items>'));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp" xmlns:q="urn:xq">  <q:Item>    <q:Code>E1</q:Code>    <p:Name>en</p:Name>  </q:Item></p:Items>');
        Observer.Expect('reimport of export', 'error:The ''urn:xp:Name'' element is not declared.|XmlPortImport:XmlSchema');
        Observer.Expect('doc p everywhere', 'error:The ''urn:xp:Name'' element is not declared.|XmlPortImport:XmlSchema');
        Observer.Expect('doc p root q rest', 'error:The ''urn:xp:Name'' element is not declared.|XmlPortImport:XmlSchema');
        Observer.Expect('doc q uri on p', 'error:The ''urn:xp:Name'' element is not declared.|XmlPortImport:XmlSchema');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Outcomes()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpP Helper";
        Exported: Text;
    begin
        Exported := Helper.ExportText(71784);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', Helper.ImportOutcomeEnc(71784, Exported, TextEncoding::UTF16));
        Observer.Observe('doc attr prefixed', Helper.ImportOutcome(71784, '<p:Items xmlns:p=''urn:xp''><p:Item p:Code=''Q1''><p:Name>n</p:Name></p:Item></p:Items>'));
        Observer.Observe('doc attr unprefixed', Helper.ImportOutcome(71784, '<p:Items xmlns:p=''urn:xp''><p:Item Code=''Q1''><p:Name>n</p:Name></p:Item></p:Items>'));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item Code="E1">    <p:Name>en</p:Name>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok:E1=en;');
        Observer.Expect('doc attr prefixed', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Code'' attribute is not declared.|XmlPortInvalidXml');
        Observer.Expect('doc attr unprefixed', 'ok:Q1=n;');
        Observer.Verify();
    end;
}
