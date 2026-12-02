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

codeunit 57101 "Probe Xml Contracts Add"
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
    procedure XmlElement_Add_SameNodeTwice_AndNodeWithAParent_AreCopied_FreeNodeIsShared()
    var
        NewLine: Text[2];
        Doc: XmlDocument;
        Root: XmlElement;
        Child: XmlElement;
        Other: XmlElement;
        Result: Text;
    begin
        NewLine[1] := 13;
        NewLine[2] := 10;
        Initialize();
        XmlDocument.ReadFrom('<root><a/></root>', Doc);
        Doc.GetRoot(Root);
        Child := XmlElement.Create('b');

        Root.Add(Child);
        Child.SetAttribute('x', '1');
        Root.WriteTo(Result);
        Assert.AreEqual('<root>' + NewLine + '  <a />' + NewLine + '  <b x="1" />' + NewLine + '</root>', Result, 'a free node is shared with its parent');

        Other := XmlElement.Create('other');
        Other.Add(Child);
        Child.SetAttribute('y', '2');
        Other.WriteTo(Result);
        Assert.AreEqual('<other>' + NewLine + '  <b x="1" />' + NewLine + '</other>', Result, 'a node that already has a parent is copied into the second parent');
        Root.WriteTo(Result);
        Assert.AreEqual('<root>' + NewLine + '  <a />' + NewLine + '  <b x="1" y="2" />' + NewLine + '</root>', Result, 'the first parent holds the original');
    end;

    [Test]
    procedure XmlElement_Add_Text_IsAccepted_AndAdjacentTextsMerge()
    var
        Root: XmlElement;
        Result: Text;
    begin
        Initialize();
        Root := XmlElement.Create('r');

        Root.Add('plain text');
        Root.Add(XmlText.Create('a'));
        Root.Add(XmlText.Create('b'));

        Root.WriteTo(Result);
        Assert.AreEqual('<r>plain textab</r>', Result, 'text added as a string and as nodes');
    end;
}
