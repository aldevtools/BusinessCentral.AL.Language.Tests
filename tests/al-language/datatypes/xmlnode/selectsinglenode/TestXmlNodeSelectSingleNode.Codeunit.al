codeunit 57094 "Test XmlNode SelectSingleNode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_SelectSingleNode_FromNode()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
        XNode2: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><child/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        XNode.SelectSingleNode('child', XNode2);
        Assert.AreEqual('child', XNode2.AsXmlElement().Name(), 'SelectSingleNode should find matching child');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
