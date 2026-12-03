codeunit 57091 "Test XmlNode Types GetParent"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_GetParent_OnChildNode()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XChild: XmlNode;
        XNode: XmlNode;
        XParent: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><child/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.GetChildElements().Get(1, XChild);
        XNode := XChild;
        XNode.GetParent(XParent);
        Assert.AreEqual('root', XParent.Name(), 'GetParent on child node should return root element');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
