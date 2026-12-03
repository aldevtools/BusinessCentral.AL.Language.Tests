// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 73401 "LT XmT Element"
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
    procedure Names_Prefixed()
    var
        E: XmlElement;
        Child: XmlElement;
        Kids: XmlNodeList;
        N: XmlNode;
    begin
        Load('<p:a xmlns:p="urn:p" xmlns="urn:d"><b/><p:c/></p:a>', E);
        Observer.Observe('name', E.Name());
        Observer.Observe('local', E.LocalName());
        Observer.Observe('ns', E.NamespaceUri());
        Kids := E.GetChildElements();
        Kids.Get(1, N);
        Child := N.AsXmlElement();
        Observer.Observe('b_name', Child.Name());
        Observer.Observe('b_ns', Child.NamespaceUri());
        Kids.Get(2, N);
        Child := N.AsXmlElement();
        Observer.Observe('c_name', Child.Name());
        Observer.Observe('c_local', Child.LocalName());
        Observer.Observe('c_ns', Child.NamespaceUri());
        Observer.Expect('name', 'p:a');
        Observer.Expect('local', 'a');
        Observer.Expect('ns', 'urn:p');
        Observer.Expect('b_name', ':b');
        Observer.Expect('b_ns', 'urn:d');
        Observer.Expect('c_name', 'p:c');
        Observer.Expect('c_local', 'c');
        Observer.Expect('c_ns', 'urn:p');
        Observer.Verify();
    end;

    [Test]
    procedure Navigation_Children()
    var
        E: XmlElement;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<a><b/>t<c><d/></c><!--x--><b/></a>', E);
        L := E.GetChildNodes();
        Observer.Observe('child_nodes', Format(L.Count()));
        L := E.GetChildElements();
        Observer.Observe('child_elems', Format(L.Count()));
        L := E.GetChildElements('b');
        Observer.Observe('child_b', Format(L.Count()));
        L := E.GetChildElements('d');
        Observer.Observe('child_d', Format(L.Count()));
        L := E.GetChildElements('B');
        Observer.Observe('child_B_case', Format(L.Count()));
        L := E.GetDescendantElements();
        Observer.Observe('desc_elems', Format(L.Count()));
        L := E.GetDescendantElements('d');
        Observer.Observe('desc_d', Format(L.Count()));
        L := E.GetDescendantElements('b');
        Observer.Observe('desc_b', Format(L.Count()));
        L := E.GetDescendantNodes();
        Observer.Observe('desc_nodes', Format(L.Count()));
        L.Get(1, N);
        Observer.Observe('first_desc_isel', Format(N.IsXmlElement()));
        L.Get(2, N);
        Observer.Observe('second_desc_istext', Format(N.IsXmlText()));
        Observer.Observe('has_elements', Format(E.HasElements()));
        Observer.Expect('child_nodes', '5');
        Observer.Expect('child_elems', '3');
        Observer.Expect('child_b', '2');
        Observer.Expect('child_d', '0');
        Observer.Expect('child_B_case', '0');
        Observer.Expect('desc_elems', '4');
        Observer.Expect('desc_d', '1');
        Observer.Expect('desc_b', '2');
        Observer.Expect('desc_nodes', '6');
        Observer.Expect('first_desc_isel', 'Yes');
        Observer.Expect('second_desc_istext', 'Yes');
        Observer.Expect('has_elements', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Navigation_Parent_Document()
    var
        E: XmlElement;
        Child: XmlElement;
        Par: XmlElement;
        Doc: XmlDocument;
        Doc2: XmlDocument;
        L: XmlNodeList;
        N: XmlNode;
        Txt: Text;
    begin
        Load('<a><b><c/></b></a>', E);
        L := E.GetDescendantElements('c');
        L.Get(1, N);
        Child := N.AsXmlElement();
        Observer.Observe('c_parent', Format(Child.GetParent(Par)));
        Observer.Observe('c_parent_name', Par.Name());
        Observer.Observe('b_parent', Format(Par.GetParent(Par)));
        Observer.Observe('a_name', Par.Name());
        Observer.Observe('root_parent', Format(Par.GetParent(Par)));
        Observer.Observe('c_doc', Format(Child.GetDocument(Doc)));
        Doc.WriteTo(Txt);
        Observer.Observe('c_doc_out', Txt);
        E := XmlElement.Create('lone');
        Observer.Observe('lone_parent', Format(E.GetParent(Par)));
        Observer.Observe('lone_doc', Format(E.GetDocument(Doc2)));
        Observer.Expect('c_parent', 'Yes');
        Observer.Expect('c_parent_name', 'b');
        Observer.Expect('b_parent', 'Yes');
        Observer.Expect('a_name', 'a');
        Observer.Expect('root_parent', 'No');
        Observer.Expect('c_doc', 'Yes');
        Observer.Expect('c_doc_out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b>\r\n    <c />\r\n  </b>\r\n</a>');
        Observer.Expect('lone_parent', 'No');
        Observer.Expect('lone_doc', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure AddAfterBefore_Self()
    var
        E: XmlElement;
        B: XmlElement;
        C: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
    begin
        Load('<a><b/><c/></a>', E);
        L := E.GetChildElements('b');
        L.Get(1, N);
        B := N.AsXmlElement();
        B.AddAfterSelf(XmlElement.Create('after'));
        Observer.Observe('after', Str(E));
        B.AddBeforeSelf(XmlElement.Create('before'));
        Observer.Observe('before', Str(E));
        B.AddAfterSelf(XmlText.Create('t'));
        Observer.Observe('after_text', Str(E));
        B.AddBeforeSelf(XmlComment.Create('c'));
        Observer.Observe('before_comment', Str(E));
        B.AddAfterSelf(XmlElement.Create('m1'), XmlElement.Create('m2'));
        Observer.Observe('after_multi', Str(E));
        B.AddBeforeSelf(XmlElement.Create('n1'), XmlElement.Create('n2'));
        Observer.Observe('before_multi', Str(E));
        Observer.Expect('after', '<a>\r\n  <b />\r\n  <after />\r\n  <c />\r\n</a>');
        Observer.Expect('before', '<a>\r\n  <before />\r\n  <b />\r\n  <after />\r\n  <c />\r\n</a>');
        Observer.Expect('after_text', '<a>\r\n  <before />\r\n  <b />t<after /><c /></a>');
        Observer.Expect('before_comment', '<a>\r\n  <before />\r\n  <!--c-->\r\n  <b />t<after /><c /></a>');
        Observer.Expect('after_multi', '<a>\r\n  <before />\r\n  <!--c-->\r\n  <b />\r\n  <m1 />\r\n  <m2 />t<after /><c /></a>');
        Observer.Expect('before_multi', '<a>\r\n  <before />\r\n  <!--c-->\r\n  <n1 />\r\n  <n2 />\r\n  <b />\r\n  <m1 />\r\n  <m2 />t<after /><c /></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_Semantics()
    var
        A: XmlElement;
        B: XmlElement;
    begin
        Load('<a><b/></a>', A);
        B := A;
        B.Add(XmlElement.Create('c'));
        Observer.Observe('a_sees_change', Str(A));
        Observer.Observe('b', Str(B));
        Clear(B);
        Observer.Observe('a_after_clear', Str(A));
        Observer.Expect('a_sees_change', '<a>\r\n  <b />\r\n  <c />\r\n</a>');
        Observer.Expect('b', '<a>\r\n  <b />\r\n  <c />\r\n</a>');
        Observer.Expect('a_after_clear', '<a>\r\n  <b />\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_Clone_ViaNode()
    var
        A: XmlElement;
        B: XmlElement;
        N: XmlNode;
        Cl: XmlNode;
    begin
        Load('<a><b/></a>', A);
        N := A.AsXmlNode();
        Observer.Observe('node_out', Format(N.IsXmlElement()));
        B := N.AsXmlElement();
        B.Add(XmlText.Create('t'));
        Observer.Observe('shared', Str(A));
        Observer.Expect('node_out', 'Yes');
        Observer.Expect('shared', '<a>\r\n  <b />t</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Element_Uninitialized()
    var
        E: XmlElement;
        Txt: Text;
    begin
        asserterror Txt := E.Name();
        Observer.ObserveError('name');
        asserterror E.Add(XmlText.Create('x'));
        Observer.ObserveError('add');
        asserterror Txt := E.InnerText();
        Observer.ObserveError('inner');
        asserterror E.WriteTo(Txt);
        Observer.ObserveError('writeto');
        Observer.Expect('name|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('name|code', 'NotInitialized');
        Observer.Expect('add|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('add|code', 'NotInitialized');
        Observer.Expect('inner|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('inner|code', 'NotInitialized');
        Observer.Expect('writeto|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('writeto|code', 'NotInitialized');
        Observer.Verify();
    end;
}
