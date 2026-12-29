// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: self-contained table 62840, SingleInstance log 62841, runner 62842, helper 62843, test codeunits 62846 to 62849, 62851, 62982 and 62983, xmlports 62870 to 62882; Probe Observer 69160; Temp Blob of the System Application
// Probe: written against a local BC service tier; every literal asserted below is what that tier produced. The corpus CI matrix checks the BC versions.
// Facts: XmlPort import of a document whose root is prefixed (p:Items, p = 'urn:xp') and whose table element or one field element carries a default namespace (xmlns="...") instead of a prefix (follow-up of
// XpPrefixedImportWhole.al, runner pull request 10805). The ports have 1, 2, 3 and 4 field elements; UseLax; MinOccurs = Zero on the table element or on the first, second or third field element; XmlName on every node;
// and two namespace pairs (table element and field elements in p or q). The default namespace sits on the table element (plain or prefixed children, or an empty element in urn:z) or on field element 1, 2, 3 or 4 of the row,
// as the first row and after one, two and three good rows; plain (unprefixed) sibling field elements next to a default-namespace second field; and a default namespace of the table's uri and of the other uri on the second field.
// Each import runs inside Codeunit.Run after a Commit with one committed row (S0), so the rows after a failed import show whether the import is rolled back; an in-memory trace of the table OnInsert shows which rows were inserted before the error.
// BC versions: 27, 28, 29

table 62840 "LT XpD Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; Qty; Integer) { }
        field(4; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XpD Log";
    begin
        Log.Add('T.OnInsert ' + Code);
    end;
}

// singleinstance-shared-on-purpose: one trace log for every import; each import calls Reset and Setup before it runs.
codeunit 62841 "LT XpD Log"
{
    SingleInstance = true;

    var
        Trace: List of [Text];
        TheDoc: Text;
        ThePort: Integer;

    procedure Reset()
    begin
        Clear(Trace);
    end;

    procedure Add(Line: Text)
    begin
        Trace.Add(Line);
    end;

    procedure Dump(): Text
    var
        Line: Text;
        Result: Text;
    begin
        foreach Line in Trace do
            Result += Line + ',';
        exit(Result);
    end;

    procedure Setup(Doc: Text; PortId: Integer)
    begin
        TheDoc := Doc;
        ThePort := PortId;
    end;

    procedure Doc(): Text
    begin
        exit(TheDoc);
    end;

    procedure PortId(): Integer
    begin
        exit(ThePort);
    end;
}

codeunit 62842 "LT XpD Runner"
{
    trigger OnRun()
    var
        Log: Codeunit "LT XpD Log";
        TB: Codeunit "Temp Blob";
        OS: OutStream;
        InS: InStream;
    begin
        TB.CreateOutStream(OS, TextEncoding::UTF8);
        OS.WriteText(Log.Doc());
        TB.CreateInStream(InS);
        Xmlport.Import(Log.PortId(), InS);
    end;
}

codeunit 62843 "LT XpD Helper"
{
    procedure DumpRows(): Text
    var
        Item: Record "LT XpD Item";
        Result: Text;
    begin
        if Item.FindSet() then
            repeat
                Result += Item.Code + '=' + Item.Name + ':' + Format(Item.Qty) + ':' + Format(Item.Amount, 0, 9) + ';';
            until Item.Next() = 0;
        exit(Result);
    end;

    // Wipes, commits one row S0, imports inside Codeunit.Run (a failed import is rolled back) and returns the outcome, the rows and the trigger trace.
    procedure Import(PortId: Integer; Doc: Text): Text
    var
        Item: Record "LT XpD Item";
        Log: Codeunit "LT XpD Log";
        Outcome: Text;
    begin
        Item.DeleteAll();
        Item.Code := 'S0';
        Item.Name := 's';
        Item.Insert();
        Commit();
        Log.Reset();
        Log.Setup(Doc, PortId);
        ClearLastError();
        if Codeunit.Run(Codeunit::"LT XpD Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## rows=' + DumpRows() + ' ## trace=' + Log.Dump());
    end;
}

xmlport 62870 "LT XpD Base3"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62871 "LT XpD P1"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62872 "LT XpD P2"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62873 "LT XpD P4"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
                fieldelement(Amount; Item.Amount) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62874 "LT XpD Lax3"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;
    UseLax = true;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62875 "LT XpD MzTable"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                MinOccurs = Zero;
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62876 "LT XpD MzCode"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; MinOccurs = Zero; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62877 "LT XpD MzName"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; MinOccurs = Zero; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62878 "LT XpD MzQty"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; MinOccurs = Zero; }
            }
        }
    }
}

xmlport 62879 "LT XpD XmlNm"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Wrapper)
        {
            XmlName = 'Items';
            NamespacePrefix = 'p';
            tableelement(Row; "LT XpD Item")
            {
                XmlName = 'Item';
                NamespacePrefix = 'p';
                fieldelement(Id; Row.Code) { XmlName = 'Code'; NamespacePrefix = 'p'; }
                fieldelement(Label; Row.Name) { XmlName = 'Name'; NamespacePrefix = 'p'; }
                fieldelement(Count; Row.Qty) { XmlName = 'Qty'; NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62880 "LT XpD TwoA"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 62881 "LT XpD TwoB"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'q'; }
            }
        }
    }
}

xmlport 62882 "LT XpD TwoC"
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
            tableelement(Item; "LT XpD Item")
            {
                NamespacePrefix = 'q';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'q'; }
            }
        }
    }
}

codeunit 62982 "LT XpD Import 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Base3_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibC_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><Code>R1</Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibC_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code>R2</Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibC_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><Code>R3</Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibC_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><Code>R4</Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibQ_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><Qty>1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibQ_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><Qty>2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibQ_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><Qty>3</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibQ_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><Qty>4</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibCQ_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><Code>R1</Code><Name xmlns="urn:xp">n1</Name><Qty>1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibCQ_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code>R2</Code><Name xmlns="urn:xp">n2</Name><Qty>2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibCQ_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><Code>R3</Code><Name xmlns="urn:xp">n3</Name><Qty>3</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Base3_F2_sibCQ_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62870, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><Code>R4</Code><Name xmlns="urn:xp">n4</Name><Qty>4</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><Item xmlns="urn:xp"><Code>R2</Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><p:Item><p:Code>R2</p:Code></p:Item><Item xmlns="urn:xp"><Code>R3</Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><p:Item><p:Code>R2</p:Code></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><p:Item><p:Code>R2</p:Code></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><p:Item><p:Code>R2</p:Code></p:Item><p:Item><p:Code>R3</p:Code></p:Item><Item xmlns="urn:xp"><Code>R4</Code></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure P1_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P1_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62871, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code></p:Item><p:Item><Code xmlns="urn:xp">R2</Code></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_sibC_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><Code>R1</Code><Name xmlns="urn:xp">n1</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_sibC_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><Code>R2</Code><Name xmlns="urn:xp">n2</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P2_F2_sibC_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62872, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name></p:Item><p:Item><Code>R3</Code><Name xmlns="urn:xp">n3</Name></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;
}

codeunit 62846 "LT XpD Import 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P4_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty><Amount>1</Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty><Amount>2</Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty><Amount>3</Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty><p:Amount>3</p:Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty><p:Amount>3</p:Amount></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty><Amount>4</Amount></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty><p:Amount>1</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty><p:Amount>2</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F4_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><Amount xmlns="urn:xp">1</Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Amount> is expected by Min Occurs value: Once. Element received: <Amount>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F4_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><Amount xmlns="urn:xp">2</Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Amount> is expected by Min Occurs value: Once. Element received: <Amount>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty><p:Amount>3</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty><p:Amount>3</p:Amount></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty><p:Amount>4</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibC_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><Code>R1</Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibC_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><Code>R2</Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty><p:Amount>2</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibQ_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><Qty>1</Qty><p:Amount>1</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibQ_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><Qty>2</Qty><p:Amount>2</p:Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibA_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty><Amount>1</Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibA_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty><Amount>2</Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibCQA_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><Code>R1</Code><Name xmlns="urn:xp">n1</Name><Qty>1</Qty><Amount>1</Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure P4_F2_sibCQA_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62873, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty><p:Amount>1</p:Amount></p:Item><p:Item><Code>R2</Code><Name xmlns="urn:xp">n2</Name><Qty>2</Qty><Amount>2</Amount></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;
}

codeunit 62847 "LT XpD Import 3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Lax3_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Item'' in namespace ''urn:xp'' as well as any element in namespace ''##other''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;R3=n3:3:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;R3=n3:3:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;R3=n3:3:0;R4=n4:4:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,T.OnInsert R4,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;R3=n3:3:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure Lax3_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62874, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'ok ## rows=R1=n1:1:0;R2=n2:2:0;R3=n3:3:0;R4=n4:4:0;S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,T.OnInsert R4,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzTable_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62875, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzCode_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62876, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;
}

codeunit 62848 "LT XpD Import 4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure MzName_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzName_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62877, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure MzQty_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62878, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F1_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F1_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F2_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F2_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F3_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F3_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F2_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNm_F2_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62879, '<p:Items xmlns:p="urn:xp"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;
}

codeunit 62849 "LT XpD Import 5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TwoA_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xp"><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><q:Name>n3</q:Name><p:Qty>3</p:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><q:Name>n3</q:Name><p:Qty>3</p:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F1_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><Code xmlns="urn:xp">R1</Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F1_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F1_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><Code xmlns="urn:xq">R1</Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code'' in namespace ''urn:xq''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F1_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><Code xmlns="urn:xq">R2</Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code'' in namespace ''urn:xq''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xp_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xp_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><q:Name>n3</q:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xq">n1</Name><p:Qty>1</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xq">n2</Name><p:Qty>2</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xq_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xq">n3</Name><p:Qty>3</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F2_xq_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><p:Qty>2</p:Qty></p:Item><p:Item><p:Code>R3</p:Code><q:Name>n3</q:Name><p:Qty>3</p:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xq">n4</Name><p:Qty>4</p:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F3_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F3_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F3_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><Qty xmlns="urn:xq">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xq''. List of possible elements expected: ''Qty'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoA_F3_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62880, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><q:Name>n1</q:Name><p:Qty>1</p:Qty></p:Item><p:Item><p:Code>R2</p:Code><q:Name>n2</q:Name><Qty xmlns="urn:xq">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xq''. List of possible elements expected: ''Qty'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;
}

codeunit 62983 "LT XpD Import 6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TwoB_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xp"><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><Item xmlns="urn:xp"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><Item xmlns="urn:xp"><p:Code>R3</p:Code><p:Name>n3</p:Name><q:Qty>3</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><q:Qty>3</q:Qty></p:Item><Item xmlns="urn:xp"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F1_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><Code xmlns="urn:xp">R1</Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F1_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><Code xmlns="urn:xp">R2</Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F1_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><Code xmlns="urn:xq">R1</Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code'' in namespace ''urn:xq''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F1_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><Code xmlns="urn:xq">R2</Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code'' in namespace ''urn:xq''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xp">n1</Name><q:Qty>1</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xp">n2</Name><q:Qty>2</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xp_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xp">n3</Name><q:Qty>3</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xp_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><q:Qty>3</q:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xp">n4</Name><q:Qty>4</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><Name xmlns="urn:xq">n1</Name><q:Qty>1</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xq''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><Name xmlns="urn:xq">n2</Name><q:Qty>2</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xq''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xq_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><p:Item><p:Code>R3</p:Code><Name xmlns="urn:xq">n3</Name><q:Qty>3</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xq''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F2_xq_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><q:Qty>2</q:Qty></p:Item><p:Item><p:Code>R3</p:Code><p:Name>n3</p:Name><q:Qty>3</q:Qty></p:Item><p:Item><p:Code>R4</p:Code><Name xmlns="urn:xq">n4</Name><q:Qty>4</q:Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xq''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F3_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xp">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F3_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xp">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F3_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><Qty xmlns="urn:xq">1</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoB_F3_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62881, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><p:Item><p:Code>R1</p:Code><p:Name>n1</p:Name><q:Qty>1</q:Qty></p:Item><p:Item><p:Code>R2</p:Code><p:Name>n2</p:Name><Qty xmlns="urn:xq">2</Qty></p:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;
}

codeunit 62851 "LT XpD Import 7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TwoC_T0_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xq"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T0_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xq"><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T0_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T1_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><Item xmlns="urn:xq"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T1_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><Item xmlns="urn:xq"><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T1_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T2_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><Item xmlns="urn:xq"><Code>R3</Code><Name>n3</Name><Qty>3</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T2_p()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><Item xmlns="urn:xq"><q:Code>R3</q:Code><q:Name>n3</q:Name><q:Qty>3</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T2_z()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><Item xmlns="urn:z"/></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T3_plain()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><q:Item><q:Code>R3</q:Code><q:Name>n3</q:Name><q:Qty>3</q:Qty></q:Item><Item xmlns="urn:xq"><Code>R4</Code><Name>n4</Name><Qty>4</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F1_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><Code xmlns="urn:xp">R1</Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Code'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F1_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><Code xmlns="urn:xp">R2</Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Code'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F1_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><Code xmlns="urn:xq">R1</Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F1_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><Code xmlns="urn:xq">R2</Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Code> is expected by Min Occurs value: Once. Element received: <Code>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><Name xmlns="urn:xp">n1</Name><q:Qty>1</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><Name xmlns="urn:xp">n2</Name><q:Qty>2</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xp_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><q:Item><q:Code>R3</q:Code><Name xmlns="urn:xp">n3</Name><q:Qty>3</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xp_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><q:Item><q:Code>R3</q:Code><q:Name>n3</q:Name><q:Qty>3</q:Qty></q:Item><q:Item><q:Code>R4</q:Code><Name xmlns="urn:xp">n4</Name><q:Qty>4</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><Name xmlns="urn:xq">n1</Name><q:Qty>1</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><Name xmlns="urn:xq">n2</Name><q:Qty>2</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xq_r2()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><q:Item><q:Code>R3</q:Code><Name xmlns="urn:xq">n3</Name><q:Qty>3</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F2_xq_r3()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></q:Item><q:Item><q:Code>R3</q:Code><q:Name>n3</q:Name><q:Qty>3</q:Qty></q:Item><q:Item><q:Code>R4</q:Code><Name xmlns="urn:xq">n4</Name><q:Qty>4</q:Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,T.OnInsert R2,T.OnInsert R3,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F3_xp_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><Qty xmlns="urn:xp">1</Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F3_xp_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><Qty xmlns="urn:xp">2</Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xq'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F3_xq_r0()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><Qty xmlns="urn:xq">1</Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_F3_xq_r1()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><q:Item><q:Code>R2</q:Code><q:Name>n2</q:Name><Qty xmlns="urn:xq">2</Qty></q:Item></p:Items>'));
        Observer.Expect('import', 'error:The Element <Qty> is expected by Min Occurs value: Once. Element received: <Qty>.|XmlPortMetadata ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T0_plain_xp()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xp"><Code>R1</Code><Name>n1</Name><Qty>1</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T0_p_xp()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><Item xmlns="urn:xp"><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T1_plain_xp()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><Item xmlns="urn:xp"><Code>R2</Code><Name>n2</Name><Qty>2</Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoC_T1_p_xp()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpD Helper";
    begin
        Observer.Observe('import', H.Import(62882, '<p:Items xmlns:p="urn:xp" xmlns:q="urn:xq"><q:Item><q:Code>R1</q:Code><q:Name>n1</q:Name><q:Qty>1</q:Qty></q:Item><Item xmlns="urn:xp"><q:Code>R2</q:Code><q:Name>n2</q:Name><q:Qty>2</q:Qty></Item></p:Items>'));
        Observer.Expect('import', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0; ## trace=T.OnInsert R1,');
        Observer.Verify();
    end;
}

