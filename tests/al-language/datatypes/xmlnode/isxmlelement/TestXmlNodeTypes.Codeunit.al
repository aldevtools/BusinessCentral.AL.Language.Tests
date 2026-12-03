codeunit 60125 "Test XmlNode Types"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_IsXmlElement_ForElement()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root/>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        Assert.IsTrue(XNode.IsXmlElement(), 'IsXmlElement should return true for element node');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
