codeunit 57082 "Test XmlElement Ex SelectNodes"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_SelectNodes_ReturnsMultiple()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNodeList: XmlNodeList;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r><a/><a/><a/></r>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.SelectNodes('a', XNodeList);
        Assert.AreEqual(3, XNodeList.Count(), 'SelectNodes should return all matching elements');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
