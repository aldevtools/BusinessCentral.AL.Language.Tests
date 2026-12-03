codeunit 57075 "Test XmlElement AddBeforeSelf"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_AddBeforeSelf_InsertsBefore()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XChild: XmlNode;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><b/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.GetChildElements().Get(1, XChild);
        XChild.AddBeforeSelf(XmlElement.Create('a'));
        Assert.AreEqual(2, XElem.GetChildElements().Count(), 'AddBeforeSelf should insert sibling');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
