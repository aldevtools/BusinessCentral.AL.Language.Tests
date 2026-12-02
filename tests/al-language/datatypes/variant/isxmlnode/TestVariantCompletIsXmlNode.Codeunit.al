// Scope: in-scope

codeunit 57021 "Test Variant Complet IsXmlNode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsXmlNode_ReturnsTrue()
    var
        V: Variant;
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r/>', XDoc);
        XDoc.GetRoot(XElem);
        V := XElem;
        Assert.IsTrue(V.IsXmlElement(), 'Variant must report IsXmlElement=true after assigning XmlElement');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
