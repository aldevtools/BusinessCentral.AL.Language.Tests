codeunit 57095 "Test XmlNode Types Create"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlAttribute_Create_HasNameAndValue()
    var
        XAttr: XmlAttribute;
    begin
        Initialize();
        XAttr := XmlAttribute.Create('color', 'red');
        Assert.AreEqual('color', XAttr.Name(), 'XmlAttribute name should be set on creation');
        Assert.AreEqual('red', XAttr.Value(), 'XmlAttribute value should be set on creation');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
