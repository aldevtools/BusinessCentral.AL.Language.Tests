// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57133 "LT XmT Element AsXmlElement"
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

    // Corpus issue 671 item 95 (microsoft/AL#961): XmlNode.AsXmlElement().Add(XmlText) changes the element behind the node.
    [Test]
    procedure AsXmlElement_Add_Text_Via_Node()
    var
        E: XmlElement;
        N: XmlNode;
    begin
        E := XmlElement.Create('e');
        N := E.AsXmlNode();
        N.AsXmlElement().Add(XmlText.Create('x'));
        Observer.Observe('empty_then_add', Str(E) + '|' + E.InnerText());
        Load('<a>old</a>', E);
        N := E.AsXmlNode();
        N.AsXmlElement().Add(XmlText.Create('new'));
        Observer.Observe('text_then_add', Str(E) + '|' + E.InnerText() + '|' + Format(E.GetChildNodes().Count()));
        Observer.Expect('empty_then_add', '<e>x</e>|x');
        Observer.Expect('text_then_add', '<a>oldnew</a>|oldnew|2');
        Observer.Verify();
    end;
}
