codeunit 57077 "Test XmlElement Exte AsXmlNode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_AsXmlNode_IsXmlElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root/>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        Assert.IsTrue(XNode.IsXmlElement(), 'AsXmlNode should return XmlElement node');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
