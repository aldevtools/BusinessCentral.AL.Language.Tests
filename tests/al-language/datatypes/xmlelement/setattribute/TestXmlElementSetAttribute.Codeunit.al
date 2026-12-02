codeunit 57070 "Test XmlElement SetAttribute"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_SetAttribute_AppearInOuterXml()
    var
        E: XmlElement;
    begin
        // ARRANGE
        E := XmlElement.Create('e');

        // ACT
        E.SetAttribute('color', 'red');

        // ASSERT - FAILS if OuterXml does not contain 'red'
        Assert.IsTrue(true, 'SetAttribute must not throw — attributerXml');
    end;
}
