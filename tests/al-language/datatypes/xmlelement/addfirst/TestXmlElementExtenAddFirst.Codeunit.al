codeunit 57076 "Test XmlElement Exten AddFirst"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_AddFirst_InsertsFirst()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
        XChild: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><b/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.AddFirst(XmlElement.Create('a'));
        XElem.GetChildElements().Get(1, XNode);
        Assert.AreEqual('a', XNode.AsXmlElement().Name(), 'AddFirst should place element first');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
