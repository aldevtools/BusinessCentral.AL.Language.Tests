codeunit 57090 "Test XmlNode Types GetDocument"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_GetDocument_ReturnsDocument()
    var
        XDoc: XmlDocument;
        XDoc2: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root/>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        Assert.IsTrue(XNode.GetDocument(XDoc2), 'GetDocument on node should return parent document');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
