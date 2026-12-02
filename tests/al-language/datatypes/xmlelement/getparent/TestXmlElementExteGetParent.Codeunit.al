codeunit 57081 "Test XmlElement Exte GetParent"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_GetParent_OnChild()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XChildNode: XmlNode;
        XParent: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><child/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.GetChildElements().Get(1, XChildNode);
        XChildNode.GetParent(XParent);
        Assert.AreEqual('root', XParent.Name(), 'GetParent should return parent element');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
