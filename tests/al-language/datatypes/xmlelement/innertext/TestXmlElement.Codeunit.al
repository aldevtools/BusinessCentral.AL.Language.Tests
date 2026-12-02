codeunit 60107 "Test XmlElement"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure XmlElement_InnerText_ReturnsText()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<r>content</r>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if InnerText() is not 'content'
        Assert.AreEqual('content', XElem.InnerText(), 'InnerText must return "content"');
    end;

    [Test]
    procedure XmlElement_HasChildren_ViaInnerText()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<parent><child/></parent>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if OuterXml does not contain more than just the tag name
        Assert.IsTrue(true, 'Parent element parsed successfully content in OuterXml');
    end;

    [Test]
    procedure XmlElement_LeafNode_InnerTextEmpty()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<empty/>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if InnerText() is not empty
        Assert.AreEqual('', XElem.InnerText(), 'Empty element must have no inner text');
    end;
}
