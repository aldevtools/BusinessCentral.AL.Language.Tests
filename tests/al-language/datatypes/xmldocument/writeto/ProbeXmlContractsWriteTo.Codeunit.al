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

codeunit 57099 "Probe Xml Contracts WriteTo"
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
    procedure XmlDocument_WriteTo_HasDeclarationAndTwoSpaceIndentation()
    var
        NewLine: Text[2];
        Doc: XmlDocument;
        Root: XmlElement;
        Child: XmlElement;
        Result: Text;
    begin
        NewLine[1] := 13;
        NewLine[2] := 10;
        Initialize();
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('root');
        Root.SetAttribute('a', 'v"<&>');
        Child := XmlElement.Create('child');
        Child.Add(XmlText.Create('t<&>"'));
        Root.Add(Child);
        Root.Add(XmlElement.Create('empty'));
        Root.Add(XmlComment.Create('c'));
        Doc.Add(Root);

        Doc.WriteTo(Result);

        Assert.AreEqual('<?xml version="1.0" encoding="utf-16"?>' + NewLine +
            '<root a="v&quot;&lt;&amp;&gt;">' + NewLine +
            '  <child>t&lt;&amp;&gt;"</child>' + NewLine +
            '  <empty />' + NewLine +
            '  <!--c-->' + NewLine +
            '</root>', Result, 'document text: attributes escape quote, <, & and >; text escapes <, & and >');
    end;

    [Test]
    procedure XmlDocument_WriteTo_DeclarationOnTheDocumentIsWrittenWithItsOwnValues()
    var
        NewLine: Text[2];
        Doc: XmlDocument;
        Result: Text;
    begin
        NewLine[1] := 13;
        NewLine[2] := 10;
        Initialize();
        Doc := XmlDocument.Create();
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', 'yes'));
        Doc.Add(XmlElement.Create('root'));

        Doc.WriteTo(Result);

        Assert.AreEqual('<?xml version="1.0" encoding="utf-8" standalone="yes"?>' + NewLine + '<root />', Result, 'declaration');
    end;
}
