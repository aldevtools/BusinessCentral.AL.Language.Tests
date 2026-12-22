// BC Documentation: https://learn.microsoft.com/en-us/dotnet/api/system.xml.xmlnode.innertext
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunit 99060
// Probe: al-runner pull request 10197 (issue 10182), review matrix. Some System.Xml classes override a property with a setter only and
//   inherit the getter from System.Xml.XmlNode: XmlAttribute.InnerText, XmlAttribute.InnerXml and XmlDocument.InnerText (a .NET 8 scan
//   of the framework found no other System.Xml member of this shape). BC reads each of them:
//   - in property form (Node.InnerText) and in call form (Node.InnerText()),
//   - on a variable declared as the runtime type (XmlAttribute, XmlDocument, XmlDataDocument) and on one declared as XmlNode,
//   - and the value is the most-derived one: InnerText of an attribute is the unescaped value, InnerXml the escaped one.
//   Writes through the own setter (property form and call form, on an XmlNode variable) and reads after them are measured too, with
//   controls that have their own getter (XmlAttribute.Value, XmlElement.InnerText and InnerXml).
// BC versions: 27, 28, 29
dotnet
{
    assembly("System.Xml")
    {
        type("System.Xml.XmlDocument"; LtSoXDoc) { }
        type("System.Xml.XmlNode"; LtSoXNode) { }
        type("System.Xml.XmlAttribute"; LtSoXAttr) { }
    }
    assembly("System.Data")
    {
        type("System.Xml.XmlDataDocument"; LtSoXDataDoc) { }
    }
}

codeunit 99060 "LT DotNet Xml SetterOnly Read"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure LoadCube(var Doc: DotNet LtSoXDoc)
    begin
        Doc := Doc.XmlDocument();
        Doc.LoadXml('<Cube currency="A&amp;B" rate="1.08"><Rate>1.08</Rate><X>a&amp;b</X></Cube>');
    end;

    [Test]
    procedure AttrInnerText_AttrVariable_Reads()
    var
        Doc: DotNet LtSoXDoc;
        Attr: DotNet LtSoXAttr;
    begin
        LoadCube(Doc);
        Attr := Doc.SelectSingleNode('/Cube/@currency');
        Observer.Observe('property', Attr.InnerText);
        Observer.Observe('call', Attr.InnerText());
        Observer.Expect('property', 'A&B');
        Observer.Expect('call', 'A&B');
        Observer.Verify();
    end;

    [Test]
    procedure AttrInnerText_NodeVariable_Reads()
    var
        Doc: DotNet LtSoXDoc;
        Node: DotNet LtSoXNode;
    begin
        LoadCube(Doc);
        Node := Doc.SelectSingleNode('/Cube/@currency');
        Observer.Observe('property', Node.InnerText);
        Observer.Observe('call', Node.InnerText());
        Observer.Expect('property', 'A&B');
        Observer.Expect('call', 'A&B');
        Observer.Verify();
    end;

    [Test]
    procedure AttrInnerXml_AttrVariable_Reads()
    var
        Doc: DotNet LtSoXDoc;
        Attr: DotNet LtSoXAttr;
    begin
        LoadCube(Doc);
        Attr := Doc.SelectSingleNode('/Cube/@currency');
        Observer.Observe('property', Attr.InnerXml);
        Observer.Observe('call', Attr.InnerXml());
        Observer.Expect('property', 'A&amp;B');
        Observer.Expect('call', 'A&amp;B');
        Observer.Verify();
    end;

    [Test]
    procedure AttrInnerXml_NodeVariable_Reads()
    var
        Doc: DotNet LtSoXDoc;
        Node: DotNet LtSoXNode;
    begin
        LoadCube(Doc);
        Node := Doc.SelectSingleNode('/Cube/@currency');
        Observer.Observe('property', Node.InnerXml);
        Observer.Observe('call', Node.InnerXml());
        Observer.Expect('property', 'A&amp;B');
        Observer.Expect('call', 'A&amp;B');
        Observer.Verify();
    end;

    [Test]
    procedure DocInnerText_DocVariable_Reads()
    var
        Doc: DotNet LtSoXDoc;
    begin
        LoadCube(Doc);
        Observer.Observe('property', Doc.InnerText);
        Observer.Observe('call', Doc.InnerText());
        Observer.Expect('property', '1.08a&b');
        Observer.Expect('call', '1.08a&b');
        Observer.Verify();
    end;

    [Test]
    procedure DocInnerText_NodeVariable_Reads()
    var
        Doc: DotNet LtSoXDoc;
        Node: DotNet LtSoXNode;
    begin
        LoadCube(Doc);
        Node := Doc;
        Observer.Observe('property', Node.InnerText);
        Observer.Observe('call', Node.InnerText());
        Observer.Expect('property', '1.08a&b');
        Observer.Expect('call', '1.08a&b');
        Observer.Verify();
    end;

    [Test]
    procedure DataDocInnerText_DataDocVariable_Reads()
    var
        Doc: DotNet LtSoXDataDoc;
    begin
        Doc := Doc.XmlDataDocument();
        Doc.LoadXml('<Cube><Rate>1.08</Rate><X>a&amp;b</X></Cube>');
        Observer.Observe('property', Doc.InnerText);
        Observer.Observe('call', Doc.InnerText());
        Observer.Expect('property', '1.08a&b');
        Observer.Expect('call', '1.08a&b');
        Observer.Verify();
    end;

    [Test]
    procedure OwnGetter_Controls_Read()
    var
        Doc: DotNet LtSoXDoc;
        Attr: DotNet LtSoXAttr;
        Node: DotNet LtSoXNode;
    begin
        LoadCube(Doc);
        Attr := Doc.SelectSingleNode('/Cube/@currency');
        Observer.Observe('attr value', Attr.Value);
        Node := Doc.SelectSingleNode('/Cube/X');
        Observer.Observe('element innertext', Node.InnerText);
        Observer.Observe('element innerxml', Node.InnerXml);
        Observer.Expect('attr value', 'A&B');
        Observer.Expect('element innertext', 'a&b');
        Observer.Expect('element innerxml', 'a&amp;b');
        Observer.Verify();
    end;

    [Test]
    procedure AttrInnerText_NodeVariable_WriteThenRead()
    var
        Doc: DotNet LtSoXDoc;
        Node: DotNet LtSoXNode;
        Attr: DotNet LtSoXAttr;
    begin
        LoadCube(Doc);
        Node := Doc.SelectSingleNode('/Cube/@currency');
        Node.InnerText := 'C<D';
        Observer.Observe('after property write', Node.InnerText);
        Node.InnerText('E&F');
        Observer.Observe('after call write', Node.InnerText());
        Attr := Doc.SelectSingleNode('/Cube/@currency');
        Observer.Observe('value', Attr.Value);
        Observer.Observe('innerxml', Attr.InnerXml);
        Observer.Expect('after property write', 'C<D');
        Observer.Expect('after call write', 'E&F');
        Observer.Expect('value', 'E&F');
        Observer.Expect('innerxml', 'E&amp;F');
        Observer.Verify();
    end;

    [Test]
    procedure AttrInnerXml_AttrVariable_WriteThenRead()
    var
        Doc: DotNet LtSoXDoc;
        Attr: DotNet LtSoXAttr;
    begin
        LoadCube(Doc);
        Attr := Doc.SelectSingleNode('/Cube/@currency');
        Attr.InnerXml := 'G&amp;H';
        Observer.Observe('innertext', Attr.InnerText);
        Observer.Observe('innerxml', Attr.InnerXml);
        Observer.Expect('innertext', 'G&H');
        Observer.Expect('innerxml', 'G&amp;H');
        Observer.Verify();
    end;
}
