// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57132 "LT XmT Element ReplaceNodes"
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
    procedure ReplaceNodes()
    var
        E: XmlElement;
    begin
        Load('<a x="1"><b/></a>', E);
        E.ReplaceNodes(XmlElement.Create('n'));
        Observer.Observe('replace_nodes', Str(E));
        E.ReplaceNodes(XmlText.Create('t'));
        Observer.Observe('replace_text', Str(E));
        E.ReplaceNodes(XmlElement.Create('p'), XmlElement.Create('q'));
        Observer.Observe('replace_two', Str(E));
        Observer.Expect('replace_nodes', '<a x="1">\r\n  <n />\r\n</a>');
        Observer.Expect('replace_text', '<a x="1">t</a>');
        Observer.Expect('replace_two', '<a x="1">\r\n  <p />\r\n  <q />\r\n</a>');
        Observer.Verify();
    end;
}
