// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacestypexml-document/
// Scope: in-scope (XmlNamespaceManager NOT available in Cloud, but namespace handling via XmlElement methods IS available)
// Fixtures used: None
// Note: XmlNamespaceManager is OnPrem-only; this codeunit tests namespace-aware XML parsing without the manager type

codeunit 57086 "Test Xml GetNamespaceOfPrefix"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNamespace_GetNamespaceOfPrefix_OnNamespacedElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        NS: Text;
        HasNamespace: Boolean;
    begin
        // ARRANGE & ACT
        Initialize();
        XmlDocument.ReadFrom('<ns:root xmlns:ns="http://ns.test"/>', XDoc);
        XDoc.GetRoot(XElem);
        HasNamespace := XElem.GetNamespaceOfPrefix('ns', NS);

        // ASSERT - GetNamespaceOfPrefix must find the namespace for an existing prefix
        Assert.IsTrue(HasNamespace, 'GetNamespaceOfPrefix must return true for existing prefix "ns"');
        Assert.AreEqual('http://ns.test', NS, 'Namespace for prefix "ns" must be "http://ns.test"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
