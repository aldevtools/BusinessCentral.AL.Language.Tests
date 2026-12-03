codeunit 57071 "Test XmlElement Name"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_Name_ReturnsCorrectName()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<hello/>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if Name() is not 'hello'
        Assert.AreEqual('hello', XElem.Name(), 'Element name must be "hello"');
    end;
}
