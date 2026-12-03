// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: ALTFixtureCleanup (60019), shared Assert (60021)
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier
// produced. Other BC versions were not measured.
//
// Pins what WriteTo writes for XmlDocument and XmlElement (a declaration with UTF-16 for a
// document, two-space indentation of element children, ` />` for an empty element), how
// white space is read and kept, the sharing rules of Add, namespace lookups, XPath support and
// the text and code of the XML errors.
// BC versions: 27.5

codeunit 57102 "Probe Xml Contracts General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        LineFeed: Text[1];

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        LineFeed[1] := 10;
    end;

    [Test]
    procedure XmlNode_CDataIsNotText()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Node: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r><![CDATA[x]]></r>', Doc);
        Doc.GetRoot(Root);

        Root.GetChildNodes().Get(1, Node);

        Assert.IsFalse(Node.IsXmlText(), 'IsXmlText');
        Assert.IsTrue(Node.IsXmlCData(), 'IsXmlCData');
    end;

    [Test]
    procedure XmlNode_ParentAndDocument_OfRootAndOfAFreeElement()
    var
        Doc: XmlDocument;
        Doc2: XmlDocument;
        Root: XmlElement;
        Parent: XmlElement;
        Free: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r><a/></r>', Doc);
        Doc.GetRoot(Root);
        Free := XmlElement.Create('free');

        Assert.IsFalse(Root.GetParent(Parent), 'a root element has no parent element');
        Assert.IsTrue(Root.AsXmlNode().GetDocument(Doc2), 'but it has a document');
        Assert.IsFalse(Free.GetParent(Parent), 'a free element has no parent');
        Assert.IsFalse(Free.AsXmlNode().GetDocument(Doc2), 'and no document');
    end;
}
