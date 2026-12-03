codeunit 57092 "Test XmlNode Types WriteTo"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlNode_WriteTo_Serializes()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        XNode: XmlNode;
        S: Text;
    begin
        Initialize();
        XmlDocument.ReadFrom('<root><inner/></root>', XDoc);
        XDoc.GetRoot(XElem);
        XNode := XElem.AsXmlNode();
        XNode.WriteTo(S);
        Assert.IsTrue(StrPos(S, 'root') > 0, 'WriteTo on node should serialize to string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
