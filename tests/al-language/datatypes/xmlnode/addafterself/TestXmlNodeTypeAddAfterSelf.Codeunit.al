codeunit 57093 "Test XmlNode Type AddAfterSelf"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_AddAfterSelf_Works()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XChild: XmlNode;
        XNode: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><a/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.GetChildElements().Get(1, XChild);
        XNode := XChild;
        XNode.AddAfterSelf(XmlElement.Create('c'));
        Assert.IsTrue(XElem.GetChildElements().Count() > 1, 'AddAfterSelf on node should insert sibling');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
