// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Facts: XmlPort import with NamespacePrefix = '' and optional elements (MinOccurs = Zero): each optional element
// present, left out and empty. T: '' on the table element only, Namespaces has a "" entry. E: as T with '' on every node
// below the root. N: no Namespaces, '' on every node below the root.
// Each Outcome is "<result> # <triggers in order> # <stored rows>".
// BC versions: 27-29

codeunit 66879 "LT NZ Import Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Buffer: Record "LT NZ Buf" temporary;
        Assert: Codeunit Assert;

    local procedure Document(Place: Text; Id: Text; OptT: Text; OptN: Text; Leaf: Text; Box: Text; Sub: Text): Text
    var
        Body: Text;
    begin
        Body := '<Req>' + Id + OptT + OptN + Leaf + Box + Sub + '<Tail>z</Tail></Req>';
        if Place = 'N' then
            exit('<Root>' + Body + '</Root>');
        exit('<p:Root xmlns="urn:lt-nz-e" xmlns:p="urn:lt-nz">' + Body + '</p:Root>');
    end;

    local procedure Import(Place: Text; Doc: Text): Text
    var
        Row: Record "LT NZ Row";
        Sub: Record "LT NZ Sub";
        PortT: XmlPort "LT NZ Import T";
        PortE: XmlPort "LT NZ Import E";
        PortN: XmlPort "LT NZ Import N";
        OutS: OutStream;
        InS: InStream;
        Outcome: Text;
        Seen: Text;
        Rows: Text;
    begin
        Row.DeleteAll();
        Sub.DeleteAll();
        Commit();
        Clear(Buffer);
        Buffer.Body.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Doc);
        Buffer.Body.CreateInStream(InS, TextEncoding::UTF8);
        ClearLastError();
        case Place of
            'T':
                begin
                    PortT.SetSource(InS);
                    if TryT(PortT) then
                        Outcome := 'ok';
                    Seen := PortT.Got();
                end;
            'E':
                begin
                    PortE.SetSource(InS);
                    if TryE(PortE) then
                        Outcome := 'ok';
                    Seen := PortE.Got();
                end;
            'N':
                begin
                    PortN.SetSource(InS);
                    if TryN(PortN) then
                        Outcome := 'ok';
                    Seen := PortN.Got();
                end;
        end;
        if Outcome = '' then
            Outcome := GetLastErrorCode() + ': ' + GetLastErrorText();
        if Row.FindSet() then
            repeat
                Rows += '(Row ' + Format(Row.Id) + ':' + Row.T + ':' + Format(Row.N) + ')';
            until Row.Next() = 0;
        if Sub.FindSet() then
            repeat
                Rows += '(Sub ' + Format(Sub.Id) + ':' + Format(Sub.No) + ':' + Sub.V + ')';
            until Sub.Next() = 0;
        exit(Outcome + ' # ' + Seen + ' # ' + Rows);
    end;

    [TryFunction]
    local procedure TryT(var Port: XmlPort "LT NZ Import T")
    begin
        Port.Import();
    end;

    [TryFunction]
    local procedure TryE(var Port: XmlPort "LT NZ Import E")
    begin
        Port.Import();
    end;

    [TryFunction]
    local procedure TryN(var Port: XmlPort "LT NZ Import N")
    begin
        Port.Import();
    end;

    local procedure Cell(Place: Text; Name: Text): Text
    var
        Id: Text;
        OptT: Text;
        OptN: Text;
        Leaf: Text;
        Box: Text;
        Sub: Text;
    begin
        Id := '<Id>1</Id>';
        OptT := '<OptT>t</OptT>';
        OptN := '<OptN>5</OptN>';
        Leaf := '<Leaf>l</Leaf>';
        Box := '<Box><Inner>i</Inner></Box>';
        Sub := '<Sub><No>1</No><V>v</V></Sub>';
        case Name of
            'MissOptT':
                OptT := '';
            'MissOptN':
                OptN := '';
            'MissLeaf':
                Leaf := '';
            'MissBox':
                Box := '';
            'MissSub':
                Sub := '';
            'MissSubV':
                Sub := '<Sub><No>1</No></Sub>';
            'MissAll':
                begin
                    OptT := '';
                    OptN := '';
                    Leaf := '';
                    Box := '';
                    Sub := '';
                end;
            'EmptyOptT':
                OptT := '<OptT />';
            'EmptyOptN':
                OptN := '<OptN />';
            'EmptyLeaf':
                Leaf := '<Leaf />';
            'EmptyBox':
                Box := '<Box />';
            'EmptyInner':
                Box := '<Box><Inner /></Box>';
            'EmptySub':
                Sub := '<Sub />';
            'EmptySubV':
                Sub := '<Sub><No>1</No><V /></Sub>';
            'TwoSubs':
                Sub := '<Sub><No>1</No><V>v</V></Sub><Sub><No>2</No></Sub>';
            'OtherNamespaceLeaf':
                Leaf := '<q:Leaf xmlns:q="urn:lt-nz">l</q:Leaf>';
        end;
        exit(Import(Place, Document(Place, Id, OptT, OptN, Leaf, Box, Sub)));
    end;

    // The three ports give the same outcome for these cells.
    local procedure Same(Name: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell('T', Name), 'T');
        Assert.AreEqual(Expected, Cell('E', Name), 'E');
        Assert.AreEqual(Expected, Cell('N', Name), 'N');
    end;

    [Test]
    procedure AllElementsPresent()
    begin
        Same('All', 'ok # [Leaf=l][Inner=i][Sub=1:v][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)');
    end;

    [Test]
    procedure TextFieldElementMissing()
    begin
        Same('MissOptT', 'ok # [Leaf=l][Inner=i][Sub=1:v][Tail=z][Req=1::5] # (Row 1::5)(Sub 1:1:v)');
    end;

    [Test]
    procedure IntegerFieldElementMissing()
    begin
        Same('MissOptN', 'ok # [Leaf=l][Inner=i][Sub=1:v][Tail=z][Req=1:t:0] # (Row 1:t:0)(Sub 1:1:v)');
    end;

    [Test]
    procedure LeafTextElementMissing()
    begin
        Same('MissLeaf', 'ok # [Inner=i][Sub=1:v][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)');
    end;

    [Test]
    procedure ContainerTextElementMissing()
    begin
        Same('MissBox', 'ok # [Leaf=l][Sub=1:v][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)');
    end;

    [Test]
    procedure TableElementMissing()
    begin
        Same('MissSub', 'ok # [Leaf=l][Inner=i][Tail=z][Req=1:t:5] # (Row 1:t:5)');
    end;

    [Test]
    procedure FieldElementInTableElementMissing()
    begin
        Same('MissSubV', 'ok # [Leaf=l][Inner=i][Sub=1:][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:)');
    end;

    [Test]
    procedure EveryOptionalElementMissing()
    begin
        Same('MissAll', 'ok # [Tail=z][Req=1::0] # (Row 1::0)');
    end;

    [Test]
    procedure TextFieldElementEmpty()
    begin
        Same('EmptyOptT', 'ok # [Leaf=l][Inner=i][Sub=1:v][Tail=z][Req=1::5] # (Row 1::5)(Sub 1:1:v)');
    end;

    [Test]
    procedure IntegerFieldElementEmpty()
    begin
        Same('EmptyOptN', 'ok # [Leaf=l][Inner=i][Sub=1:v][Tail=z][Req=1:t:0] # (Row 1:t:0)(Sub 1:1:v)');
    end;

    [Test]
    procedure LeafTextElementEmpty()
    begin
        Same('EmptyLeaf', 'ok # [Leaf=][Leaf=][Inner=i][Sub=1:v][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)');
    end;

    [Test]
    procedure ContainerTextElementEmpty()
    begin
        Same('EmptyBox', 'ok # [Leaf=l][Sub=1:v][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)');
    end;

    [Test]
    procedure LeafInContainerEmpty()
    begin
        Same('EmptyInner', 'ok # [Leaf=l][Inner=][Inner=][Sub=1:v][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)');
    end;

    [Test]
    procedure TableElementEmptyTableElementBlank()
    begin
        Assert.AreEqual('XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Sub'' in namespace ''urn:lt-nz-e'' has incomplete content. List of possible elements expected: ''No'' in namespace ''urn:lt-nz-e''. # [Leaf=l][Inner=i] # ', Cell('T', 'EmptySub'), 'T');
    end;

    [Test]
    procedure TableElementEmptyAllBlank()
    begin
        Assert.AreEqual('XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Sub'' in namespace ''urn:lt-nz-e'' has incomplete content. List of possible elements expected: ''No'' in namespace ''urn:lt-nz-e''. # [Leaf=l][Inner=i] # ', Cell('E', 'EmptySub'), 'E');
    end;

    [Test]
    procedure TableElementEmptyNoNamespaces()
    begin
        Assert.AreEqual('XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Sub'' has incomplete content. List of possible elements expected: ''No''. # [Leaf=l][Inner=i] # ', Cell('N', 'EmptySub'), 'N');
    end;

    [Test]
    procedure FieldElementInTableElementEmpty()
    begin
        Same('EmptySubV', 'ok # [Leaf=l][Inner=i][Sub=1:][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:)');
    end;

    [Test]
    procedure TableElementTwoRows()
    begin
        Same('TwoSubs', 'ok # [Leaf=l][Inner=i][Sub=1:v][Sub=2:][Tail=z][Req=1:t:5] # (Row 1:t:5)(Sub 1:1:v)(Sub 1:2:)');
    end;

    [Test]
    procedure LeafInOtherNamespaceTableElementBlank()
    begin
        Assert.AreEqual('XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Req'' in namespace ''urn:lt-nz-e'' has invalid child element ''Leaf'' in namespace ''urn:lt-nz''. List of possible elements expected: ''Leaf, Box, Sub, Tail'' in namespace ''urn:lt-nz-e''. #  # ', Cell('T', 'OtherNamespaceLeaf'), 'T');
    end;

    [Test]
    procedure LeafInOtherNamespaceAllBlank()
    begin
        Assert.AreEqual('XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Req'' in namespace ''urn:lt-nz-e'' has invalid child element ''Leaf'' in namespace ''urn:lt-nz''. List of possible elements expected: ''Leaf, Box, Sub, Tail'' in namespace ''urn:lt-nz-e''. #  # ', Cell('E', 'OtherNamespaceLeaf'), 'E');
    end;

    [Test]
    procedure LeafInOtherNamespaceNoNamespaces()
    begin
        Assert.AreEqual('XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Req'' has invalid child element ''Leaf'' in namespace ''urn:lt-nz''. List of possible elements expected: ''Leaf, Box, Sub, Tail''. #  # ', Cell('N', 'OtherNamespaceLeaf'), 'N');
    end;
}

codeunit 66881 "LT NZ Envelope Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Buffer: Record "LT NZ Buf" temporary;
        Assert: Codeunit Assert;

    local procedure One(XmlPortId: Integer; Open: Text; Close: Text): Text
    var
        Row: Record "LT NZ Row";
        Sub: Record "LT NZ Sub";
        OutS: OutStream;
        InS: InStream;
    begin
        Row.DeleteAll();
        Sub.DeleteAll();
        Commit();
        Clear(Buffer);
        Buffer.Body.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Open + '<Req><Id>1</Id><OptT>t</OptT><Tail>z</Tail></Req>' + Close);
        Buffer.Body.CreateInStream(InS, TextEncoding::UTF8);
        ClearLastError();
        if TryImport(XmlPortId, InS) then
            exit('ok ' + Format(Row.Count()));
        exit(GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryImport(XmlPortId: Integer; var InS: InStream)
    begin
        Xmlport.Import(XmlPortId, InS);
    end;

    // Six documents: prefixed root only; root uri as default; "" uri as default and prefixed root; "" uri as default;
    // root uri as default and declared as p; no namespace.
    local procedure All(XmlPortId: Integer): Text
    begin
        exit(StrSubstNo('1=%1 # 2=%2 # 3=%3 # 4=%4 # 5=%5 # 6=%6',
            One(XmlPortId, '<p:Root xmlns:p="urn:lt-nz">', '</p:Root>'),
            One(XmlPortId, '<Root xmlns="urn:lt-nz">', '</Root>'),
            One(XmlPortId, '<p:Root xmlns="urn:lt-nz-e" xmlns:p="urn:lt-nz">', '</p:Root>'),
            One(XmlPortId, '<Root xmlns="urn:lt-nz-e">', '</Root>'),
            One(XmlPortId, '<Root xmlns="urn:lt-nz" xmlns:p="urn:lt-nz">', '</Root>'),
            One(XmlPortId, '<Root>', '</Root>')));
    end;

    local procedure WithBlankEntry(): Text
    begin
        exit('1=Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:lt-nz'' has invalid child element ''Req''. List of possible elements expected: ''Req'' in namespace ''urn:lt-nz-e''. # 2=The element <Root> cannot be found in the object description. # 3=ok 1 # 4=Imported XML cannot validate with the schema: The ''urn:lt-nz-e:Root'' element is not declared. # 5=The element <Root> cannot be found in the object description. # 6=The element <Root> cannot be found in the object description.');
    end;

    [Test]
    procedure DocumentsReadWithBlankEntryTableElementBlank()
    begin
        Assert.AreEqual(WithBlankEntry(), All(66896), 'T');
    end;

    [Test]
    procedure DocumentsReadWithBlankEntryAllBlank()
    begin
        Assert.AreEqual(WithBlankEntry(), All(66897), 'E');
    end;

    [Test]
    procedure DocumentsReadWithoutNamespaces()
    begin
        Assert.AreEqual('1=The element <Root> cannot be found in the object description. # 2=The element <Root> cannot be found in the object description. # 3=The element <Root> cannot be found in the object description. # 4=The element <Root> cannot be found in the object description. # 5=The element <Root> cannot be found in the object description. # 6=ok 1', All(66902), 'N');
    end;

    [Test]
    procedure BlankPrefixWithoutBlankEntryReadsNothing()
    var
        Expected: Text;
    begin
        Expected := 'The prefix  is not defined in the Namespaces property of the XMLPort.';
        Assert.AreEqual(StrSubstNo('1=%1 # 2=%1 # 3=%1 # 4=%1 # 5=%1 # 6=%1', Expected), All(66903), 'P');
    end;
}
