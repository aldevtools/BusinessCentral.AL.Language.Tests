codeunit 60106 "Test XmlDocument"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure XmlDocument_ReadFrom_ParsesValidXml()
    var
        XDoc: XmlDocument;
        XElem: XmlElement;
    begin
        // ARRANGE & ACT
        XmlDocument.ReadFrom('<r><c>hello</c></r>', XDoc);
        XDoc.GetRoot(XElem);

        // ASSERT - FAILS if XElem.Name() returns '' or anything except 'r'
        Assert.AreEqual('r', XElem.Name(), 'Root element name must be "r"');
    end;

    [Test]
    procedure XmlDocument_ReadFrom_Returns_Success()
    var
        XDoc: XmlDocument;
        Ok: Boolean;
    begin
        // ACT
        Ok := XmlDocument.ReadFrom('<x/>', XDoc);

        // ASSERT - FAILS if Ok is false (indicating parse failure)
        Assert.IsTrue(Ok, 'ReadFrom valid XML must return true');
    end;

    [Test]
    procedure XmlDocument_ReadFrom_InvalidXml_ReturnsFalse()
    var
        XDoc: XmlDocument;
        Ok: Boolean;
    begin
        // ACT
        Ok := XmlDocument.ReadFrom('not xml', XDoc);

        // ASSERT - FAILS if Ok is true (invalid XML should fail to parse)
        Assert.IsFalse(Ok, 'ReadFrom invalid XML must return false');
    end;
}
