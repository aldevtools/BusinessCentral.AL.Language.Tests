codeunit 57096 "Test XmlNode Types LocalName"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlAttribute_LocalName_ReturnsName()
    var
        XAttr: XmlAttribute;
    begin
        Initialize();
        XAttr := XmlAttribute.Create('id', '1');
        Assert.AreEqual('id', XAttr.LocalName(), 'LocalName should return attribute name');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
