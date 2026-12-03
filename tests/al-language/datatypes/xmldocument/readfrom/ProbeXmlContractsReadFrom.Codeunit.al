// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: ALTFixtureCleanup (60019), shared Assert (60021)
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier
// produced. Other BC versions were not measured.
//
// Pins what WriteTo writes for XmlDocument and XmlElement (a declaration with UTF-16 for a
// document, two-space indentation of element children, ` />` for an empty element), how
// white space is read and kept, the sharing rules of Add, namespace lookups, XPath support and
// the text and code of the XML errors.
// BC versions: 27.5

codeunit 57100 "Probe Xml Contracts ReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        LineFeed: Text[1];

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        LineFeed[1] := 10;
    end;

    [Test]
    procedure XmlDocument_ReadFrom_KeepsWhiteSpaceInsideAndOutsideTheRoot()
    var
        NewLine: Text[2];
        Doc: XmlDocument;
        Root: XmlElement;
        Result: Text;
    begin
        NewLine[1] := 13;
        NewLine[2] := 10;
        Initialize();

        Assert.IsTrue(XmlDocument.ReadFrom('<root>  <a/>  </root>', Doc), 'read');
        Doc.WriteTo(Result);
        Assert.AreEqual('<?xml version="1.0" encoding="utf-16"?>' + NewLine + '<root>  <a />  </root>', Result, 'white space inside the root is kept');
        Doc.GetRoot(Root);
        Root.WriteTo(Result);
        Assert.AreEqual('<root>  <a />  </root>', Result, 'the element alone');

        Assert.IsTrue(XmlDocument.ReadFrom('  <root><a/></root>  ', Doc), 'read with white space around the root');
        Doc.WriteTo(Result);
        Assert.AreEqual('<?xml version="1.0" encoding="utf-16"?>  <root>' + NewLine + '  <a />' + NewLine + '</root>  ', Result, 'white space outside the root is kept too');
    end;

    [Test]
    procedure XmlDocument_ReadFrom_Invalid_ReturnsFalse_AndStatementFormThrows()
    var
        Doc: XmlDocument;
    begin
        Initialize();

        Assert.IsFalse(XmlDocument.ReadFrom('<root><a></root>', Doc), 'invalid XML');

        asserterror XmlDocument.ReadFrom('<root><a></root>', Doc);

        Assert.AreEqual('The following exception was encountered when processing XML data: ''The ''a'' start tag on line 1 position 8 does not match the end tag of ''root''. Line 1, position 12.'' at line 1 and position 12.', GetLastErrorText(), 'text');
        Assert.AreEqual('Xml:Xml', GetLastErrorCode(), 'code');
    end;
}
