// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57122 "LT XmT Element Add"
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
    procedure Add_Basic()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        E.Add(XmlElement.Create('b'));
        E.Add(XmlElement.Create('c'));
        Observer.Observe('add', Str(E));
        E.AddFirst(XmlElement.Create('first'));
        Observer.Observe('addfirst', Str(E));
        E.Add(XmlText.Create('tail'));
        Observer.Observe('addtext', Str(E));
        E.Add(XmlComment.Create('cm'));
        Observer.Observe('addcomment', Str(E));
        E.Add(XmlAttribute.Create('k', 'v'));
        Observer.Observe('addattr', Str(E));
        asserterror E.AddFirst(XmlAttribute.Create('k2', 'v2'));
        Observer.ObserveError('af296');
        Observer.Observe('addfirstattr', Str(E));
        Observer.Expect('add', '<a>\r\n  <b />\r\n  <c />\r\n</a>');
        Observer.Expect('addfirst', '<a>\r\n  <first />\r\n  <b />\r\n  <c />\r\n</a>');
        Observer.Expect('addtext', '<a>\r\n  <first />\r\n  <b />\r\n  <c />tail</a>');
        Observer.Expect('addcomment', '<a>\r\n  <first />\r\n  <b />\r\n  <c />tail<!--cm--></a>');
        Observer.Expect('addattr', '<a k="v">\r\n  <first />\r\n  <b />\r\n  <c />tail<!--cm--></a>');
        Observer.Expect('af296|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('af296|code', 'Argument');
        Observer.Expect('addfirstattr', '<a k="v">\r\n  <first />\r\n  <b />\r\n  <c />tail<!--cm--></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Multiple()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        E.Add(XmlElement.Create('b'), XmlElement.Create('c'), XmlText.Create('t'));
        Observer.Observe('multi', Str(E));
        E.AddFirst(XmlElement.Create('x'), XmlElement.Create('y'));
        Observer.Observe('first_multi', Str(E));
        E.Add('plain text');
        Observer.Observe('text_overload', Str(E));
        Observer.Expect('multi', '<a>\r\n  <b />\r\n  <c />t</a>');
        Observer.Expect('first_multi', '<a>\r\n  <x />\r\n  <y />\r\n  <b />\r\n  <c />t</a>');
        Observer.Expect('text_overload', '<a>\r\n  <x />\r\n  <y />\r\n  <b />\r\n  <c />tplain text</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Add_DuplicateAttribute()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        E.Add(XmlAttribute.Create('k', 'v'));
        asserterror E.Add(XmlAttribute.Create('k', 'w'));
        Observer.ObserveError('dup');
        Observer.Observe('out', Str(E));
        Observer.Expect('dup|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('dup|code', 'InvalidOperation');
        Observer.Expect('out', '<a k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Add_AlreadyParented_Node()
    var
        A: XmlElement;
        B: XmlElement;
        C: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
    begin
        Load('<a><c/></a>', A);
        L := A.GetChildElements('c');
        L.Get(1, N);
        C := N.AsXmlElement();
        B := XmlElement.Create('b');
        B.Add(C);
        Observer.Observe('b', Str(B));
        Observer.Observe('a_after', Str(A));
        Observer.Expect('b', '<b>\r\n  <c />\r\n</b>');
        Observer.Expect('a_after', '<a>\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Self_Error()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        E.Add(E);
        Observer.Observe('self', 'no error');
        Observer.Observe('out', Str(E));
        Observer.Expect('self', 'no error');
        Observer.Expect('out', '<a>\r\n  <a />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Ancestor_Error()
    var
        A: XmlElement;
        B: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
    begin
        Load('<a><b/></a>', A);
        L := A.GetChildElements('b');
        L.Get(1, N);
        B := N.AsXmlElement();
        B.Add(A);
        Observer.Observe('ancestor', 'no error');
        Observer.Expect('ancestor', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Element_To_Uninitialized_Arg()
    var
        E: XmlElement;
        Child: XmlElement;
    begin
        E := XmlElement.Create('a');
        asserterror E.Add(Child);
        Observer.ObserveError('add_default');
        Observer.Expect('add_default|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('add_default|code', 'NotInitialized');
        Observer.Verify();
    end;
}
