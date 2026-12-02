// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57128 "LT XmT Element InnerXml"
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

    local procedure Str(E: XmlElement): Text
    var
        Txt: Text;
    begin
        E.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure InnerXml_Attributes_Namespaces()
    var
        E: XmlElement;
    begin
        Load('<a xmlns="urn:d"><b x="1" xmlns:p="urn:p"><p:c/></b></a>', E);
        Observer.Observe('a_inner', E.InnerXml());
        Observer.Observe('a_out', Str(E));
        Observer.Expect('a_inner', '<b x="1" xmlns:p="urn:p" xmlns="urn:d"><p:c /></b>');
        Observer.Expect('a_out', '<a xmlns="urn:d">\r\n  <b x="1" xmlns:p="urn:p">\r\n    <p:c />\r\n  </b>\r\n</a>');
        Observer.Verify();
    end;
}
