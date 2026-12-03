// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57127 "LT XmT Element WriteTo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Load(Src: Text; var Root: XmlElement)
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Src, Doc);
        Doc.GetRoot(Root);
    end;

    [Test]
    procedure WriteTo_Element()
    var
        E: XmlElement;
        Txt: Text;
        Opt: XmlWriteOptions;
    begin
        Load('<a><b>1</b></a>', E);
        E.WriteTo(Txt);
        Observer.Observe('plain', Txt);
        Opt.PreserveWhitespace(true);
        E.WriteTo(Opt, Txt);
        Observer.Observe('opt', Txt);
        Load('<a xmlns="urn:d"><b/></a>', E);
        E.WriteTo(Txt);
        Observer.Observe('ns', Txt);
        Observer.Expect('plain', '<a>\r\n  <b>1</b>\r\n</a>');
        Observer.Expect('opt', '<a><b>1</b></a>');
        Observer.Expect('ns', '<a xmlns="urn:d">\r\n  <b />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_Element_OutStream()
    var
        E: XmlElement;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
    begin
        Load('<a><b/></a>', E);
        TempBlob.CreateOutStream(OutS);
        E.WriteTo(OutS);
        TempBlob.CreateInStream(InS);
        InS.ReadText(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('out', 'Ù‹<a>');
        Observer.Verify();
    end;
}
