// Scope: in-scope

codeunit 57020 "Test Variant Comp IsXmlElement"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsXmlElement_ReturnsTrue()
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
