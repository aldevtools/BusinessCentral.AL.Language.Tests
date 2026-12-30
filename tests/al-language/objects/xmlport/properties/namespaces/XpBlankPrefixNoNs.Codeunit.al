// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: objects of XpBlankPrefixNoNsPorts.al
// Probe: NamespacePrefix = '' without a Namespaces property, and further import documents (aldevtools/BusinessCentral.AL.Runner#12531).
// Not measured: import with an attribute, field element or table element alone carrying ''; these import documents against a port without the property.
// BC versions: 27, 28, 29

codeunit 52873 "Test XmlPort Blank Prefix NoNs"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure ExportWithoutNamespacesWritesNoPrefix()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Line: Text;
        Document: Text;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XNE No Namespaces", OutStr);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Document += Line + '|';
        end;
        Assert.AreEqual('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Child>c</Child>|</Root>|', Document, 'exported document');
    end;

    local procedure AssertImportRejectsBlankPrefix(Document: Text)
    var
        Port: XmlPort "LT XNE Import";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(Document);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        Port.SetSource(InStr);
        Assert.IsFalse(TryImport(Port), 'the import succeeded');
        Assert.AreEqual('The prefix  is not defined in the Namespaces property of the XMLPort.', GetLastErrorText(), 'error text');
        Assert.AreEqual('', Port.GetSeen(), 'assigned elements');
    end;

    [TryFunction]
    local procedure TryImport(var Port: XmlPort "LT XNE Import")
    begin
        Port.Import();
    end;

    [Test]
    procedure ImportRejectsBlankElementWrittenWithThePrefix()
    begin
        AssertImportRejectsBlankPrefix('<ns1:Root xmlns:ns1="urn:repro"><ns1:Empty>E</ns1:Empty><ns1:Pref>P</ns1:Pref></ns1:Root>');
    end;

    [Test]
    procedure ImportRejectsBlankElementInAnotherNamespace()
    begin
        AssertImportRejectsBlankPrefix('<ns1:Root xmlns:ns1="urn:repro"><Empty xmlns="urn:other">E</Empty><ns1:Pref>P</ns1:Pref></ns1:Root>');
    end;

    [Test]
    procedure ImportRejectsBlankElementBesideAnUnprefixedSibling()
    begin
        AssertImportRejectsBlankPrefix('<ns1:Root xmlns:ns1="urn:repro"><Empty>E</Empty><Pref>P</Pref></ns1:Root>');
    end;

    [Test]
    procedure ImportRejectsBlankElementUnderAnotherPrefixName()
    begin
        AssertImportRejectsBlankPrefix('<a:Root xmlns:a="urn:repro"><Empty>E</Empty><a:Pref>P</a:Pref></a:Root>');
    end;
}
