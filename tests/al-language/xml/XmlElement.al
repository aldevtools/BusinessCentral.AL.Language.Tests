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
    procedure Create_Name()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        Observer.Observe('name', E.Name());
        Observer.Observe('local', E.LocalName());
        Observer.Observe('ns', '[' + E.NamespaceUri() + ']');
        Observer.Observe('out', Str(E));
        Observer.Observe('empty', Format(E.IsEmpty()));
        Observer.Observe('haselements', Format(E.HasElements()));
        Observer.Observe('hasattrs', Format(E.HasAttributes()));
        Observer.Expect('name', 'a');
        Observer.Expect('local', 'a');
        Observer.Expect('ns', '[]');
        Observer.Expect('out', '<a />');
        Observer.Expect('empty', 'Yes');
        Observer.Expect('haselements', 'No');
        Observer.Expect('hasattrs', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Namespace()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a', 'urn:x');
        Observer.Observe('name', E.Name());
        Observer.Observe('local', E.LocalName());
        Observer.Observe('ns', E.NamespaceUri());
        Observer.Observe('out', Str(E));
        Observer.Expect('name', ':a');
        Observer.Expect('local', 'a');
        Observer.Expect('ns', 'urn:x');
        Observer.Expect('out', '<a xmlns="urn:x" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Content()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a', '', 'text');
        Observer.Observe('text', Str(E));
        E := XmlElement.Create('a', 'urn:x', XmlElement.Create('b'));
        Observer.Observe('child', Str(E));
        E := XmlElement.Create('a', '', XmlAttribute.Create('k', 'v'));
        Observer.Observe('attr', Str(E));
        E := XmlElement.Create('a', '', XmlAttribute.Create('k', 'v'), XmlText.Create('t'), XmlComment.Create('c'));
        Observer.Observe('mixed', Str(E));
        E := XmlElement.Create('a', '', XmlCData.Create('<x>'));
        Observer.Observe('cdata', Str(E));
        E := XmlElement.Create('a', '', XmlProcessingInstruction.Create('pi', 'data'));
        Observer.Observe('pi', Str(E));
        Observer.Expect('text', '<a>text</a>');
        Observer.Expect('child', '<a xmlns="urn:x">\r\n  <b xmlns="" />\r\n</a>');
        Observer.Expect('attr', '<a k="v" />');
        Observer.Expect('mixed', '<a k="v">t<!--c--></a>');
        Observer.Expect('cdata', '<a><![CDATA[<x>]]></a>');
        Observer.Expect('pi', '<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InvalidNames()
    var
        E: XmlElement;
    begin
        asserterror E := XmlElement.Create('');
        Observer.ObserveError('empty');
        asserterror E := XmlElement.Create('1a');
        Observer.ObserveError('digit_first');
        asserterror E := XmlElement.Create('a b');
        Observer.ObserveError('space');
        asserterror E := XmlElement.Create('a<b');
        Observer.ObserveError('lt');
        asserterror E := XmlElement.Create('a:b');
        Observer.ObserveError('colon');
        asserterror E := XmlElement.Create('a/b');
        Observer.ObserveError('slash');
        asserterror E := XmlElement.Create('-a');
        Observer.ObserveError('dash_first');
        asserterror E := XmlElement.Create('a&b');
        Observer.ObserveError('amp');
        E := XmlElement.Create('_a-b.c1');
        Observer.Observe('valid_chars', E.Name());
        E := XmlElement.Create('ä');
        Observer.Observe('unicode_name', E.Name());
        Observer.Expect('empty|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('empty|code', 'Argument');
        Observer.Expect('digit_first|text', 'The following exception was encountered when processing XML data: ''Name cannot begin with the ''1'' character, hexadecimal value 0x31.'' at line 0 and position 1.');
        Observer.Expect('digit_first|code', 'Xml:Xml');
        Observer.Expect('space|text', 'The following exception was encountered when processing XML data: ''The '' '' character, hexadecimal value 0x20, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('space|code', 'Xml:Xml');
        Observer.Expect('lt|text', 'The following exception was encountered when processing XML data: ''The ''<'' character, hexadecimal value 0x3C, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('lt|code', 'Xml:Xml');
        Observer.Expect('colon|text', 'The following exception was encountered when processing XML data: ''The '':'' character, hexadecimal value 0x3A, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('colon|code', 'Xml:Xml');
        Observer.Expect('slash|text', 'The following exception was encountered when processing XML data: ''The ''/'' character, hexadecimal value 0x2F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('slash|code', 'Xml:Xml');
        Observer.Expect('dash_first|text', 'The following exception was encountered when processing XML data: ''Name cannot begin with the ''-'' character, hexadecimal value 0x2D.'' at line 0 and position 1.');
        Observer.Expect('dash_first|code', 'Xml:Xml');
        Observer.Expect('amp|text', 'The following exception was encountered when processing XML data: ''The ''&'' character, hexadecimal value 0x26, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('amp|code', 'Xml:Xml');
        Observer.Expect('valid_chars', '_a-b.c1');
        Observer.Expect('unicode_name', 'ä');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Escaping()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a', '', '<&>"''');
        Observer.Observe('out', Str(E));
        Observer.Observe('inner', E.InnerText());
        Observer.Observe('innerxml', E.InnerXml());
        Observer.Expect('out', '<a>&lt;&amp;&gt;"''</a>');
        Observer.Expect('inner', '<&>"''');
        Observer.Expect('innerxml', '&lt;&amp;&gt;"''');
        Observer.Verify();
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
    procedure Navigation_Children_Namespaced()
    var
        E: XmlElement;
        L: XmlNodeList;
    begin
        Load('<a xmlns="urn:d" xmlns:p="urn:p"><b/><p:b/><p:c/></a>', E);
        L := E.GetChildElements('b');
        Observer.Observe('b_noNs', Format(L.Count()));
        L := E.GetChildElements('b', 'urn:d');
        Observer.Observe('b_d', Format(L.Count()));
        L := E.GetChildElements('b', 'urn:p');
        Observer.Observe('b_p', Format(L.Count()));
        L := E.GetChildElements('b', '');
        Observer.Observe('b_empty_ns', Format(L.Count()));
        L := E.GetChildElements('c', 'urn:p');
        Observer.Observe('c_p', Format(L.Count()));
        L := E.GetDescendantElements('b', 'urn:p');
        Observer.Observe('desc_b_p', Format(L.Count()));
        L := E.GetDescendantElements('b', 'urn:d');
        Observer.Observe('desc_b_d', Format(L.Count()));
        L := E.GetDescendantElements('b');
        Observer.Observe('desc_b', Format(L.Count()));
        Observer.Expect('b_noNs', '0');
        Observer.Expect('b_d', '1');
        Observer.Expect('b_p', '1');
        Observer.Expect('b_empty_ns', '0');
        Observer.Expect('c_p', '1');
        Observer.Expect('desc_b_p', '1');
        Observer.Expect('desc_b_d', '1');
        Observer.Expect('desc_b', '0');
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
    procedure AddAfterSelf_Root_Error()
    var
        E: XmlElement;
    begin
        Load('<a/>', E);
        asserterror E.AddAfterSelf(XmlElement.Create('b'));
        Observer.ObserveError('root_after_elem');
        asserterror E.AddBeforeSelf(XmlElement.Create('b'));
        Observer.ObserveError('root_before_elem');
        E.AddAfterSelf(XmlComment.Create('c'));
        Observer.Observe('root_after_comment', 'ok');
        E.AddBeforeSelf(XmlComment.Create('c'));
        Observer.Observe('root_before_comment', 'ok');
        E := XmlElement.Create('lone');
        asserterror E.AddAfterSelf(XmlElement.Create('b'));
        Observer.ObserveError('lone_after');
        asserterror E.AddBeforeSelf(XmlElement.Create('b'));
        Observer.ObserveError('lone_before');
        Observer.Expect('root_after_elem|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('root_after_elem|code', 'InvalidOperation');
        Observer.Expect('root_before_elem|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('root_before_elem|code', 'InvalidOperation');
        Observer.Expect('root_after_comment', 'ok');
        Observer.Expect('root_before_comment', 'ok');
        Observer.Expect('lone_after|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone_after|code', 'InvalidOperation');
        Observer.Expect('lone_before|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone_before|code', 'InvalidOperation');
        Observer.Verify();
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

    [Test]
    procedure RemoveNodes()
    var
        E: XmlElement;
    begin
        Load('<a x="1"><b/>t<!--c--></a>', E);
        E.RemoveNodes();
        Observer.Observe('out', Str(E));
        Observer.Observe('has_attr', Format(E.HasAttributes()));
        Observer.Observe('is_empty', Format(E.IsEmpty()));
        E.RemoveNodes();
        Observer.Observe('twice', Str(E));
        E := XmlElement.Create('e');
        E.RemoveNodes();
        Observer.Observe('empty_el', Str(E));
        Observer.Expect('out', '<a x="1" />');
        Observer.Expect('has_attr', 'Yes');
        Observer.Expect('is_empty', 'Yes');
        Observer.Expect('twice', '<a x="1" />');
        Observer.Expect('empty_el', '<e />');
        Observer.Verify();
    end;

    [Test]
    procedure IsEmpty_States()
    var
        E: XmlElement;
    begin
        Load('<a/>', E);
        Observer.Observe('selfclosed', Format(E.IsEmpty()));
        Load('<a></a>', E);
        Observer.Observe('explicit_empty', Format(E.IsEmpty()));
        Load('<a> </a>', E);
        Observer.Observe('space', Format(E.IsEmpty()));
        Load('<a x="1"/>', E);
        Observer.Observe('attr_only', Format(E.IsEmpty()));
        Load('<a><b/></a>', E);
        Observer.Observe('child', Format(E.IsEmpty()));
        Load('<a></a>', E);
        Observer.Observe('explicit_out', Str(E));
        E := XmlElement.Create('x', '', '');
        Observer.Observe('create_empty_text', Str(E));
        Observer.Observe('create_empty_text_isempty', Format(E.IsEmpty()));
        Observer.Expect('selfclosed', 'Yes');
        Observer.Expect('explicit_empty', 'No');
        Observer.Expect('space', 'No');
        Observer.Expect('attr_only', 'Yes');
        Observer.Expect('child', 'No');
        Observer.Expect('explicit_out', '<a></a>');
        Observer.Expect('create_empty_text', '<x></x>');
        Observer.Expect('create_empty_text_isempty', 'No');
        Observer.Verify();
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

    // Corpus issue 671 item 97 (microsoft/AL#5851): in XmlElement.Create(Name, Text) the second text is the namespace URI, also when
    // it is no URI.
    [Test]
    procedure Create_Second_Text_Is_Namespace()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('name', 'content');
        Observer.Observe('two_texts_out', Str(E));
        Observer.Observe('two_texts_ns', '[' + E.NamespaceUri() + ']');
        Observer.Observe('two_texts_inner', '[' + E.InnerText() + ']');
        E := XmlElement.Create('name', 'content', 'x');
        Observer.Observe('three_texts_out', Str(E));
        E := XmlElement.Create('name', XmlText.Create('content'));
        Observer.Observe('xmltext_out', Str(E));
        Observer.Expect('two_texts_out', '<name xmlns="content" />');
        Observer.Expect('two_texts_ns', '[content]');
        Observer.Expect('two_texts_inner', '[]');
        Observer.Expect('three_texts_out', '<name xmlns="content">x</name>');
        Observer.Expect('xmltext_out', '<name>content</name>');
        Observer.Verify();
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

    // Added (al-runner issue 7998): a value that is neither text nor an XML node as the content of XmlElement.Create(name, namespace, content)
    // and of XmlElement.Add(content), one test per type and value; each test observes both routes (the 'create' and the 'add' observations). The content is written
    // in the XML (invariant) form: every test pins the literal text and also compares InnerText() with Format(value, 0, 9) ('create format9' and 'add format9').
    // An undefined Date, Time, DateTime and an empty RecordId give an element with start and end tag and no text.

    [Test]
    procedure XmlElement_CreateAndAdd_IntegerContent_WritesTheNumber()
    // CLAIM: an Integer as content is written as its number, 5, and equals Format(V, 0, 9), through Create and through Add
    var
        V: Integer;
        E: XmlElement;
    begin
        V := 5;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '5' + '</a>');
        Observer.Expect('create inner', '5');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '5' + '</a>');
        Observer.Expect('add inner', '5');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_NegativeIntegerContent_WritesTheSign()
    // CLAIM: a negative Integer as content is written with its minus sign, -12, and equals Format(V, 0, 9)
    var
        V: Integer;
        E: XmlElement;
    begin
        V := -12;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '-12' + '</a>');
        Observer.Expect('create inner', '-12');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '-12' + '</a>');
        Observer.Expect('add inner', '-12');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_BigIntegerContent_WritesAllDigits()
    // CLAIM: a BigInteger as content is written with all its digits, 12345678901, and equals Format(V, 0, 9)
    var
        V: BigInteger;
        E: XmlElement;
    begin
        V := 12345678901L;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '12345678901' + '</a>');
        Observer.Expect('create inner', '12345678901');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '12345678901' + '</a>');
        Observer.Expect('add inner', '12345678901');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_DecimalContent_WritesNoThousandsSeparator()
    // CLAIM: a Decimal as content is written without a thousands separator, 1234.5, and equals Format(V, 0, 9)
    var
        V: Decimal;
        E: XmlElement;
    begin
        V := 1234.5;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '1234.5' + '</a>');
        Observer.Expect('create inner', '1234.5');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '1234.5' + '</a>');
        Observer.Expect('add inner', '1234.5');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_DecimalContent_WritesNineDecimalPlaces()
    // CLAIM: a Decimal with nine decimal places keeps all of them, 0.123456789, and equals Format(V, 0, 9)
    var
        V: Decimal;
        E: XmlElement;
    begin
        V := 0.123456789;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '0.123456789' + '</a>');
        Observer.Expect('create inner', '0.123456789');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '0.123456789' + '</a>');
        Observer.Expect('add inner', '0.123456789');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_DecimalZeroContent_WritesZero()
    // CLAIM: a Decimal zero as content is written as 0 and equals Format(V, 0, 9)
    var
        V: Decimal;
        E: XmlElement;
    begin
        V := 0;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '0' + '</a>');
        Observer.Expect('create inner', '0');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '0' + '</a>');
        Observer.Expect('add inner', '0');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_BooleanTrueContent_WritesTrue()
    // CLAIM: a Boolean true as content is written as the text true and equals Format(V, 0, 9)
    var
        V: Boolean;
        E: XmlElement;
    begin
        V := true;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + 'true' + '</a>');
        Observer.Expect('create inner', 'true');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + 'true' + '</a>');
        Observer.Expect('add inner', 'true');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_BooleanFalseContent_WritesFalse()
    // CLAIM: a Boolean false as content is written as the text false and equals Format(V, 0, 9)
    var
        V: Boolean;
        E: XmlElement;
    begin
        V := false;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + 'false' + '</a>');
        Observer.Expect('create inner', 'false');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + 'false' + '</a>');
        Observer.Expect('add inner', 'false');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_DateContent_WritesIsoDate()
    // CLAIM: a Date as content is written as an ISO date, 2026-03-05, and equals Format(V, 0, 9)
    var
        V: Date;
        E: XmlElement;
    begin
        V := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '2026-03-05' + '</a>');
        Observer.Expect('create inner', '2026-03-05');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '2026-03-05' + '</a>');
        Observer.Expect('add inner', '2026-03-05');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_UndefinedDateContent_WritesEmptyElement()
    // CLAIM: an undefined Date (0D) as content gives an element with start and end tag and no text, equal to Format(V, 0, 9)
    var
        V: Date;
        E: XmlElement;
    begin
        V := 0D;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '' + '</a>');
        Observer.Expect('create inner', '');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '' + '</a>');
        Observer.Expect('add inner', '');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_TimeContent_WritesHoursMinutesSeconds()
    // CLAIM: a Time as content is written as hours:minutes:seconds, 14:30:15, and equals Format(V, 0, 9)
    var
        V: Time;
        E: XmlElement;
    begin
        V := 143015T;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '14:30:15' + '</a>');
        Observer.Expect('create inner', '14:30:15');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '14:30:15' + '</a>');
        Observer.Expect('add inner', '14:30:15');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_UndefinedTimeContent_WritesEmptyElement()
    // CLAIM: an undefined Time (0T) as content gives an element with start and end tag and no text, equal to Format(V, 0, 9)
    var
        V: Time;
        E: XmlElement;
    begin
        V := 0T;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '' + '</a>');
        Observer.Expect('create inner', '');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '' + '</a>');
        Observer.Expect('add inner', '');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_UndefinedDateTimeContent_WritesEmptyElement()
    // CLAIM: an undefined DateTime (0DT) as content gives an element with start and end tag and no text, equal to Format(V, 0, 9)
    var
        V: DateTime;
        E: XmlElement;
    begin
        V := 0DT;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '' + '</a>');
        Observer.Expect('create inner', '');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '' + '</a>');
        Observer.Expect('add inner', '');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_DurationContent_WritesIsoDuration()
    // CLAIM: a Duration as content is written as an ISO 8601 duration, P0DT0H1M30.0S, and equals Format(V, 0, 9)
    var
        V: Duration;
        E: XmlElement;
    begin
        V := 90000;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + 'P0DT0H1M30.0S' + '</a>');
        Observer.Expect('create inner', 'P0DT0H1M30.0S');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + 'P0DT0H1M30.0S' + '</a>');
        Observer.Expect('add inner', 'P0DT0H1M30.0S');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_GuidContent_WritesTheGuidInBraces()
    // CLAIM: a Guid as content is written in braces and equals Format(V, 0, 9)
    var
        V: Guid;
        E: XmlElement;
    begin
        Evaluate(V, '{11111111-2222-3333-4444-555555555555}');
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '{11111111-2222-3333-4444-555555555555}' + '</a>');
        Observer.Expect('create inner', '{11111111-2222-3333-4444-555555555555}');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '{11111111-2222-3333-4444-555555555555}' + '</a>');
        Observer.Expect('add inner', '{11111111-2222-3333-4444-555555555555}');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_EmptyGuidContent_WritesZeroGuid()
    // CLAIM: an empty Guid as content is written as the all-zero Guid in braces and equals Format(V, 0, 9)
    var
        V: Guid;
        E: XmlElement;
    begin
        Clear(V);
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '{00000000-0000-0000-0000-000000000000}' + '</a>');
        Observer.Expect('create inner', '{00000000-0000-0000-0000-000000000000}');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '{00000000-0000-0000-0000-000000000000}' + '</a>');
        Observer.Expect('add inner', '{00000000-0000-0000-0000-000000000000}');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_OptionContent_WritesTheOrdinalNotTheName()
    // CLAIM: an Option as content is written as the ordinal, not the member name, and equals Format(V, 0, 9)
    var
        V: Option A,B,C;
        E: XmlElement;
    begin
        V := V::B;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '1' + '</a>');
        Observer.Expect('create inner', '1');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '1' + '</a>');
        Observer.Expect('add inner', '1');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_EnumContent_WritesTheOrdinalNotTheCaption()
    // CLAIM: an Enum as content is written as the ordinal, not the caption, and equals Format(V, 0, 9)
    var
        V: Enum "Sales Document Type";
        E: XmlElement;
    begin
        V := V::Order;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '1' + '</a>');
        Observer.Expect('create inner', '1');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '1' + '</a>');
        Observer.Expect('add inner', '1');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_CodeContent_WritesTheCodeValue()
    // CLAIM: a Code as content is written as its value in upper case and equals Format(V, 0, 9)
    var
        V: Code[10];
        E: XmlElement;
    begin
        V := 'ab 1';
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + 'AB 1' + '</a>');
        Observer.Expect('create inner', 'AB 1');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + 'AB 1' + '</a>');
        Observer.Expect('add inner', 'AB 1');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_TextContent_WritesTheText()
    // CLAIM: a Text as content is written as it is and equals Format(V, 0, 9)
    var
        V: Text;
        E: XmlElement;
    begin
        V := 'text 1';
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + 'text 1' + '</a>');
        Observer.Expect('create inner', 'text 1');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + 'text 1' + '</a>');
        Observer.Expect('add inner', 'text 1');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_CharContent_WritesTheCharacter()
    // CLAIM: a Char as content is written as the character, not its number, and equals Format(V, 0, 9)
    var
        V: Char;
        E: XmlElement;
    begin
        V := 65;
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + 'A' + '</a>');
        Observer.Expect('create inner', 'A');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + 'A' + '</a>');
        Observer.Expect('add inner', 'A');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_EmptyRecordIdContent_WritesEmptyElement()
    // CLAIM: an empty RecordId as content gives an element with start and end tag and no text, equal to Format(V, 0, 9)
    var
        V: RecordId;
        E: XmlElement;
    begin
        Clear(V);
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create inner', E.InnerText());
        Observer.Expect('create out', '<a xmlns="urn:x">' + '' + '</a>');
        Observer.Expect('create inner', '');
        Observer.Observe('create format9', E.InnerText());
        Observer.Expect('create format9', Format(V, 0, 9));
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add inner', E.InnerText());
        Observer.Expect('add out', '<a>' + '' + '</a>');
        Observer.Expect('add inner', '');
        Observer.Observe('add format9', E.InnerText());
        Observer.Expect('add format9', Format(V, 0, 9));
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_CreateAndAdd_DateTimeContent_WritesTheFormat9UtcText()
    // CLAIM: a DateTime as content is written as the 20-character UTC text that Format(V, 0, 9) gives, ending in Z
    var
        V: DateTime;
        E: XmlElement;
        Written: Text;
    begin
        // The XML text is compared with Format(V, 0, 9), which is not enough on its own, so the form of the text is pinned as literals as well:
        // 20 characters, the year and month, the separators T : : and the trailing Z. The rest of the value is not pinned (time zone of the session).
        V := CreateDateTime(DMY2Date(5, 3, 2026), 143015T);
        Written := Format(V, 0, 9);
        E := XmlElement.Create('a', 'urn:x', V);
        Observer.Observe('create out', Str(E));
        Observer.Observe('create length', Format(StrLen(E.InnerText())));
        Observer.Observe('create year and month', CopyStr(E.InnerText(), 1, 7));
        Observer.Observe('create separators', CopyStr(E.InnerText(), 11, 1) + CopyStr(E.InnerText(), 14, 1) + CopyStr(E.InnerText(), 17, 1) + CopyStr(E.InnerText(), 20, 1));
        Observer.Expect('create out', '<a xmlns="urn:x">' + Written + '</a>');
        Observer.Expect('create length', '20');
        Observer.Expect('create year and month', '2026-03');
        Observer.Expect('create separators', 'T::Z');
        E := XmlElement.Create('a');
        E.Add(V);
        Observer.Observe('add out', Str(E));
        Observer.Observe('add length', Format(StrLen(E.InnerText())));
        Observer.Observe('add year and month', CopyStr(E.InnerText(), 1, 7));
        Observer.Observe('add separators', CopyStr(E.InnerText(), 11, 1) + CopyStr(E.InnerText(), 14, 1) + CopyStr(E.InnerText(), 17, 1) + CopyStr(E.InnerText(), 20, 1));
        Observer.Expect('add out', '<a>' + Written + '</a>');
        Observer.Expect('add length', '20');
        Observer.Expect('add year and month', '2026-03');
        Observer.Expect('add separators', 'T::Z');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_SiblingContent_ValuesAndTextsJoinIntoOneTextNode()
    // CLAIM: several values or texts given to AddAfterSelf, AddBeforeSelf or ReplaceWith make one text node
    var
        E: XmlElement;
        C: XmlElement;
        D1: Date;
        D2: Date;
    begin
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        D1 := DMY2Date(5, 3, 2026);
        D2 := DMY2Date(6, 3, 2026);
        C.AddAfterSelf(D1, D2);
        ObserveContent('after dates', E, '<r><c />2026-03-052026-03-06</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf('s', 't');
        ObserveContent('after texts', E, '<r><c />st</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(D1, 't');
        ObserveContent('before date text', E, '<r>2026-03-05t<c /></r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(1.5, -2);
        ObserveContent('before decimals', E, '<r>1.5-2<c /></r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(D1, D2);
        ObserveContent('replace dates', E, '<r>2026-03-052026-03-06</r>', 1);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith('s', 't');
        ObserveContent('replace texts', E, '<r>st</r>', 1);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(true);
        ObserveContent('replace boolean', E, '<r>true</r>', 1);
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_ReplaceNodesAndAdd_ValuesJoinTexts_ZeroDateAddsNoNode()
    // CLAIM: ReplaceNodes, AddFirst and Add join values with texts, and 0D adds no node
    var
        E: XmlElement;
        C: XmlElement;
        D1: Date;
        D2: Date;
    begin
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        D1 := DMY2Date(5, 3, 2026);
        D2 := DMY2Date(6, 3, 2026);
        E.ReplaceNodes(D1, D2);
        ObserveContent('replace nodes dates', E, '<r>2026-03-052026-03-06</r>', 1);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        E.ReplaceNodes(1, XmlElement.Create('d'), 'u', false);
        ObserveContent('replace nodes mixed', E, '<r>1<d />ufalse</r>', 3);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        E.AddFirst(D1, 't');
        ObserveContent('add first', E, '<r>2026-03-05t<c /></r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        E.Add('s');
        E.Add(D1);
        E.Add(5);
        ObserveContent('add after text', E, '<r><c />s2026-03-055</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf(0D);
        ObserveContent('after zero date', E, '<r><c /></r>', 1);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(0D);
        ObserveContent('replace with zero date', E, '<r></r>', 0);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        E.ReplaceNodes(0D);
        ObserveContent('replace nodes zero date', E, '<r></r>', 0);
        Observer.Verify();
    end;

    [Test]
    procedure XmlText_SiblingValueContent_AfterSelfAppendsToTheText()
    // CLAIM: a value added after an XmlText becomes part of that text node, and ReplaceWith of the text writes the value
    var
        E: XmlElement;
        C: XmlElement;
        T: XmlText;
        D1: Date;
    begin
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        D1 := DMY2Date(5, 3, 2026);
        T := XmlText.Create('x');
        E.Add(T);
        T.AddAfterSelf(D1);
        ObserveContent('text after date', E, '<r><c />x2026-03-05</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        T := XmlText.Create('x');
        E.Add(T);
        T.ReplaceWith(1.5);
        ObserveContent('text replaced', E, '<r><c />1.5</r>', 2);
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_Add_LabelDateFormulaByteAndVariantContent()
    // CLAIM: a Label, a DateFormula and a Variant that holds a value are written as that value; a Byte 65 is written as the character A
    var
        E: XmlElement;
        C: XmlElement;
        F: DateFormula;
        B: Byte;
        V: Variant;
        D1: Date;
        Dec: Decimal;
        Lbl: Label 'La <b>', Locked = true;
    begin
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        E.Add(Lbl);
        ObserveContent('label', E, '<r><c />La &lt;b&gt;</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        Evaluate(F, '<1M+2D>');
        E.Add(F);
        ObserveContent('date formula', E, '<r><c />1M+2D</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        B := 65;
        E.Add(B);
        ObserveContent('byte', E, '<r><c />A</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        D1 := DMY2Date(5, 3, 2026);
        V := D1;
        E.Add(V);
        ObserveContent('variant date', E, '<r><c />2026-03-05</r>', 2);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        Dec := -1234567.25;
        V := Dec;
        E.Add(V);
        ObserveContent('variant decimal', E, '<r><c />-1234567.25</r>', 2);
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_Content_ValueBehindText_IsAppendedToTheTextNode()
    // CLAIM: a value inserted behind a text node is appended to that node, and not to a CDATA node or the text after it
    var
        E: XmlElement;
        C: XmlElement;
        X: XmlText;
        Z: XmlText;
        CD: XmlCData;
        D: Date;
    begin
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(D);
        ObserveNodes('before element', E, 'T[x2026-03-05]E[c]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(D);
        ObserveNodes('replace element', E, 'T[x2026-03-05]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(D, 1.5);
        ObserveNodes('two values', E, 'T[x2026-03-051.5]E[c]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf('s', D);
        ObserveNodes('text and value', E, 'T[xs2026-03-05]E[c]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(D, XmlElement.Create('d'));
        ObserveNodes('value and element', E, 'T[x2026-03-05]E[d]E[c]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(XmlElement.Create('d'), D);
        ObserveNodes('element and value', E, 'T[x]E[d]T[2026-03-05]E[c]');
        E := XmlElement.Create('r');
        E.Add(XmlCData.Create('x'));
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(D);
        ObserveNodes('behind CDATA', E, 'CD[x]T[2026-03-05]E[c]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        Z := XmlText.Create('z');
        E.Add(Z);
        C.ReplaceWith(D);
        ObserveNodes('text after stays', E, 'T[x2026-03-05]T[z]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        Z.AddBeforeSelf(D);
        ObserveNodes('before a text', E, 'T[x2026-03-05]T[z]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        CD := XmlCData.Create('q');
        E.Add(CD);
        CD.ReplaceWith(D);
        ObserveNodes('CDATA replaced', E, 'T[x2026-03-05]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.Add(D);
        ObserveNodes('add', E, 'T[x2026-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_Content_ValueBehindXmlText_TextNodeThenValue()
    // CLAIM: a value after an XmlText argument is appended to that text
    var
        E: XmlElement;
        C: XmlElement;
        X: XmlText;
        Z: XmlText;
        CD: XmlCData;
        D: Date;
    begin
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(XmlText.Create('t'), D);
        ObserveNodes('before element', E, 'T[x]T[t2026-03-05]E[c]');
        E := XmlElement.Create('r');
        E := XmlElement.Create('r', '', XmlText.Create('t'), D);
        ObserveNodes('create', E, 'T[t2026-03-05]');
        E := XmlElement.Create('r');
        E.Add(XmlText.Create('t'), D);
        ObserveNodes('add', E, 'T[t2026-03-05]');
        E := XmlElement.Create('r');
        E.AddFirst(XmlText.Create('t'), D);
        ObserveNodes('add first', E, 'T[t2026-03-05]');
        E := XmlElement.Create('r');
        E.ReplaceNodes(XmlText.Create('t'), D);
        ObserveNodes('replace nodes', E, 'T[t2026-03-05]');
        E := XmlElement.Create('r');
        E.ReplaceNodes(D, XmlAttribute.Create('n', 'v'), D);
        ObserveNodes('attribute between values', E, 'T[2026-03-052026-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_Content_ValueBeforeAttributeSibling_IsNotWritten()
    // CLAIM: a value right before an attribute given as a sibling is not written
    var
        E: XmlElement;
        C: XmlElement;
        X: XmlText;
        Z: XmlText;
        CD: XmlCData;
        D: Date;
    begin
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddBeforeSelf(D, XmlAttribute.Create('n', 'v'));
        Observer.ObserveError('beside an element error');
        Observer.Expect('beside an element error|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('beside an element error|code', 'Argument');
        ObserveNodes('beside an element', E, 'T[x]E[c]');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddAfterSelf(D, XmlAttribute.Create('n', 'v'));
        Observer.ObserveError('beside a text error');
        Observer.Expect('beside a text error|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('beside a text error|code', 'Argument');
        ObserveNodes('beside a text', E, 'T[x]');
        Observer.Verify();
    end;

    local procedure ObserveNodes(Cell: Text; E: XmlElement; Expected: Text)
    var
        L: XmlNodeList;
        N: XmlNode;
        Nodes: Text;
    begin
        L := E.GetChildNodes();
        foreach N in L do
            if N.IsXmlText() then
                Nodes += 'T[' + N.AsXmlText().Value() + ']'
            else
                if N.IsXmlCData() then
                    Nodes += 'CD[' + N.AsXmlCData().Value() + ']'
                else
                    Nodes += 'E[' + N.AsXmlElement().Name() + ']';
        Observer.Observe(Cell, Nodes);
        Observer.Expect(Cell, Expected);
    end;

    local procedure ObserveContent(Cell: Text; E: XmlElement; Expected: Text; Nodes: Integer)
    var
        L: XmlNodeList;
        Txt: Text;
        LineFeed: Char;
        CarriageReturn: Char;
    begin
        // The indented output of WriteTo is compared without its line breaks and indentation.
        LineFeed := 10;
        CarriageReturn := 13;
        E.WriteTo(Txt);
        Txt := Txt.Replace(Format(CarriageReturn), '').Replace(Format(LineFeed), '').Replace('  <', '<');
        L := E.GetChildNodes();
        Observer.Observe(Cell, Txt);
        Observer.Observe(Cell + ' nodes', Format(L.Count()));
        Observer.Expect(Cell, Expected);
        Observer.Expect(Cell + ' nodes', Format(Nodes));
    end;
}
