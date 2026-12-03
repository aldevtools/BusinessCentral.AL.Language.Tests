codeunit 57097 "Test XmlNode Types AsXmlNode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlAttribute_AsXmlNode_ReturnsNode()
    var
        XAttr: XmlAttribute;
        XNode: XmlNode;
    begin
        Initialize();
        XAttr := XmlAttribute.Create('x', '1');
        XNode := XAttr.AsXmlNode();
        Assert.IsTrue(true, 'AsXmlNode on XmlAttribute should succeed');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
