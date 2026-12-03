// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacestypexml-document/
// Scope: in-scope (XmlNamespaceManager NOT available in Cloud, but namespace handling via XmlElement methods IS available)
// Fixtures used: None
// Note: XmlNamespaceManager is OnPrem-only; this codeunit tests namespace-aware XML parsing without the manager type

codeunit 60144 "Test Xml NamespaceManager"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Namespace awareness via XmlElement methods (without XmlNamespaceManager) ──

    [Test]
    procedure XmlNamespace_NamespacedXml_ParseableWithoutManager()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        ParseOk: Boolean;
    begin
        // ARRANGE & ACT
        Initialize();
        ParseOk := XmlDocument.ReadFrom('<ns:root xmlns:ns="http://test.com"/>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - Namespaced XML must be parseable without XmlNamespaceManager
        Assert.IsTrue(ParseOk, 'XmlDocument.ReadFrom must successfully parse namespaced XML');
        Assert.AreEqual('root', XElem.LocalName(), 'LocalName of namespaced element must be "root" (without prefix)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
