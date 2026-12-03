codeunit 57089 "Test XmlNode Typ IsXmlDocument"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_IsXmlDocument_ForDocument()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root/>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        Assert.IsFalse(XNode.IsXmlDocument(), 'IsXmlDocument should return false for element node');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
