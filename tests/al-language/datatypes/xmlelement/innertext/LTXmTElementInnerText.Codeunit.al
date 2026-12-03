// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57125 "LT XmT Element InnerText"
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
    procedure InnerText_Set_Get()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        E.Add(XmlText.Create('x<y'));
        Observer.Observe('inner', E.InnerText());
        Observer.Observe('innerxml', E.InnerXml());
        Observer.Observe('out', Str(E));
        Observer.Expect('inner', 'x<y');
        Observer.Expect('innerxml', 'x&lt;y');
        Observer.Expect('out', '<a>x&lt;y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure InnerText_Nested()
    var
        E: XmlElement;
    begin
        Load('<a>one<b>two<c>three</c></b>four</a>', E);
        Observer.Observe('inner', E.InnerText());
        Observer.Observe('innerxml', E.InnerXml());
        Load('<a>1<!--c-->2<?pi d?>3</a>', E);
        Observer.Observe('with_comment_pi', E.InnerText());
        Observer.Observe('with_comment_pi_xml', E.InnerXml());
        Load('<a><![CDATA[<x>]]></a>', E);
        Observer.Observe('cdata', E.InnerText());
        Observer.Observe('cdata_xml', E.InnerXml());
        Load('<a/>', E);
        Observer.Observe('empty_inner', '[' + E.InnerText() + ']');
        Observer.Observe('empty_xml', '[' + E.InnerXml() + ']');
        Observer.Expect('inner', 'onetwothreefour');
        Observer.Expect('innerxml', 'one<b>two<c>three</c></b>four');
        Observer.Expect('with_comment_pi', '123');
        Observer.Expect('with_comment_pi_xml', '1<!--c-->2<?pi d?>3');
        Observer.Expect('cdata', '<x>');
        Observer.Expect('cdata_xml', '<![CDATA[<x>]]>');
        Observer.Expect('empty_inner', '[]');
        Observer.Expect('empty_xml', '[]');
        Observer.Verify();
    end;
}
