// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: measured on a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Format, StrSubstNo and WriteTo give one markup for every combination of absent and present parts of a document type; a quote in the public identifier raises, a quote in the system identifier is written as it is
// BC versions: 28 (27 and 29 by CI)

codeunit 73004 "XDTF Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Dt: XmlDocumentType;

    local procedure All(): Text
    var
        Doc: XmlDocument;
        Node: XmlNode;
        V: Variant;
        Written: Text;
        NodeText: Text;
        DocText: Text;
    begin
        V := Dt;
        Dt.WriteTo(Written);
        Node := Dt.AsXmlNode();
        Node.WriteTo(NodeText);
        Doc := XmlDocument.Create();
        Doc.Add(Dt);
        Doc.Add(XmlElement.Create('root'));
        Doc.WriteTo(DocText);
        exit(Format(Dt) + '|' + StrSubstNo('%1', Dt) + '|' + Format(Dt, 0, 9) + '|' + Format(V) + '|' + Written + '|' + NodeText + '|' +
            Format(StrPos(DocText, Written) > 0));
    end;

    local procedure Check(Markup: Text)
    var
        Observer: Codeunit "Probe Observer";
        M: Text;
    begin
        M := '<!DOCTYPE ' + Markup + '>';
        Observer.Observe('outputs', All());
        Observer.Expect('outputs', M + '|' + M + '|' + M + '|' + M + '|' + M + '|' + M + '|Yes');
        Observer.Verify();
    end;

    local procedure CheckRaises()
    var
        Observer: Codeunit "Probe Observer";
        M: Text;
    begin
        asserterror M := Format(Dt);
        Observer.Observe('format', GetLastErrorCode());
        asserterror Dt.WriteTo(M);
        Observer.Observe('write', GetLastErrorCode());
        Observer.Expect('format', 'Argument');
        Observer.Expect('write', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure NothingPresent()
    begin
        Dt := XmlDocumentType.Create('root');
        Check('root ');
    end;

    [Test]
    procedure PublicOnly()
    begin
        Dt := XmlDocumentType.Create('root', 'pub');
        Check('root PUBLIC "pub" ""');
    end;

    [Test]
    procedure PublicOnlyEmpty()
    begin
        Dt := XmlDocumentType.Create('root', '');
        Check('root PUBLIC "" ""');
    end;

    [Test]
    procedure SystemOnly()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetSystemId('sys');
        Check('root SYSTEM "sys"');
    end;

    [Test]
    procedure PublicAndSystem()
    begin
        Dt := XmlDocumentType.Create('root', 'pub', 'sys');
        Check('root PUBLIC "pub" "sys"');
    end;

    [Test]
    procedure PublicAndSystemEmpty()
    begin
        Dt := XmlDocumentType.Create('root', '', '');
        Check('root PUBLIC "" ""');
    end;

    [Test]
    procedure SubsetOnly()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetInternalSubset('<!ENTITY e "v">');
        Check('root [<!ENTITY e "v">]');
    end;

    [Test]
    procedure SubsetOnlyEmpty()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetInternalSubset('');
        Check('root []');
    end;

    [Test]
    procedure PublicAndSubset()
    begin
        Dt := XmlDocumentType.Create('root', 'pub');
        Dt.SetInternalSubset('i');
        Check('root PUBLIC "pub" ""[i]');
    end;

    [Test]
    procedure SystemAndSubset()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetSystemId('sys');
        Dt.SetInternalSubset('i');
        Check('root SYSTEM "sys"[i]');
    end;

    [Test]
    procedure AllBySetters()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetPublicId('pub');
        Dt.SetSystemId('sys');
        Dt.SetInternalSubset('i');
        Check('root PUBLIC "pub" "sys"[i]');
    end;

    [Test]
    procedure QuotedSystemOnly()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetSystemId('a"b');
        Check('root SYSTEM "a"b"');
    end;

    [Test]
    procedure QuotedSystemAfterPublic()
    begin
        Dt := XmlDocumentType.Create('root', 'pub', 'a"b');
        Check('root PUBLIC "pub" "a"b"');
    end;

    [Test]
    procedure QuotedSystemAndSubset()
    begin
        Dt := XmlDocumentType.Create('root');
        Dt.SetSystemId('a"b');
        Dt.SetInternalSubset('i');
        Check('root SYSTEM "a"b"[i]');
    end;

    [Test]
    procedure QuotedSystemOfFourArguments()
    begin
        Dt := XmlDocumentType.Create('root', 'pub', 'a"b', 'i');
        Check('root PUBLIC "pub" "a"b"[i]');
    end;

    [Test]
    procedure QuotedSystemOfFourWithEmptyParts()
    begin
        Dt := XmlDocumentType.Create('root', '', 'a"b', '');
        Check('root PUBLIC "" "a"b"[]');
    end;

    [Test]
    procedure QuotedPublicOnlyRaises()
    begin
        Dt := XmlDocumentType.Create('root', 'a"b');
        CheckRaises();
    end;

    [Test]
    procedure QuotedPublicAndSystemRaises()
    begin
        Dt := XmlDocumentType.Create('root', 'a"b', 'sys');
        CheckRaises();
    end;

    [Test]
    procedure QuotedPublicAndSubsetRaises()
    begin
        Dt := XmlDocumentType.Create('root', 'a"b');
        Dt.SetInternalSubset('i');
        CheckRaises();
    end;
}
