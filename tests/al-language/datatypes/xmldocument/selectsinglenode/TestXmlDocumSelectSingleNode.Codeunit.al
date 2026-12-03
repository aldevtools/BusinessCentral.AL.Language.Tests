codeunit 57067 "Test XmlDocum SelectSingleNode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlDocument_SelectSingleNode_FindsNode()
    var
        XDoc: XmlDocument;
        XN: XmlNode;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<root><child id="1"/></root>', XDoc);
        XDoc.SelectSingleNode('//child', XN);
        XElem := XN.AsXmlElement();

        // ASSERT - FAILS if XElem.Name() is not 'child'
        Assert.AreEqual('child', XElem.Name(), 'SelectSingleNode must find <child> element');
    end;
}
