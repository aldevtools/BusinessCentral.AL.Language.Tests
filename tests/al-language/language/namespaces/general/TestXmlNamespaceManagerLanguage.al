// Split from TestXmlNamespaceManager.al (corpus restructure): the tests of this file that belong to language/namespaces/general.

codeunit 50193 "Test Xml NamespaceManager Lang"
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
