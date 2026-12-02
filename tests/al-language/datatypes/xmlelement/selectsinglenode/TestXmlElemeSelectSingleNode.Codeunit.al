codeunit 57073 "Test XmlEleme SelectSingleNode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_SelectSingleNode_FindsChild()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<root><item>val</item></root>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.SelectSingleNode('item', XNode);

        // ASSERT - FAILS if XNode.AsXmlElement().Name() is not 'item'
        Assert.AreEqual('item', XNode.AsXmlElement().Name(), 'SelectSingleNode must find <item> child');
    end;
}
