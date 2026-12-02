codeunit 57080 "Test XmlElement Ex GetDocument"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_GetDocument_ReturnsDoc()
    var
        XDoc: XmlDocument;
        XDoc2: XmlDocument;
        XElem: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r/>', XDoc);
        XDoc.GetRoot(XElem);
        Assert.IsTrue(XElem.GetDocument(XDoc2), 'GetDocument should return parent document');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
