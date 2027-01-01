// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Facts: XmlPort export with NamespacePrefix = '' and optional elements (MinOccurs = Zero): field elements, text elements
// (leaf and container) and a table element. Port suffixes: see XpOptNsExportPorts.al. Lines are shown as |, without
// indentation and without the XML declaration.
// BC versions: 27-29

codeunit 66878 "LT NZ Export Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Buffer: Record "LT NZ Buf" temporary;
        Assert: Codeunit Assert;

    local procedure Setup(Filled: Boolean; Rows: Integer)
    var
        Row: Record "LT NZ Row";
        Sub: Record "LT NZ Sub";
        i: Integer;
    begin
        Row.DeleteAll();
        Sub.DeleteAll();
        Row.Id := 1;
        if Filled then begin
            Row.T := 'first';
            Row.N := 7;
            Row.D := DMY2Date(5, 3, 2026);
            Row.M := 'mid';
            Row.L := 'last';
        end;
        Row.Insert();
        for i := 1 to Rows do begin
            Sub.Id := 1;
            Sub.No := i;
            if i = 1 then
                Sub.V := 'v'
            else
                Sub.V := '';
            Sub.Insert();
        end;
    end;

    local procedure Check(XmlPortId: Integer; Expected: Text)
    var
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        Clear(Buffer);
        Buffer.Body.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        Buffer.Body.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            if CopyStr(Line, 1, 5) <> '<?xml' then
                Result += DelChr(Line, '<', ' ') + '|';
        end;
        Assert.AreEqual(Expected, Result, 'exported document');
    end;

    [Test]
    procedure FieldsFilledTableElementBlank()
    begin
        Setup(true, 0);
        Check(66881, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<First>first</First>|<Num>7</Num>|<Day>03/05/26</Day>|<Mid>mid</Mid>|<Last>last</Last>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure FieldsEmptyTableElementBlank()
    begin
        Setup(false, 0);
        Check(66881, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<First />|<Num>0</Num>|<Day />|<Mid />|<Last />|</Req>|</p:Root>|');
    end;

    [Test]
    procedure FieldsFilledAllBlank()
    begin
        Setup(true, 0);
        Check(66882, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<First>first</First>|<Num>7</Num>|<Day>03/05/26</Day>|<Mid>mid</Mid>|<Last>last</Last>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure FieldsEmptyAllBlank()
    begin
        Setup(false, 0);
        Check(66882, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<First />|<Num>0</Num>|<Day />|<Mid />|<Last />|</Req>|</p:Root>|');
    end;

    [Test]
    procedure FieldsWithDefaultNamespaceUsed()
    begin
        Setup(true, 0);
        Check(66883, '<Root xmlns:p="urn:lt-nz" xmlns="urn:lt-nz">|<Req xmlns="urn:lt-nz-d">|<First>first</First>|<Num>7</Num>|<Day>03/05/26</Day>|<Mid>mid</Mid>|<Last>last</Last>|</Req>|</Root>|');
    end;

    [Test]
    procedure FieldsEmptyWithBlankEntry()
    begin
        Setup(false, 0);
        Check(66884, '<Root xmlns:p="urn:lt-nz" xmlns="urn:lt-nz">|<Req>|<First />|<Num>0</Num>|<Day />|<Mid />|<Last />|</Req>|</Root>|');
    end;

    [Test]
    procedure TextsTableElementBlank()
    begin
        Setup(true, 0);
        Check(66885, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Filled>x</Filled>|<Empty />|<Box>|<Inner>i</Inner>|</Box>|<EmptyBox />|</Req>|</p:Root>|');
    end;

    [Test]
    procedure TextsAllBlank()
    begin
        Setup(true, 0);
        Check(66886, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Filled>x</Filled>|<Empty />|<Box>|<Inner>i</Inner>|</Box>|<EmptyBox />|</Req>|</p:Root>|');
    end;

    [Test]
    procedure TextsNoneBlank()
    begin
        Setup(true, 0);
        Check(66887, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Filled>x</Filled>|<Empty />|<Box>|<Inner>i</Inner>|</Box>|<EmptyBox />|</Req>|</p:Root>|');
    end;

    [Test]
    procedure TextsWithDefaultNamespaceUsed()
    begin
        Setup(true, 0);
        Check(66888, '<Root xmlns:p="urn:lt-nz" xmlns="urn:lt-nz">|<Req xmlns="urn:lt-nz-d">|<Filled>x</Filled>|<Empty />|<Box>|<Inner>i</Inner>|</Box>|<EmptyBox />|</Req>|</Root>|');
    end;

    [Test]
    procedure TextsWithBlankEntry()
    begin
        Setup(true, 0);
        Check(66889, '<Root xmlns:p="urn:lt-nz" xmlns="urn:lt-nz">|<Req>|<Filled>x</Filled>|<Empty />|<Box>|<Inner>i</Inner>|</Box>|<EmptyBox />|</Req>|</Root>|');
    end;

    [Test]
    procedure NestedTableElementNoRow()
    begin
        Setup(true, 0);
        Check(66890, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Id>1</Id>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure NestedTableElementOneRow()
    begin
        Setup(true, 1);
        Check(66890, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Id>1</Id>|<Sub>|<No>1</No>|<V>v</V>|</Sub>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure NestedTableElementTwoRows()
    begin
        Setup(true, 2);
        Check(66890, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Id>1</Id>|<Sub>|<No>1</No>|<V>v</V>|</Sub>|<Sub>|<No>2</No>|<V />|</Sub>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure NestedAllBlankNoRow()
    begin
        Setup(true, 0);
        Check(66891, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Id>1</Id>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure NestedAllBlankTwoRows()
    begin
        Setup(true, 2);
        Check(66891, '<p:Root xmlns:p="urn:lt-nz">|<Req>|<Id>1</Id>|<Sub>|<No>1</No>|<V>v</V>|</Sub>|<Sub>|<No>2</No>|<V />|</Sub>|</Req>|</p:Root>|');
    end;

    [Test]
    procedure NestedWithDefaultNamespaceUsed()
    begin
        Setup(true, 2);
        Check(66892, '<Root xmlns:p="urn:lt-nz" xmlns="urn:lt-nz">|<Req xmlns="urn:lt-nz-d">|<Id>1</Id>|<Sub>|<No>1</No>|<V>v</V>|</Sub>|<Sub>|<No>2</No>|<V />|</Sub>|</Req>|</Root>|');
    end;

    [Test]
    procedure NestedWithBlankEntry()
    begin
        Setup(true, 2);
        Check(66893, '<Root xmlns:p="urn:lt-nz" xmlns="urn:lt-nz">|<Req>|<Id>1</Id>|<Sub>|<No>1</No>|<V>v</V>|</Sub>|<Sub>|<No>2</No>|<V />|</Sub>|</Req>|</Root>|');
    end;

    [Test]
    procedure UnderRootNoRow()
    begin
        Setup(true, 0);
        Check(66894, '<p:Root xmlns:p="urn:lt-nz" />|');
    end;

    [Test]
    procedure UnderRootTwoRows()
    begin
        Setup(true, 2);
        Check(66894, '<p:Root xmlns:p="urn:lt-nz">|<Sub>|<No>1</No>|<V>v</V>|</Sub>|<Sub>|<No>2</No>|<V />|</Sub>|</p:Root>|');
    end;

    [Test]
    procedure UnderRootAllBlankNoRow()
    begin
        Setup(true, 0);
        Check(66895, '<p:Root xmlns:p="urn:lt-nz" />|');
    end;

    [Test]
    procedure UnderRootAllBlankTwoRows()
    begin
        Setup(true, 2);
        Check(66895, '<p:Root xmlns:p="urn:lt-nz">|<Sub>|<No>1</No>|<V>v</V>|</Sub>|<Sub>|<No>2</No>|<V />|</Sub>|</p:Root>|');
    end;
}
