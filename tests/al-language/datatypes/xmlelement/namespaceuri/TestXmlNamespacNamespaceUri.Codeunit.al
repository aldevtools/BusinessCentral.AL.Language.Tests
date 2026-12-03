// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacestypexml-document/
// Scope: in-scope (XmlNamespaceManager NOT available in Cloud, but namespace handling via XmlElement methods IS available)
// Fixtures used: None
// Note: XmlNamespaceManager is OnPrem-only; this codeunit tests namespace-aware XML parsing without the manager type

codeunit 57084 "Test Xml Namespac NamespaceUri"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNamespace_NamespaceUri_AvailableOnElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        NS: Text;
    begin
        // ARRANGE & ACT
        Initialize();
        XmlDocument.ReadFrom('<ns:root xmlns:ns="http://test.com"/>', XDoc);
        XDoc.GetRoot(XElem);
        NS := XElem.NamespaceUri();

        // ASSERT - NamespaceUri must return the declared namespace
        Assert.AreEqual('http://test.com', NS, 'XmlElement.NamespaceUri() must return "http://test.com"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
