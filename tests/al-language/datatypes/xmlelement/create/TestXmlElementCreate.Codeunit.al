codeunit 57069 "Test XmlElement Create"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_Create_HasCorrectName()
    var
        E: XmlElement;
    begin
        // ACT
        E := XmlElement.Create('myelem');

        // ASSERT - FAILS if E.Name() is not 'myelem'
        Assert.AreEqual('myelem', E.Name(), 'Created XmlElement must have name "myelem"');
    end;
}
