// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacestypexml-document/
// Scope: in-scope (XmlNamespaceManager NOT available in Cloud, but namespace handling via XmlElement methods IS available)
// Fixtures used: None
// Note: XmlNamespaceManager is OnPrem-only; this codeunit tests namespace-aware XML parsing without the manager type

codeunit 57087 "Test Xml NamespaceMa LocalName"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNamespace_DefaultNamespace_LocalNameUnchanged()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        Initialize();
        XmlDocument.ReadFrom('<root xmlns="http://default"/>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - LocalName must not include default namespace prefix
        Assert.AreEqual('root', XElem.LocalName(), 'LocalName must be "root" (unchanged by default namespace)');
        Assert.AreEqual('http://default', XElem.NamespaceUri(), 'NamespaceUri must return default namespace "http://default"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
