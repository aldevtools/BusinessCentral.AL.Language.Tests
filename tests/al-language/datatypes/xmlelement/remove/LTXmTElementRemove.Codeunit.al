// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57126 "LT XmT Element Remove"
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
    procedure Remove_Element()
    var
        E: XmlElement;
        B: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
        Par: XmlElement;
    begin
        Load('<a><b/><c/></a>', E);
        L := E.GetChildElements('b');
        L.Get(1, N);
        B := N.AsXmlElement();
        B.Remove();
        Observer.Observe('after_remove', Str(E));
        Observer.Observe('removed_parent', Format(B.GetParent(Par)));
        Observer.Observe('removed_name', B.Name());
        E.Add(B);
        Observer.Observe('readd', Str(E));
        Observer.Expect('after_remove', '<a>\r\n  <c />\r\n</a>');
        Observer.Expect('removed_parent', 'No');
        Observer.Expect('removed_name', 'b');
        Observer.Expect('readd', '<a>\r\n  <c />\r\n  <b />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Remove_Root_Lone()
    var
        E: XmlElement;
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<a><b/></a>', Doc);
        Doc.GetRoot(Root);
        Root.Remove();
        Observer.Observe('has_root', Format(Doc.GetRoot(E)));
        E := XmlElement.Create('lone');
        asserterror E.Remove();
        Observer.ObserveError('lone_remove');
        Observer.Expect('has_root', 'No');
        Observer.Expect('lone_remove|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone_remove|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
