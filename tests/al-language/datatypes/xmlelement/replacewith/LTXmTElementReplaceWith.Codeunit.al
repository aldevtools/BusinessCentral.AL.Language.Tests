// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57124 "LT XmT Element ReplaceWith"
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
    procedure ReplaceWith()
    var
        E: XmlElement;
        B: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
    begin
        Load('<a><b/><c/></a>', E);
        L := E.GetChildElements('b');
        L.Get(1, N);
        B := N.AsXmlElement();
        B.ReplaceWith(XmlElement.Create('x'));
        Observer.Observe('replace_elem', Str(E));
        Observer.Observe('b_still_name', B.Name());
        Observer.Observe('b_parent', Format(B.GetParent(B)));
        Observer.Expect('replace_elem', '<a>\r\n  <x />\r\n  <c />\r\n</a>');
        Observer.Expect('b_still_name', 'b');
        Observer.Expect('b_parent', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ReplaceWith_Variants()
    var
        E: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
    begin
        Load('<a><b/><c/><d/></a>', E);
        L := E.GetChildElements('b');
        L.Get(1, N);
        N.AsXmlElement().ReplaceWith(XmlText.Create('t'));
        Observer.Observe('with_text', Str(E));
        L := E.GetChildElements('c');
        L.Get(1, N);
        N.AsXmlElement().ReplaceWith(XmlElement.Create('x'), XmlElement.Create('y'));
        Observer.Observe('with_two', Str(E));
        L := E.GetChildElements('d');
        L.Get(1, N);
        N.AsXmlElement().ReplaceWith(XmlComment.Create('c'));
        Observer.Observe('with_comment', Str(E));
        Observer.Expect('with_text', '<a>t<c /><d /></a>');
        Observer.Expect('with_two', '<a>t<x /><y /><d /></a>');
        Observer.Expect('with_comment', '<a>t<x /><y /><!--c--></a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReplaceWith_Root_Unparented()
    var
        E: XmlElement;
    begin
        Load('<a/>', E);
        E.ReplaceWith(XmlElement.Create('b'));
        Observer.Observe('root_replace', Str(E));
        E := XmlElement.Create('lone');
        asserterror E.ReplaceWith(XmlElement.Create('b'));
        Observer.ObserveError('lone');
        Observer.Expect('root_replace', '<a />');
        Observer.Expect('lone|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
