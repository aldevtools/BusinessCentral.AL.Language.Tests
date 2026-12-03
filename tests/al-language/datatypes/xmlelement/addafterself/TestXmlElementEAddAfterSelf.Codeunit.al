codeunit 57074 "Test XmlElement E AddAfterSelf"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_AddAfterSelf_InsertsAfter()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNodeList: XmlNodeList;
        XChild: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><a/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.GetChildElements().Get(1, XChild);
        XChild.AddAfterSelf(XmlElement.Create('b'));
        Assert.AreEqual(2, XElem.GetChildElements().Count(), 'AddAfterSelf should insert sibling');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
