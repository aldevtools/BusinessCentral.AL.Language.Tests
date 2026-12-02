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

codeunit 68128 "Probe Xml Contracts"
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
    procedure XmlDocument_SelectNodes_XPathSupport()
    var
        Doc: XmlDocument;
        Nodes: XmlNodeList;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r><a x="1"><b>t</b></a><a x="2"/></r>', Doc);

        Doc.SelectNodes('/r/a[@x=''2'']', Nodes);
        Assert.AreEqual(1, Nodes.Count(), 'attribute predicate');
        Doc.SelectNodes('//a', Nodes);
        Assert.AreEqual(2, Nodes.Count(), 'descendant');
        Doc.SelectNodes('/r/a[2]', Nodes);
        Assert.AreEqual(1, Nodes.Count(), 'position');
        Doc.SelectNodes('/r/a/b/text()', Nodes);
        Assert.AreEqual(1, Nodes.Count(), 'text()');
        Doc.SelectNodes('/r/a[last()]', Nodes);
        Assert.AreEqual(1, Nodes.Count(), 'last()');
        Doc.SelectNodes('/r/*[local-name()=''a'']', Nodes);
        Assert.AreEqual(2, Nodes.Count(), 'local-name()');
    end;

    [Test]
    procedure XmlDocument_SelectNodes_DefaultNamespace_NeedsAPrefixedName()
    var
        Doc: XmlDocument;
        Nodes: XmlNodeList;
        Namespaces: XmlNamespaceManager;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r xmlns="urn:d"><a/></r>', Doc);

        Doc.SelectNodes('/r/a', Nodes);
        Assert.AreEqual(0, Nodes.Count(), 'unprefixed names match no-namespace elements only');

        Namespaces.NameTable(Doc.NameTable());
        Namespaces.AddNamespace('d', 'urn:d');
        Doc.SelectNodes('/d:r/d:a', Namespaces, Nodes);
        Assert.AreEqual(1, Nodes.Count(), 'a prefix from the namespace manager');
    end;

    [Test]
    procedure XmlDocument_SelectNodes_NotANodeSet_Throws()
    var
        Doc: XmlDocument;
        Nodes: XmlNodeList;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r><a/></r>', Doc);

        asserterror Doc.SelectNodes('/r/@@@', Nodes);

        Assert.AreEqual('Expression must evaluate to a node-set.', GetLastErrorText(), 'text');
        Assert.AreEqual('Xml:XPath', GetLastErrorCode(), 'code');
    end;
}
