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

codeunit 57103 "Probe Xml Contracts WriteTo2"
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
    procedure XmlElement_WriteTo_MixedContentIsNotIndented()
    var
        Root: XmlElement;
        Result: Text;
    begin
        Initialize();
        Root := XmlElement.Create('root');
        Root.Add(XmlText.Create('  '));
        Root.Add(XmlElement.Create('x'));

        Root.WriteTo(Result);

        Assert.AreEqual('<root>  <x /></root>', Result, 'an element with a text child is written on one line');
    end;
}
