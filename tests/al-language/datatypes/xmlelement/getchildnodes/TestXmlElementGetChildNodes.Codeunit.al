codeunit 57078 "Test XmlElement GetChildNodes"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_GetChildNodes_Count()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><a/><b/></root>', XDoc);
        XDoc.GetRoot(XElem);
        Assert.IsTrue(XElem.GetChildNodes().Count() >= 2, 'GetChildNodes should return all child nodes');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
