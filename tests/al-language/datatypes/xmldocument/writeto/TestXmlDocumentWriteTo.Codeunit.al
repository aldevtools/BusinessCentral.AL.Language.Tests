codeunit 57065 "Test XmlDocument WriteTo"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlDocument_WriteTo_SerializesXml()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        S: Text;
    begin
        // ARRANGE
        XDoc := XmlDocument.Create();
        XElem := XmlElement.Create('test');
        XDoc.Add(XElem);

        // ACT
        XDoc.WriteTo(S);

        // ASSERT - FAILS if S does not contain '<test'
        Assert.IsTrue(StrPos(S, '<test') > 0, 'WriteTo must serialize element to string containing "<test"');
    end;

    [Test]
    procedure XmlDocument_WriteTo_ContainsRoot()
    var
        XDoc: XmlDocument;
        S: Text;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<hello/>', XDoc);
        XDoc.WriteTo(S);

        // ASSERT - FAILS if S does not contain 'hello'
        Assert.IsTrue(StrPos(S, 'hello') > 0, 'WriteTo must contain root element name');
    end;
}
