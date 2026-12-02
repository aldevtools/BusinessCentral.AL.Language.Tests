codeunit 60124 "Test XmlElement Extended"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_GetChildElements_Count()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><a/><b/><c/></root>', XDoc);
        XDoc.GetRoot(XElem);
        Assert.AreEqual(3, XElem.GetChildElements().Count(), 'GetChildElements should count all child elements');
    end;

    [Test]
    procedure XmlElement_GetChildElements_ByName()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><a/><b/><a/></root>', XDoc);
        XDoc.GetRoot(XElem);
        Assert.AreEqual(2, XElem.GetChildElements('a').Count(), 'GetChildElements with name should filter matching elements');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
