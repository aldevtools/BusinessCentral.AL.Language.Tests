codeunit 57066 "Test XmlDocument GetRoot"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlDocument_GetRoot_ReturnsRootElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<root/>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if XElem.Name() is not 'root'
        Assert.AreEqual('root', XElem.Name(), 'GetRoot must return element named "root"');
    end;
}
