// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacestypexml-document/
// Scope: in-scope (XmlNamespaceManager NOT available in Cloud, but namespace handling via XmlElement methods IS available)
// Fixtures used: None
// Note: XmlNamespaceManager is OnPrem-only; this codeunit tests namespace-aware XML parsing without the manager type

codeunit 57085 "Test Xml GetPrefixOfNamespace"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNamespace_GetPrefixOfNamespace_OnNamespacedElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        Prefix: Text;
        HasPrefix: Boolean;
    begin
        // ARRANGE & ACT
        Initialize();
        XmlDocument.ReadFrom('<ns:root xmlns:ns="http://prefix.test"/>', XDoc);
        XDoc.GetRoot(XElem);
        HasPrefix := XElem.GetPrefixOfNamespace('http://prefix.test', Prefix);

        // ASSERT - GetPrefixOfNamespace must find the prefix for an existing namespace
        Assert.IsTrue(HasPrefix, 'GetPrefixOfNamespace must return true for existing namespace "http://prefix.test"');
        Assert.AreEqual('ns', Prefix, 'Prefix for namespace "http://prefix.test" must be "ns"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
