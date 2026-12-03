codeunit 57079 "Test XmlElement Extend WriteTo"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure XmlElement_WriteTo_Serializes()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
        S: Text;
    begin
        Initialize();
        XmlDocument.ReadFrom('<r><c/></r>', XDoc);
        XDoc.GetRoot(XElem);
        XElem.WriteTo(S);
        Assert.IsTrue(StrPos(S, 'c') > 0, 'WriteTo should serialize element to string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
