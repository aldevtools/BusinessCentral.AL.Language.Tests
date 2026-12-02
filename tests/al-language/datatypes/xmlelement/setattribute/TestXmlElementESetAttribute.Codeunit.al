codeunit 57083 "Test XmlElement E SetAttribute"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_SetAttribute_Multiple()
    var
        XElem: XmlElement;
        S: Text;
        XChild: XmlNode;
    begin
        Initialize();
        XElem := XmlElement.Create('e');
        XElem.SetAttribute('a', '1');
        XElem.SetAttribute('b', '2');
        XElem.WriteTo(S);
        Assert.IsTrue((StrPos(S, 'a') > 0) and (StrPos(S, 'b') > 0), 'SetAttribute should add multiple attributes');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
