codeunit 57072 "Test XmlElement Add"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_Add_ChildElement()
    var
        E: XmlElement;
        Child: XmlElement;
        XNode: XmlNode;
        Found: Boolean;
    begin
        // ARRANGE
        E := XmlElement.Create('parent');
        Child := XmlElement.Create('child');

        // ACT
        E.Add(Child);

        // ASSERT — child must be retrievable by name
        Found := E.SelectSingleNode('child', XNode);
        Assert.IsTrue(Found, 'Parent element must contain child after Add');
    end;
}
