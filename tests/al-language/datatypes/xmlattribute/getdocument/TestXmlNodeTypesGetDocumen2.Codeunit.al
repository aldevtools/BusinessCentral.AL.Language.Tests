codeunit 57098 "Test XmlNode Types GetDocumen2"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlAttribute_GetDocument_Works()
    var
        XDoc: XmlDocument;
        XDoc2: XmlDocument;
        XElem: XmlElement;
        XAttr: XmlAttribute;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r a="1"/>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.Attributes().Get(1, XAttr);
        Assert.IsTrue(XAttr.GetDocument(XDoc2), 'GetDocument on XmlAttribute should return parent document');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
