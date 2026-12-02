codeunit 57068 "Test XmlDocument General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlDocument_Root_HasInnerContent()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<root><c>text</c></root>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if InnerText is empty (root has <c> child with text)
        Assert.IsTrue(XElem.InnerText() <> '', 'Root element must have inner content');
    end;
}
