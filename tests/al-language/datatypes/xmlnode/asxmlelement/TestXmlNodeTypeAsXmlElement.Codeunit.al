codeunit 57088 "Test XmlNode Type AsXmlElement"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_AsXmlElement_ReturnsElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root/>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        Assert.AreEqual('root', XNode.AsXmlElement().Name(), 'AsXmlElement should return XmlElement with correct name');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
