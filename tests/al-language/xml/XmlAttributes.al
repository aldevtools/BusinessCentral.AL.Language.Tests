// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73402
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 73402 "LT XmT Attributes"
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

    local procedure GA(E: XmlElement; Name: Text; var V: Text): Boolean
    var
        A: XmlAttribute;
    begin
        V := '';
        if E.Attributes().Get(Name, A) then begin
            V := A.Value();
            exit(true);
        end;
        exit(false);
    end;

    local procedure GA(E: XmlElement; Name: Text; Ns: Text; var V: Text): Boolean
    var
        A: XmlAttribute;
    begin
        V := '';
        if E.Attributes().Get(Name, Ns, A) then begin
            V := A.Value();
            exit(true);
        end;
        exit(false);
    end;

    local procedure Str(E: XmlElement): Text
    var
        Txt: Text;
    begin
        E.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure Attribute_Create()
    var
        A: XmlAttribute;
        Txt: Text;
    begin
        A := XmlAttribute.Create('k', 'v');
        Observer.Observe('name', A.Name());
        Observer.Observe('value', A.Value());
        Observer.Observe('local', A.LocalName());
        Observer.Observe('ns', '[' + A.NamespaceUri() + ']');
        A.WriteTo(Txt);
        Observer.Observe('writeto', Txt);
        A := XmlAttribute.Create('k', '');
        Observer.Observe('empty_value', '[' + A.Value() + ']');
        A.WriteTo(Txt);
        Observer.Observe('empty_writeto', Txt);
        Observer.Expect('name', 'k');
        Observer.Expect('value', 'v');
        Observer.Expect('local', 'k');
        Observer.Expect('ns', '[]');
        Observer.Expect('writeto', 'k="v"');
        Observer.Expect('empty_value', '[]');
        Observer.Expect('empty_writeto', 'k=""');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Create_Namespace()
    var
        A: XmlAttribute;
        E: XmlElement;
        Txt: Text;
    begin
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        Observer.Observe('name', A.Name());
        Observer.Observe('local', A.LocalName());
        Observer.Observe('ns', A.NamespaceUri());
        E := XmlElement.Create('e');
        E.Add(A);
        Observer.Observe('on_element', Str(E));
        Observer.Expect('name', 'p0:k');
        Observer.Expect('local', 'k');
        Observer.Expect('ns', 'urn:x');
        Observer.Expect('on_element', '<e p1:k="v" xmlns:p1="urn:x" />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Create_InvalidName()
    var
        A: XmlAttribute;
    begin
        asserterror A := XmlAttribute.Create('', 'v');
        Observer.ObserveError('empty');
        asserterror A := XmlAttribute.Create('a b', 'v');
        Observer.ObserveError('space');
        asserterror A := XmlAttribute.Create('1a', 'v');
        Observer.ObserveError('digit');
        asserterror A := XmlAttribute.Create('a=b', 'v');
        Observer.ObserveError('equals');
        A := XmlAttribute.Create('xmlns', 'urn:x');
        Observer.Observe('xmlns_name', A.Name());
        asserterror A := XmlAttribute.Create('xml:lang', 'en');
        Observer.ObserveError('af107');
        Observer.Observe('xml_lang', A.Name());
        Observer.Expect('empty|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('empty|code', 'Argument');
        Observer.Expect('space|text', 'The following exception was encountered when processing XML data: ''The '' '' character, hexadecimal value 0x20, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('space|code', 'Xml:Xml');
        Observer.Expect('digit|text', 'The following exception was encountered when processing XML data: ''Name cannot begin with the ''1'' character, hexadecimal value 0x31.'' at line 0 and position 1.');
        Observer.Expect('digit|code', 'Xml:Xml');
        Observer.Expect('equals|text', 'The following exception was encountered when processing XML data: ''The ''='' character, hexadecimal value 0x3D, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('equals|code', 'Xml:Xml');
        Observer.Expect('xmlns_name', 'xmlns');
        Observer.Expect('af107|text', 'The following exception was encountered when processing XML data: ''The '':'' character, hexadecimal value 0x3A, cannot be included in a name.'' at line 0 and position 4.');
        Observer.Expect('af107|code', 'Xml:Xml');
        Observer.Expect('xml_lang', 'xmlns');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Value_Escaping()
    var
        E: XmlElement;
        A: XmlAttribute;
    begin
        E := XmlElement.Create('e');
        E.SetAttribute('k', '<&>"''' + 'x');
        Observer.Observe('out', Str(E));
        E.Attributes().Get('k', A);
        Observer.Observe('value', A.Value());
        Observer.Expect('out', '<e k="&lt;&amp;&gt;&quot;''x" />');
        Observer.Expect('value', '<&>"''x');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Value_Newlines()
    var
        E: XmlElement;
        A: XmlAttribute;
        Lf: Text[1];
        Tab: Text[1];
    begin
        Lf[1] := 10;
        Tab[1] := 9;
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'a' + Lf + 'b' + Tab + 'c');
        Observer.Observe('out', Str(E));
        Load(Str(E), E);
        E.Attributes().Get('k', A);
        Observer.Observe('value', A.Value());
        Load('<e k="a' + Lf + 'b' + Tab + 'c"/>', E);
        E.Attributes().Get('k', A);
        Observer.Observe('normalized', A.Value());
        Observer.Expect('out', '<e k="a&#xA;b&#x9;c" />');
        Observer.Expect('value', 'a\nb\tc');
        Observer.Expect('normalized', 'a b c');
        Observer.Verify();
    end;

    [Test]
    procedure SetGet_Attribute()
    var
        E: XmlElement;
        V: Text;
    begin
        E := XmlElement.Create('e');
        E.SetAttribute('a', '1');
        Observer.Observe('get_a', Format(GA(E, 'a', V)));
        Observer.Observe('value', V);
        Observer.Observe('get_missing', Format(GA(E, 'zz', V)));
        Observer.Observe('value_missing', '[' + V + ']');
        E.SetAttribute('a', '2');
        GA(E, 'a', V);
        Observer.Observe('overwritten', V);
        Observer.Observe('out', Str(E));
        E.SetAttribute('b', '');
        Observer.Observe('empty', Str(E));
        Observer.Observe('hasattrs', Format(E.HasAttributes()));
        Observer.Observe('count', Format(E.Attributes().Count()));
        Observer.Expect('get_a', 'Yes');
        Observer.Expect('value', '1');
        Observer.Expect('get_missing', 'No');
        Observer.Expect('value_missing', '[]');
        Observer.Expect('overwritten', '2');
        Observer.Expect('out', '<e a="2" />');
        Observer.Expect('empty', '<e a="2" b="" />');
        Observer.Expect('hasattrs', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure SetGet_Attribute_Namespace()
    var
        E: XmlElement;
        V: Text;
    begin
        E := XmlElement.Create('e');
        E.SetAttribute('a', 'urn:x', '1');
        Observer.Observe('set_ns', Str(E));
        Observer.Observe('get_ns', Format(GA(E, 'a', 'urn:x', V)));
        Observer.Observe('value', V);
        Observer.Observe('get_no_ns', Format(GA(E, 'a', V)));
        Observer.Observe('get_wrong_ns', Format(GA(E, 'a', 'urn:y', V)));
        E.SetAttribute('a', '2');
        Observer.Observe('both', Str(E));
        Observer.Observe('count', Format(E.Attributes().Count()));
        E.SetAttribute('a', 'urn:y', '3');
        Observer.Observe('two_ns', Str(E));
        Observer.Expect('set_ns', '<e p1:a="1" xmlns:p1="urn:x" />');
        Observer.Expect('get_ns', 'Yes');
        Observer.Expect('value', '1');
        Observer.Expect('get_no_ns', 'No');
        Observer.Expect('get_wrong_ns', 'No');
        Observer.Expect('both', '<e p1:a="1" a="2" xmlns:p1="urn:x" />');
        Observer.Expect('count', '2');
        Observer.Expect('two_ns', '<e p1:a="1" a="2" p2:a="3" xmlns:p2="urn:y" xmlns:p1="urn:x" />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Prefixed_Read()
    var
        E: XmlElement;
        V: Text;
    begin
        Load('<e xmlns:p="urn:p" p:a="1" b="2"/>', E);
        Observer.Observe('get_p_a', Format(GA(E, 'a', 'urn:p', V)));
        Observer.Observe('v', V);
        Observer.Observe('v2', V);
        Observer.Observe('get_local_only', Format(GA(E, 'a', V)));
        Observer.Observe('count', Format(E.Attributes().Count()));
        Observer.Expect('get_p_a', 'Yes');
        Observer.Expect('v', '1');
        Observer.Expect('v2', '1');
        Observer.Expect('get_local_only', 'No');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure RemoveAttribute()
    var
        E: XmlElement;
        V: Text;
    begin
        Load('<e a="1" b="2" c="3"/>', E);
        E.Attributes().Remove('a');
        Observer.Observe('remove_a', 'done');
        Observer.Observe('out', Str(E));
        E.Attributes().Remove('a');
        Observer.Observe('remove_a_again', 'done');
        E.RemoveAttribute('b');
        Observer.Observe('removeattribute', Str(E));
        E.RemoveAttribute('zz');
        Observer.Observe('remove_missing', Str(E));
        E.RemoveAllAttributes();
        Observer.Observe('removeall', Str(E));
        Observer.Observe('hasattrs', Format(E.HasAttributes()));
        Observer.Expect('remove_a', 'done');
        Observer.Expect('out', '<e b="2" c="3" />');
        Observer.Expect('remove_a_again', 'done');
        Observer.Expect('removeattribute', '<e c="3" />');
        Observer.Expect('remove_missing', '<e c="3" />');
        Observer.Expect('removeall', '<e />');
        Observer.Expect('hasattrs', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RemoveAttribute_Namespace()
    var
        E: XmlElement;
    begin
        Load('<e xmlns:p="urn:p" p:a="1" a="2"/>', E);
        E.Attributes().Remove('a', 'urn:p');
        Observer.Observe('remove_ns', 'done');
        Observer.Observe('out', Str(E));
        E.Attributes().Remove('a', 'urn:p');
        Observer.Observe('remove_ns_missing', 'done');
        E.RemoveAttribute('a', 'urn:p');
        Observer.Observe('removeattribute_ns', Str(E));
        Observer.Expect('remove_ns', 'done');
        Observer.Expect('out', '<e xmlns:p="urn:p" a="2" />');
        Observer.Expect('remove_ns_missing', 'done');
        Observer.Expect('removeattribute_ns', '<e xmlns:p="urn:p" a="2" />');
        Observer.Verify();
    end;

    [Test]
    procedure Collection_Count_Get()
    var
        E: XmlElement;
        Coll: XmlAttributeCollection;
        A: XmlAttribute;
    begin
        Load('<e a="1" b="2" c="3"/>', E);
        Coll := E.Attributes();
        Observer.Observe('count', Format(Coll.Count()));
        Observer.Observe('get_b', Format(Coll.Get('b', A)));
        Observer.Observe('b_value', A.Value());
        Observer.Observe('get_missing', Format(Coll.Get('zz', A)));
        Observer.Observe('get_idx1', Format(Coll.Get(1, A)));
        Observer.Observe('idx1_name', A.Name());
        Observer.Observe('get_idx3', Format(Coll.Get(3, A)));
        Observer.Observe('idx3_name', A.Name());
        Observer.Observe('get_idx0', Format(Coll.Get(0, A)));
        Observer.Observe('get_idx4', Format(Coll.Get(4, A)));
        Observer.Observe('get_idxneg', Format(Coll.Get(-1, A)));
        Observer.Expect('count', '3');
        Observer.Expect('get_b', 'Yes');
        Observer.Expect('b_value', '2');
        Observer.Expect('get_missing', 'No');
        Observer.Expect('get_idx1', 'Yes');
        Observer.Expect('idx1_name', 'a');
        Observer.Expect('get_idx3', 'Yes');
        Observer.Expect('idx3_name', 'c');
        Observer.Expect('get_idx0', 'No');
        Observer.Expect('get_idx4', 'No');
        Observer.Expect('get_idxneg', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Collection_Set()
    var
        E: XmlElement;
        Coll: XmlAttributeCollection;
    begin
        E := XmlElement.Create('e');
        Coll := E.Attributes();
        Coll.Set('a', '1');
        Observer.Observe('set', Str(E));
        Coll.Set('a', '2');
        Observer.Observe('reset', Str(E));
        Coll.Set('a', 'urn:x', '3');
        Observer.Observe('set_ns', Str(E));
        Observer.Observe('count', Format(Coll.Count()));
        Observer.Expect('set', '<e a="1" />');
        Observer.Expect('reset', '<e a="2" />');
        Observer.Expect('set_ns', '<e a="2" p1:a="3" xmlns:p1="urn:x" />');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Collection_Iteration_Order()
    var
        E: XmlElement;
        Coll: XmlAttributeCollection;
        A: XmlAttribute;
        i: Integer;
        Names: Text;
    begin
        Load('<e z="1" a="2" m="3"/>', E);
        Coll := E.Attributes();
        foreach A in Coll do
            Names += A.Name() + ',';
        Observer.Observe('foreach', Names);
        Names := '';
        for i := 1 to Coll.Count() do begin
            Coll.Get(i, A);
            Names += A.Name() + '=' + A.Value() + ',';
        end;
        Observer.Observe('for', Names);
        Observer.Expect('foreach', 'z,a,m,');
        Observer.Expect('for', 'z=1,a=2,m=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Collection_Live_View()
    var
        E: XmlElement;
        Coll: XmlAttributeCollection;
    begin
        Load('<e a="1"/>', E);
        Coll := E.Attributes();
        E.SetAttribute('b', '2');
        Observer.Observe('count_after_set', Format(Coll.Count()));
        Coll.Remove('a');
        Observer.Observe('out', Str(E));
        Observer.Expect('count_after_set', '2');
        Observer.Expect('out', '<e b="2" />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Parent_Remove()
    var
        E: XmlElement;
        A: XmlAttribute;
        Par: XmlElement;
    begin
        Load('<e a="1" b="2"/>', E);
        E.Attributes().Get('a', A);
        Observer.Observe('parent', Format(A.GetParent(Par)));
        Observer.Observe('parent_name', Par.Name());
        A.Remove();
        Observer.Observe('out', Str(E));
        Observer.Observe('parent_after', Format(A.GetParent(Par)));
        Observer.Observe('value_after', A.Value());
        A := XmlAttribute.Create('x', 'y');
        Observer.Observe('lone_parent', Format(A.GetParent(Par)));
        asserterror A.Remove();
        Observer.ObserveError('lone_remove');
        Observer.Expect('parent', 'Yes');
        Observer.Expect('parent_name', 'e');
        Observer.Expect('out', '<e b="2" />');
        Observer.Expect('parent_after', 'No');
        Observer.Expect('value_after', '1');
        Observer.Expect('lone_parent', 'No');
        Observer.Expect('lone_remove|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone_remove|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Value_Set()
    var
        E: XmlElement;
        A: XmlAttribute;
    begin
        Load('<e a="1"/>', E);
        E.Attributes().Get('a', A);
        A.Value('changed');
        Observer.Observe('out', Str(E));
        A.Value('');
        Observer.Observe('empty', Str(E));
        A.Value('<&>');
        Observer.Observe('escaped', Str(E));
        Observer.Expect('out', '<e a="changed" />');
        Observer.Expect('empty', '<e a="" />');
        Observer.Expect('escaped', '<e a="&lt;&amp;&gt;" />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_ReplaceWith()
    var
        E: XmlElement;
        A: XmlAttribute;
    begin
        Load('<e a="1" b="2"/>', E);
        E.Attributes().Get('a', A);
        A.ReplaceWith(XmlAttribute.Create('c', '3'));
        Observer.Observe('out', Str(E));
        Observer.Expect('out', '<e c="3" b="2" />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Order_And_Duplicates()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('e');
        E.SetAttribute('z', '1');
        E.SetAttribute('a', '2');
        E.SetAttribute('m', '3');
        Observer.Observe('order', Str(E));
        E.SetAttribute('a', '9');
        Observer.Observe('reset_keeps_position', Str(E));
        Observer.Expect('order', '<e z="1" a="2" m="3" />');
        Observer.Expect('reset_keeps_position', '<e z="1" a="9" m="3" />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Xmlns_Handling()
    var
        E: XmlElement;
        V: Text;
    begin
        Load('<e xmlns="urn:d" xmlns:p="urn:p" a="1"/>', E);
        Observer.Observe('count', Format(E.Attributes().Count()));
        Observer.Observe('get_xmlns', Format(GA(E, 'xmlns', V)));
        Observer.Observe('xmlns_value', V);
        Observer.Observe('get_a_default_ns', Format(GA(E, 'a', 'urn:d', V)));
        E := XmlElement.Create('x');
        asserterror E.SetAttribute('xmlns:q', 'urn:q');
        Observer.ObserveError('af404');
        Observer.Observe('set_xmlns_q', Str(E));
        Observer.Expect('count', '3');
        Observer.Expect('get_xmlns', 'Yes');
        Observer.Expect('xmlns_value', 'urn:d');
        Observer.Expect('get_a_default_ns', 'No');
        Observer.Expect('af404|text', 'The following exception was encountered when processing XML data: ''The '':'' character, hexadecimal value 0x3A, cannot be included in a name.'' at line 0 and position 6.');
        Observer.Expect('af404|code', 'Xml:Xml');
        Observer.Expect('set_xmlns_q', '<x />');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Uninitialized()
    var
        A: XmlAttribute;
        Txt: Text;
    begin
        asserterror Txt := A.Name();
        Observer.ObserveError('name');
        asserterror Txt := A.Value();
        Observer.ObserveError('value');
        Observer.Expect('name|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('name|code', 'NotInitialized');
        Observer.Expect('value|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('value|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Unicode()
    var
        E: XmlElement;
        V: Text;
    begin
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'äö€');
        Observer.Observe('out', Str(E));
        GA(E, 'k', V);
        Observer.Observe('value', V);
        Observer.Observe('len', Format(StrLen(V)));
        Observer.Expect('out', '<e k="äö€" />');
        Observer.Expect('value', 'äö€');
        Observer.Expect('len', '3');
        Observer.Verify();
    end;

    // Writer QZ: the assignment form Attr.Value := x (next to the method form Attr.Value(x)) on an attribute read from an element,
    // on a created attribute before and after it is added, and on an attribute with a namespace.
    [Test]
    procedure QZ_Attribute_ValueAssignment()
    var
        E: XmlElement;
        A: XmlAttribute;
        B: XmlAttribute;
        Fresh: XmlAttribute;
        V: Text;
    begin
        E := XmlElement.Create('e');
        E.SetAttribute('k', '1');
        E.Attributes().Get('k', A);
        A.Value := '3';
        Observer.Observe('own var', A.Value());
        GA(E, 'k', V);
        Observer.Observe('element after assign', V + '|' + Str(E));
        E.Attributes().Get('k', B);
        B.Value('4');
        Observer.Observe('first var after method form', A.Value());
        Observer.Observe('element after method form', Str(E));
        Fresh := XmlAttribute.Create('f', 'a');
        Fresh.Value := 'b';
        Observer.Observe('created', Fresh.Value());
        E.Add(Fresh);
        Fresh.Value := 'c';
        Observer.Observe('created after add', Fresh.Value() + '|' + Str(E));
        A.Value := '';
        Observer.Observe('assign empty', '[' + A.Value() + ']|' + Str(E));
        E.SetAttribute('n', 'urn:q', 'x');
        E.Attributes().Get('n', 'urn:q', A);
        A.Value := 'y';
        GA(E, 'n', 'urn:q', V);
        Observer.Observe('namespaced', V + '|' + A.Value());
        Observer.Expect('own var', '3');
        Observer.Expect('element after assign', '3|<e k="3" />');
        Observer.Expect('first var after method form', '4');
        Observer.Expect('element after method form', '<e k="4" />');
        Observer.Expect('created', 'b');
        Observer.Expect('created after add', 'c|<e k="4" f="c" />');
        Observer.Expect('assign empty', '[]|<e k="" f="c" />');
        Observer.Expect('namespaced', 'y|y');
        Observer.Verify();
    end;

    // Writer SL (2026-10-25): XmlAttribute.Create(Name, NamespaceUri, Value) beyond Attribute_Create_Namespace: the prefix of the detached attribute,
    // and the prefix it gets on an element that already declares the namespace, is in it, or gets several such attributes.
    [Test]
    procedure Attribute_Create_Namespace_Prefixes()
    var
        A: XmlAttribute;
        A2: XmlAttribute;
        A3: XmlAttribute;
        E: XmlElement;
        Got: XmlAttribute;
        Child: XmlNode;
        S: Text;
    begin
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        A2 := XmlAttribute.Create('m', 'urn:y', 'w');
        Observer.Observe('detached', A.Name() + '|' + A.NamespacePrefix() + '|' + A2.Name() + '|' + A2.NamespacePrefix());
        A.WriteTo(S);
        Observer.Observe('detached_write', S);
        // two attributes in two namespaces on one element
        E := XmlElement.Create('e');
        E.Add(A);
        E.Add(A2);
        Observer.Observe('two_ns', Str(E));
        Observer.Observe('two_ns_names', A.Name() + '|' + A.NamespacePrefix() + '|' + A2.Name() + '|' + A2.NamespacePrefix());
        // two attributes in one namespace
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.Create('k', 'urn:x', '1'));
        E.Add(XmlAttribute.Create('m', 'urn:x', '2'));
        Observer.Observe('same_ns', Str(E));
        // the element declares the namespace with prefix n first
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        A3 := XmlAttribute.Create('k', 'urn:x', 'v');
        E.Add(A3);
        Observer.Observe('declared', Str(E));
        Observer.Observe('declared_name', A3.Name() + '|' + A3.NamespacePrefix());
        if E.Attributes().Get('k', 'urn:x', Got) then
            Observer.Observe('declared_get', Got.Name() + '|' + Got.NamespacePrefix());
        // the element itself is in the namespace (default namespace)
        E := XmlElement.Create('e', 'urn:x');
        E.Add(XmlAttribute.Create('k', 'urn:x', 'v'));
        Observer.Observe('element_in_ns', Str(E));
        // the element is in the namespace through a prefix
        E := XmlElement.Create('e', 'urn:x');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('q', 'urn:x'));
        E.Add(XmlAttribute.Create('k', 'urn:x', 'v'));
        Observer.Observe('element_prefixed', Str(E));
        // a child of an element that declares the namespace
        E := XmlElement.Create('r');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        E.Add(XmlElement.Create('c'));
        E.GetChildElements().Get(1, Child);
        Child.AsXmlElement().Add(XmlAttribute.Create('k', 'urn:x', 'v'));
        Observer.Observe('child_of_declared', Str(E));
        Observer.Expect('detached', 'p0:k|p0|p0:m|p0');
        Observer.Expect('detached_write', 'p0:k="v"');
        Observer.Expect('two_ns', '<e p1:k="v" p2:m="w" xmlns:p2="urn:y" xmlns:p1="urn:x" />');
        Observer.Expect('two_ns_names', ':k||:m|');
        Observer.Expect('same_ns', '<e p1:k="1" p1:m="2" xmlns:p1="urn:x" />');
        Observer.Expect('declared', '<e xmlns:n="urn:x" n:k="v" />');
        Observer.Expect('declared_name', 'n:k|n');
        Observer.Expect('declared_get', 'n:k|n');
        Observer.Expect('element_in_ns', '<e p1:k="v" xmlns:p1="urn:x" xmlns="urn:x" />');
        Observer.Expect('element_prefixed', '<q:e xmlns:q="urn:x" q:k="v" />');
        Observer.Expect('child_of_declared', '<r xmlns:n="urn:x">\r\n  <c n:k="v" />\r\n</r>');
        Observer.Verify();
    end;

    local procedure NameParts(A: XmlAttribute): Text
    begin
        exit(A.Name() + '|' + A.NamespacePrefix() + '|' + A.LocalName() + '|' + A.NamespaceUri());
    end;

    [Test]
    procedure XmlAttribute_Name_XmlNamespace_HasPrefixXml()
    // CLAIM: an attribute made with the XML namespace is named with xml: detached, attached, removed again, in a document and from SetAttribute
    var
        A: XmlAttribute;
        E: XmlElement;
        Got: XmlAttribute;
    begin
        A := XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'en');
        Observer.Observe('detached', NameParts(A));
        E := XmlElement.Create('e');
        A := XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'v');
        E.Add(A);
        Observer.Observe('plain', NameParts(A));
        Observer.Observe('plain_xml', Str(E));
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        A := XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'v');
        E.Add(A);
        Observer.Observe('other_declared', NameParts(A));
        Observer.Observe('other_declared_xml', Str(E));
        if E.Attributes().Get('lang', 'http://www.w3.org/XML/1998/namespace', Got) then
            Observer.Observe('got', NameParts(Got));
        A.Remove();
        Observer.Observe('removed', NameParts(A));
        Load('<p:r xmlns:p="urn:p"/>', E);
        A := XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'en');
        E.Add(A);
        Observer.Observe('in_document', NameParts(A));
        Observer.Observe('in_document_xml', Str(E));
        E := XmlElement.Create('e');
        E.SetAttribute('lang', 'http://www.w3.org/XML/1998/namespace', 'en');
        E.Attributes().Get('lang', 'http://www.w3.org/XML/1998/namespace', Got);
        Observer.Observe('set_attribute', NameParts(Got));
        Observer.Observe('set_attribute_xml', Str(E));
        Observer.Expect('detached', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('plain', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('plain_xml', '<e xml:lang="v" />');
        Observer.Expect('other_declared', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('other_declared_xml', '<e xmlns:n="urn:x" xml:lang="v" />');
        Observer.Expect('got', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('removed', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('in_document', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('in_document_xml', '<p:r xmlns:p="urn:p" xml:lang="en" />');
        Observer.Expect('set_attribute', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('set_attribute_xml', '<e xml:lang="en" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_Name_XmlNamespaceDeclared_HasPrefixXml()
    // CLAIM: the XML namespace can be declared as xml, and is then written
    var
        A: XmlAttribute;
        E: XmlElement;
    begin
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('xml', 'http://www.w3.org/XML/1998/namespace'));
        A := XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'v');
        E.Add(A);
        Observer.Observe('xml_declared', NameParts(A));
        Observer.Observe('xml_declared_xml', Str(E));
        Observer.Expect('xml_declared', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_declared_xml', '<e xmlns:xml="http://www.w3.org/XML/1998/namespace" xml:lang="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_CreateNamespaceDeclaration_XmlNamespaceOtherPrefix_Throws()
    // CLAIM: declaring the XML namespace with another prefix raises an argument error
    var
        A: XmlAttribute;
    begin
        asserterror A := XmlAttribute.CreateNamespaceDeclaration('n', 'http://www.w3.org/XML/1998/namespace');
        Observer.ObserveError('create');
        Observer.Expect('create|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('create|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_XmlSpaceInvalidValue_Throws()
    // CLAIM: writing xml:space with a value other than default and preserve raises an argument error
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', 'preserve'));
        Observer.Observe('preserve', Str(E));
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', 'v'));
        asserterror Observer.Observe('other_value', Str(E));
        Observer.ObserveError('other');
        Observer.Expect('preserve', '<e xml:space="preserve" />');
        Observer.Expect('other|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('other|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_Create_XmlnsNamespace_IsNamedAndWrittenAsDeclaration()
    // CLAIM: an attribute made with the xmlns namespace is named and written with xmlns
    var
        A: XmlAttribute;
        E: XmlElement;
    begin
        A := XmlAttribute.Create('n', 'http://www.w3.org/2000/xmlns/', 'urn:x');
        Observer.Observe('detached', NameParts(A));
        E := XmlElement.Create('e');
        A := XmlAttribute.Create('n', 'http://www.w3.org/2000/xmlns/', 'v');
        E.Add(A);
        Observer.Observe('attached', NameParts(A));
        Observer.Observe('attached_xml', Str(E));
        Observer.Expect('detached', 'xmlns:n|xmlns|n|http://www.w3.org/2000/xmlns/');
        Observer.Expect('attached', 'xmlns:n|xmlns|n|http://www.w3.org/2000/xmlns/');
        Observer.Expect('attached_xml', '<e xmlns:n="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_NamespacePrefix_IsTheFirstDeclarationOfItsNamespace()
    // CLAIM: an attached attribute is named with the first declaration of its namespace on the element, also one added later, else with none
    var
        A: XmlAttribute;
        E: XmlElement;
    begin
        E := XmlElement.Create('e');
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        E.Add(A);
        Observer.Observe('declared_after', NameParts(A));
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        Observer.Observe('declared_after_after', NameParts(A));
        Observer.Observe('declared_after_xml', Str(E));
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        E.Add(XmlAttribute.CreateNamespaceDeclaration('m', 'urn:x'));
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        E.Add(A);
        Observer.Observe('declared_twice', NameParts(A));
        Observer.Observe('declared_twice_xml', Str(E));
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('m', 'urn:y'));
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        E.Add(A);
        Observer.Observe('other_namespace', NameParts(A));
        Observer.Observe('other_namespace_xml', Str(E));
        E := XmlElement.Create('e');
        A := XmlAttribute.Create('k', '', 'v');
        E.Add(A);
        Observer.Observe('empty_namespace', NameParts(A));
        Observer.Observe('empty_namespace_xml', Str(E));
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        E.Add(A);
        E.Add(XmlAttribute.Create('m', 'urn:x', 'w'));
        Observer.Observe('two_attributes', NameParts(A));
        Observer.Expect('declared_after', ':k||k|urn:x');
        Observer.Expect('declared_after_after', 'n:k|n|k|urn:x');
        Observer.Expect('declared_after_xml', '<e n:k="v" xmlns:n="urn:x" />');
        Observer.Expect('declared_twice', 'n:k|n|k|urn:x');
        Observer.Expect('declared_twice_xml', '<e xmlns:n="urn:x" xmlns:m="urn:x" m:k="v" />');
        Observer.Expect('other_namespace', ':k||k|urn:x');
        Observer.Expect('other_namespace_xml', '<e xmlns:m="urn:y" p2:k="v" xmlns:p2="urn:x" />');
        Observer.Expect('empty_namespace', 'k||k|');
        Observer.Expect('empty_namespace_xml', '<e k="v" />');
        Observer.Expect('two_attributes', 'n:k|n|k|urn:x');
        Observer.Verify();
    end;

    // xml:space and the reserved namespaces. BC ends the test with a System.ArgumentException that neither asserterror nor a
    // TryFunction catches in these calls, so no test below makes them (measured on BC 28.5):
    // - InnerXml of an element that holds a created xml:space="v", and Name and NamespacePrefix of such an attribute that is on
    //   no element;
    // - XmlAttribute.Value(Text) that gives the declaration xmlns:n an empty value, the xml or the xmlns namespace;
    // - XmlAttributeCollection.Set in the xmlns namespace of the names xmlns, xml (another namespace than its own) and n (an
    //   empty value, the xml or the xmlns namespace).

    // Shows line breaks, tabs and no-break spaces as names, so that every expected value is one plain line.
    local procedure Plain(Txt: Text): Text
    var
        Chars: Text[4];
    begin
        Chars[1] := 13;
        Chars[2] := 10;
        Chars[3] := 9;
        Chars[4] := 160;
        Txt := Txt.Replace(CopyStr(Chars, 1, 1), '{CR}').Replace(CopyStr(Chars, 2, 1), '{LF}');
        exit(Txt.Replace(CopyStr(Chars, 3, 1), '{TAB}').Replace(CopyStr(Chars, 4, 1), '{NBSP}'));
    end;

    local procedure Raised(): Text
    begin
        exit('raised ' + GetLastErrorCode() + ': ' + Plain(GetLastErrorText()));
    end;

    [TryFunction]
    local procedure TryWrite(E: XmlElement; var Txt: Text)
    begin
        E.WriteTo(Txt);
    end;

    [TryFunction]
    local procedure TryWriteUsed(E: XmlElement; var Txt: Text; var Written: Boolean)
    begin
        Written := E.WriteTo(Txt);
    end;

    local procedure Written(E: XmlElement): Text
    var
        Txt: Text;
    begin
        Txt := 'before';
        if TryWrite(E, Txt) then
            exit(Plain(Txt));
        exit(Raised() + ' ' + Txt);
    end;

    local procedure WrittenUsed(E: XmlElement): Text
    var
        Txt: Text;
        Result: Boolean;
    begin
        Txt := 'before';
        if TryWriteUsed(E, Txt, Result) then
            exit(Format(Result) + ' ' + Plain(Txt));
        exit(Raised() + ' ' + Txt);
    end;

    local procedure WithSpace(Value: Text) E: XmlElement
    begin
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', Value));
    end;

    local procedure ObserveSpace(Name: Text; Value: Text)
    begin
        Observer.Observe(Name + '_statement', Written(WithSpace(Value)));
        Observer.Observe(Name + '_used', WrittenUsed(WithSpace(Value)));
    end;

    [TryFunction]
    local procedure TryRoute(Route: Text; Value: Text; var Txt: Text)
    var
        A: XmlAttribute;
        Copied: XmlElement;
        Doc: XmlDocument;
        E: XmlElement;
        N: XmlNode;
        Options: XmlWriteOptions;
        P: XmlElement;
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        E := WithSpace(Value);
        P := XmlElement.Create('p');
        case Route of
            'document':
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(E);
                    Doc.WriteTo(Txt);
                end;
            'root_of_document':
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(E);
                    Doc.GetRoot(E);
                    E.WriteTo(Txt);
                end;
            'parent':
                begin
                    P.Add(E);
                    P.WriteTo(Txt);
                end;
            'inner_xml':
                begin
                    P.Add(E);
                    Txt := P.InnerXml();
                end;
            'node':
                begin
                    N := E.AsXmlNode();
                    N.WriteTo(Txt);
                end;
            'options_preserve':
                begin
                    Options.PreserveWhitespace(true);
                    E.WriteTo(Options, Txt);
                end;
            'options_indent':
                begin
                    Options.PreserveWhitespace(false);
                    E.WriteTo(Options, Txt);
                end;
            'stream':
                begin
                    TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
                    E.WriteTo(OutStr);
                    TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
                    InStr.ReadText(Txt);
                end;
            'child':
                begin
                    E.Add(XmlElement.Create('c'));
                    E.WriteTo(Txt);
                end;
            'text_content':
                begin
                    E.Add(XmlText.Create('t'));
                    E.WriteTo(Txt);
                end;
            'attribute_before':
                begin
                    P.SetAttribute('k', 'w');
                    P.Add(XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', Value));
                    P.WriteTo(Txt);
                end;
            'attribute_after':
                begin
                    E.SetAttribute('k', 'w');
                    E.WriteTo(Txt);
                end;
            'set_attribute':
                begin
                    P.SetAttribute('space', 'http://www.w3.org/XML/1998/namespace', Value);
                    P.WriteTo(Txt);
                end;
            'collection_set':
                begin
                    P.Attributes().Set('space', 'http://www.w3.org/XML/1998/namespace', Value);
                    P.WriteTo(Txt);
                end;
            'value_set_later':
                begin
                    A := XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', 'default');
                    A.Value(Value);
                    P.Add(A);
                    P.WriteTo(Txt);
                end;
            'element_with_namespace':
                begin
                    P := XmlElement.Create('p', 'urn:p');
                    P.Add(XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', Value));
                    P.WriteTo(Txt);
                end;
            'copied_element':
                begin
                    P.Add(E);
                    Copied := XmlElement.Create('q');
                    Copied.Add(E);
                    Copied.WriteTo(Txt);
                end;
            'read_element':
                begin
                    XmlDocument.ReadFrom('<e xml:space="' + Value + '"/>', Doc);
                    Doc.GetRoot(E);
                    E.WriteTo(Txt);
                end;
            'read_document':
                begin
                    XmlDocument.ReadFrom('<e xml:space="' + Value + '"/>', Doc);
                    Doc.WriteTo(Txt);
                end;
        end;
    end;

    local procedure ObserveRoute(Route: Text)
    begin
        Observer.Observe(Route + '_v', RouteResult(Route, 'v'));
        Observer.Observe(Route + '_preserve', RouteResult(Route, 'preserve'));
    end;

    local procedure RouteResult(Route: Text; Value: Text): Text
    var
        Txt: Text;
    begin
        Txt := 'before';
        if TryRoute(Route, Value, Txt) then
            exit(Plain(Txt));
        exit(Raised() + ' ' + Txt);
    end;

    // Adds to E, in the order of Steps: n a declaration of urn:x, a the attribute k of urn:x.
    [TryFunction]
    local procedure TryBuild(var E: XmlElement; var A: XmlAttribute; Steps: Text)
    var
        I: Integer;
    begin
        A := XmlAttribute.Create('k', 'urn:x', 'v');
        for I := 1 to StrLen(Steps) do
            case CopyStr(Steps, I, 1) of
                'n':
                    E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
                'a':
                    E.Add(A);
            end;
    end;

    [TryFunction]
    local procedure TryNameParts(A: XmlAttribute; var Parts: Text)
    begin
        Parts := NameParts(A);
    end;

    local procedure Parts(A: XmlAttribute): Text
    var
        Txt: Text;
    begin
        if TryNameParts(A, Txt) then
            exit(Txt);
        exit(Raised());
    end;

    local procedure ObserveBuilt(Name: Text; E: XmlElement; Steps: Text)
    var
        A: XmlAttribute;
    begin
        if not TryBuild(E, A, Steps) then begin
            Observer.Observe(Name + '_build', Raised());
            exit;
        end;
        Observer.Observe(Name + '_name', Parts(A));
        Observer.Observe(Name + '_xml', Written(E));
    end;

    [TryFunction]
    local procedure TrySetInCollection(var E: XmlElement; Name: Text; Ns: Text; Value: Text)
    begin
        E.Attributes().Set(Name, Ns, Value);
    end;

    [TryFunction]
    local procedure TrySetOnElement(var E: XmlElement; Name: Text; Ns: Text; Value: Text)
    begin
        E.SetAttribute(Name, Ns, Value);
    end;

    // Sets the attribute through the collection or the element, reads it back by name and namespace, then writes the element.
    local procedure ObserveSet(Cell: Text; Through: Text; E: XmlElement; Name: Text; Ns: Text)
    var
        A: XmlAttribute;
        Done: Boolean;
    begin
        if Through = 'collection' then
            Done := TrySetInCollection(E, Name, Ns, 'en')
        else
            Done := TrySetOnElement(E, Name, Ns, 'en');
        if not Done then
            Observer.Observe(Cell + '_' + Through + '_set', Raised());
        if E.Attributes().Get(Name, Ns, A) then
            Observer.Observe(Cell + '_' + Through + '_name', Parts(A))
        else
            Observer.Observe(Cell + '_' + Through + '_name', 'not found');
        Observer.Observe(Cell + '_' + Through + '_xml', Written(E));
    end;

    local procedure ObserveSets(Through: Text)
    var
        E: XmlElement;
    begin
        ObserveSet('xml_ns', Through, XmlElement.Create('e'), 'lang', 'http://www.w3.org/XML/1998/namespace');
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        ObserveSet('xml_ns_other_declared', Through, E, 'lang', 'http://www.w3.org/XML/1998/namespace');
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('xml', 'http://www.w3.org/XML/1998/namespace'));
        ObserveSet('xml_ns_declared', Through, E, 'lang', 'http://www.w3.org/XML/1998/namespace');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'w');
        ObserveSet('xml_ns_beside_plain', Through, E, 'lang', 'http://www.w3.org/XML/1998/namespace');
        ObserveSet('xmlns_ns', Through, XmlElement.Create('e'), 'n', 'http://www.w3.org/2000/xmlns/');
        // Through the collection this stops the test (see above).
        if Through = 'element' then
            ObserveSet('xmlns_ns_default', Through, XmlElement.Create('e'), 'xmlns', 'http://www.w3.org/2000/xmlns/');
    end;

    local procedure ObserveOtherSets(Through: Text)
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'de'));
        ObserveSet('xml_ns_replaces_created', Through, E, 'lang', 'http://www.w3.org/XML/1998/namespace');
        Load('<e xml:lang="de"/>', E);
        ObserveSet('xml_ns_replaces_read', Through, E, 'lang', 'http://www.w3.org/XML/1998/namespace');
        ObserveSet('ordinary_ns', Through, XmlElement.Create('e'), 'k', 'urn:x');
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('n', 'urn:x'));
        ObserveSet('ordinary_ns_declared', Through, E, 'k', 'urn:x');
    end;

    [TryFunction]
    local procedure TryWriteAttribute(A: XmlAttribute; var Txt: Text)
    begin
        A.WriteTo(Txt);
    end;

    [TryFunction]
    local procedure TryCreate(Name: Text; Ns: Text; Value: Text; var A: XmlAttribute)
    begin
        A := XmlAttribute.Create(Name, Ns, Value);
    end;

    [TryFunction]
    local procedure TryAdd(var E: XmlElement; A: XmlAttribute)
    begin
        E.Add(A);
    end;

    // An attribute of its own: names, IsNamespaceDeclaration and WriteTo detached, then on an element.
    local procedure ObserveAttribute(Cell: Text; Name: Text; Ns: Text; Value: Text)
    var
        A: XmlAttribute;
        E: XmlElement;
    begin
        if not TryCreate(Name, Ns, Value, A) then begin
            Observer.Observe(Cell + '_create', Raised());
            exit;
        end;
        Observer.Observe(Cell + '_detached', Parts(A) + ' ' + Format(A.IsNamespaceDeclaration()));
        Observer.Observe(Cell + '_detached_written', AttributeWritten(A));
        E := XmlElement.Create('e');
        if not TryAdd(E, A) then begin
            Observer.Observe(Cell + '_add', Raised());
            exit;
        end;
        Observer.Observe(Cell + '_attached', Parts(A));
        Observer.Observe(Cell + '_attached_written', AttributeWritten(A));
        Observer.Observe(Cell + '_element', Written(E));
    end;

    local procedure AttributeWritten(A: XmlAttribute): Text
    var
        Txt: Text;
    begin
        Txt := 'before';
        if TryWriteAttribute(A, Txt) then
            exit(Plain(Txt));
        exit(Raised() + ' ' + Txt);
    end;

    [TryFunction]
    local procedure TryUsed(Route: Text; Value: Text; var Txt: Text; var Result: Boolean)
    var
        Doc: XmlDocument;
        E: XmlElement;
        N: XmlNode;
        Options: XmlWriteOptions;
        P: XmlElement;
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        E := WithSpace(Value);
        Doc := XmlDocument.Create();
        P := XmlElement.Create('p');
        Options.PreserveWhitespace(true);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        case Route of
            'element_options':
                Result := E.WriteTo(Options, Txt);
            'element_stream':
                Result := E.WriteTo(OutStr);
            'element_options_stream':
                Result := E.WriteTo(Options, OutStr);
            'node':
                begin
                    N := E.AsXmlNode();
                    Result := N.WriteTo(Txt);
                end;
            'node_options':
                begin
                    N := E.AsXmlNode();
                    Result := N.WriteTo(Options, Txt);
                end;
            'node_stream':
                begin
                    N := E.AsXmlNode();
                    Result := N.WriteTo(OutStr);
                end;
            'parent':
                begin
                    P.Add(E);
                    Result := P.WriteTo(Txt);
                end;
            'document':
                begin
                    Doc.Add(E);
                    Result := Doc.WriteTo(Txt);
                end;
            'document_options':
                begin
                    Doc.Add(E);
                    Result := Doc.WriteTo(Options, Txt);
                end;
            'document_stream':
                begin
                    Doc.Add(E);
                    Result := Doc.WriteTo(OutStr);
                end;
            'document_options_stream':
                begin
                    Doc.Add(E);
                    Result := Doc.WriteTo(Options, OutStr);
                end;
        end;
        if Route.Contains('stream') then
            Txt := StreamText(TempBlob);
    end;

    [TryFunction]
    local procedure TryStatement(Route: Text; Value: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Doc: XmlDocument;
        E: XmlElement;
        N: XmlNode;
        Options: XmlWriteOptions;
        OutStr: OutStream;
        Txt: Text;
    begin
        E := WithSpace(Value);
        Doc := XmlDocument.Create();
        Options.PreserveWhitespace(true);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        case Route of
            'element_stream':
                E.WriteTo(OutStr);
            'element_options_stream':
                E.WriteTo(Options, OutStr);
            'node_stream':
                begin
                    N := E.AsXmlNode();
                    N.WriteTo(OutStr);
                end;
            'node_options':
                begin
                    N := E.AsXmlNode();
                    N.WriteTo(Options, Txt);
                end;
            'document_options':
                begin
                    Doc.Add(E);
                    Doc.WriteTo(Options, Txt);
                end;
            'document_stream':
                begin
                    Doc.Add(E);
                    Doc.WriteTo(OutStr);
                end;
            'document_options_stream':
                begin
                    Doc.Add(E);
                    Doc.WriteTo(Options, OutStr);
                end;
        end;
    end;

    local procedure StreamText(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Txt: Text;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Txt);
        exit(Format(TempBlob.Length()) + ' ' + Plain(Txt));
    end;

    local procedure ObserveUsed(Route: Text; Value: Text; Cell: Text)
    var
        Result: Boolean;
        Txt: Text;
    begin
        Txt := 'before';
        if TryUsed(Route, Value, Txt, Result) then
            Observer.Observe(Cell, Format(Result) + ' ' + Plain(Txt))
        else
            Observer.Observe(Cell, Raised() + ' ' + Txt);
    end;

    local procedure ObserveStream(Route: Text; Value: Text; Cell: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Done: Text;
    begin
        if TryStatement(Route, Value, TempBlob) then
            Done := 'done '
        else
            Done := Raised() + ' ';
        Observer.Observe(Cell, Done + StreamText(TempBlob));
    end;

    [TryFunction]
    local procedure TryRead(A: XmlAttribute; What: Text; var Txt: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Result: Boolean;
    begin
        case What of
            'name':
                Txt := A.Name();
            'prefix':
                Txt := A.NamespacePrefix();
            'local':
                Txt := A.LocalName();
            'uri':
                Txt := A.NamespaceUri();
            'value':
                Txt := A.Value();
            'is_declaration':
                Txt := Format(A.IsNamespaceDeclaration());
            'written':
                A.WriteTo(Txt);
            'written_used':
                begin
                    Result := A.WriteTo(Txt);
                    Txt := Format(Result) + ' ' + Txt;
                end;
            'stream':
                begin
                    TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
                    A.WriteTo(OutStr);
                    Txt := StreamText(TempBlob);
                end;
        end;
    end;

    // NewValue: '-' leaves the value it was created with.
    local procedure ObserveRead(Cell: Text; Name: Text; Ns: Text; Value: Text; NewValue: Text; Attached: Boolean; What: Text)
    var
        A: XmlAttribute;
        E: XmlElement;
        Txt: Text;
    begin
        A := XmlAttribute.Create(Name, Ns, Value);
        if NewValue <> '-' then
            if not TrySetValue(A, NewValue) then begin
                Observer.Observe(Cell, 'value ' + Raised());
                exit;
            end;
        E := XmlElement.Create('e');
        if Attached then
            E.Add(A);
        if What = 'element' then begin
            Observer.Observe(Cell, Written(E));
            exit;
        end;
        Txt := 'before';
        if TryRead(A, What, Txt) then
            Observer.Observe(Cell, Plain(Txt))
        else
            Observer.Observe(Cell, Raised() + ' ' + Txt);
    end;

    [TryFunction]
    local procedure TrySetValue(A: XmlAttribute; NewValue: Text)
    begin
        A.Value(NewValue);
    end;

    local procedure ObserveSetValue(Cell: Text; Through: Text; Name: Text; Ns: Text; Value: Text)
    var
        E: XmlElement;
        Done: Boolean;
    begin
        E := XmlElement.Create('e');
        if Through = 'collection' then
            Done := TrySetInCollection(E, Name, Ns, Value)
        else
            Done := TrySetOnElement(E, Name, Ns, Value);
        if Done then
            Observer.Observe(Cell, Written(E))
        else
            Observer.Observe(Cell, Raised());
    end;

    [Test]
    procedure XmlElement_WriteTo_XmlSpace_EachValue()
    // CLAIM: the value of xml:space is written without the white space around it; other than default and preserve it raises, or gives No when the result is used
    var
        Chars: Text[3];
    begin
        ObserveSpace('default', 'default');
        ObserveSpace('preserve', 'preserve');
        ObserveSpace('leading', ' preserve');
        ObserveSpace('trailing', 'preserve ');
        ObserveSpace('both', ' default ');
        ObserveSpace('both_preserve', '  preserve  ');
        ObserveSpace('empty', '');
        ObserveSpace('blank', ' ');
        ObserveSpace('upper', 'Default');
        ObserveSpace('capitals', 'PRESERVE');
        ObserveSpace('other_word', 'keep');
        ObserveSpace('letter', 'v');
        ObserveSpace('two_words', 'preserve default');
        Chars[1] := 9;
        Chars[2] := 10;
        Chars[3] := 160;
        ObserveSpace('tab_before', CopyStr(Chars, 1, 1) + 'preserve');
        ObserveSpace('line_feed_after', 'preserve' + CopyStr(Chars, 2, 1));
        ObserveSpace('no_break_space_before', CopyStr(Chars, 3, 1) + 'preserve');
        Observer.Expect('default_statement', '<e xml:space="default" />');
        Observer.Expect('default_used', 'Yes <e xml:space="default" />');
        Observer.Expect('preserve_statement', '<e xml:space="preserve" />');
        Observer.Expect('preserve_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('leading_statement', '<e xml:space="preserve" />');
        Observer.Expect('leading_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('trailing_statement', '<e xml:space="preserve" />');
        Observer.Expect('trailing_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('both_statement', '<e xml:space="default" />');
        Observer.Expect('both_used', 'Yes <e xml:space="default" />');
        Observer.Expect('both_preserve_statement', '<e xml:space="preserve" />');
        Observer.Expect('both_preserve_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('empty_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('empty_used', 'No before');
        Observer.Expect('blank_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('blank_used', 'No before');
        Observer.Expect('upper_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('upper_used', 'No before');
        Observer.Expect('capitals_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('capitals_used', 'No before');
        Observer.Expect('other_word_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('other_word_used', 'No before');
        Observer.Expect('letter_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('letter_used', 'No before');
        Observer.Expect('two_words_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('two_words_used', 'No before');
        Observer.Expect('tab_before_statement', '<e xml:space="preserve" />');
        Observer.Expect('tab_before_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('line_feed_after_statement', '<e xml:space="preserve" />');
        Observer.Expect('line_feed_after_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('no_break_space_before_statement', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('no_break_space_before_used', 'No before');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSpace_InvalidValue_EachWrite()
    // CLAIM: every WriteTo statement raises for an xml:space value other than default and preserve, wherever the attribute is and whatever made it
    begin
        ObserveRoute('document');
        ObserveRoute('root_of_document');
        ObserveRoute('parent');
        ObserveRoute('node');
        ObserveRoute('options_preserve');
        ObserveRoute('options_indent');
        ObserveRoute('child');
        ObserveRoute('text_content');
        ObserveRoute('attribute_before');
        ObserveRoute('attribute_after');
        ObserveRoute('set_attribute');
        ObserveRoute('collection_set');
        ObserveRoute('value_set_later');
        ObserveRoute('element_with_namespace');
        ObserveRoute('copied_element');
        Observer.Expect('document_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('document_preserve', '<?xml version="1.0" encoding="utf-16"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Expect('root_of_document_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('root_of_document_preserve', '<e xml:space="preserve" />');
        Observer.Expect('parent_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('parent_preserve', '<p>{CR}{LF}  <e xml:space="preserve" />{CR}{LF}</p>');
        Observer.Expect('node_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('node_preserve', '<e xml:space="preserve" />');
        Observer.Expect('options_preserve_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('options_preserve_preserve', '<e xml:space="preserve" />');
        Observer.Expect('options_indent_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('options_indent_preserve', '<e xml:space="preserve" />');
        Observer.Expect('child_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('child_preserve', '<e xml:space="preserve">{CR}{LF}  <c />{CR}{LF}</e>');
        Observer.Expect('text_content_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('text_content_preserve', '<e xml:space="preserve">t</e>');
        Observer.Expect('attribute_before_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('attribute_before_preserve', '<p k="w" xml:space="preserve" />');
        Observer.Expect('attribute_after_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('attribute_after_preserve', '<e xml:space="preserve" k="w" />');
        Observer.Expect('set_attribute_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('set_attribute_preserve', '<p xml:space="preserve" />');
        Observer.Expect('collection_set_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('collection_set_preserve', '<p xml:space="preserve" />');
        Observer.Expect('value_set_later_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('value_set_later_preserve', '<p xml:space="preserve" />');
        Observer.Expect('element_with_namespace_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('element_with_namespace_preserve', '<p xml:space="preserve" xmlns="urn:p" />');
        Observer.Expect('copied_element_v', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('copied_element_preserve', '<q>{CR}{LF}  <e xml:space="preserve" />{CR}{LF}</q>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSpace_InvalidValue_ResultUsed()
    // CLAIM: a WriteTo whose result is used answers No for an invalid xml:space and keeps the Text variable
    begin
        ObserveUsed('element_options', 'v', 'element_options_v_used');
        ObserveUsed('element_options', ' preserve ', 'element_options_trimmed_used');
        ObserveUsed('node', 'v', 'node_v_used');
        ObserveUsed('node', ' preserve ', 'node_trimmed_used');
        ObserveUsed('node_options', 'v', 'node_options_v_used');
        ObserveUsed('node_options', ' preserve ', 'node_options_trimmed_used');
        ObserveUsed('parent', 'v', 'parent_v_used');
        ObserveUsed('parent', ' preserve ', 'parent_trimmed_used');
        ObserveUsed('document', 'v', 'document_v_used');
        ObserveUsed('document', ' preserve ', 'document_trimmed_used');
        ObserveUsed('document_options', 'v', 'document_options_v_used');
        ObserveUsed('document_options', ' preserve ', 'document_options_trimmed_used');
        Observer.Expect('element_options_v_used', 'No before');
        Observer.Expect('element_options_trimmed_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('node_v_used', 'No before');
        Observer.Expect('node_trimmed_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('node_options_v_used', 'No before');
        Observer.Expect('node_options_trimmed_used', 'Yes <e xml:space="preserve" />');
        Observer.Expect('parent_v_used', 'No before');
        Observer.Expect('parent_trimmed_used', 'Yes <p>{CR}{LF}  <e xml:space="preserve" />{CR}{LF}</p>');
        Observer.Expect('document_v_used', 'No before');
        Observer.Expect('document_trimmed_used', 'Yes <?xml version="1.0" encoding="utf-16"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Expect('document_options_v_used', 'No before');
        Observer.Expect('document_options_trimmed_used', 'Yes <?xml version="1.0" encoding="utf-16"?><e xml:space="preserve" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSpace_InvalidValue_StreamKeepsTheStart()
    // CLAIM: a WriteTo into a stream that fails for an invalid xml:space leaves the start of the tag there, as a statement that raises and with the result used, which is No
    begin
        ObserveStream('element_stream', 'v', 'element_stream_v_stream');
        ObserveStream('element_options_stream', 'v', 'element_options_stream_v_stream');
        ObserveStream('node_stream', 'v', 'node_stream_v_stream');
        ObserveStream('document_stream', 'v', 'document_stream_v_stream');
        ObserveStream('document_options_stream', 'v', 'document_options_stream_v_stream');
        ObserveUsed('element_stream', 'v', 'element_stream_v_used');
        ObserveUsed('element_options_stream', 'v', 'element_options_stream_v_used');
        ObserveUsed('node_stream', 'v', 'node_stream_v_used');
        ObserveUsed('document_stream', 'v', 'document_stream_v_used');
        ObserveUsed('document_options_stream', 'v', 'document_options_stream_v_used');
        ObserveRead('spacev_det_stream', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'stream');
        ObserveRead('spacev_att_stream', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'stream');
        Observer.Expect('element_stream_v_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. 5 <e');
        Observer.Expect('element_options_stream_v_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. 5 <e');
        Observer.Expect('node_stream_v_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. 5 <e');
        Observer.Expect('document_stream_v_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. 45 <?xml version="1.0" encoding="utf-8"?>{CR}{LF}<e');
        Observer.Expect('document_options_stream_v_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. 43 <?xml version="1.0" encoding="utf-8"?><e');
        Observer.Expect('element_stream_v_used', 'No 5 <e');
        Observer.Expect('element_options_stream_v_used', 'No 5 <e');
        Observer.Expect('node_stream_v_used', 'No 5 <e');
        Observer.Expect('document_stream_v_used', 'No 45 <?xml version="1.0" encoding="utf-8"?>{CR}{LF}<e');
        Observer.Expect('document_options_stream_v_used', 'No 43 <?xml version="1.0" encoding="utf-8"?><e');
        Observer.Expect('spacev_det_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('spacev_att_stream', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSpace_SpacesAroundTheValue_Stream()
    // CLAIM: a WriteTo into a stream drops the spaces around an xml:space value
    begin
        ObserveStream('element_stream', ' preserve ', 'element_stream_trimmed_stream');
        ObserveStream('element_options_stream', ' preserve ', 'element_options_stream_trimmed_stream');
        ObserveStream('node_stream', ' preserve ', 'node_stream_trimmed_stream');
        ObserveStream('document_stream', ' preserve ', 'document_stream_trimmed_stream');
        ObserveStream('document_options_stream', ' preserve ', 'document_options_stream_trimmed_stream');
        ObserveUsed('element_stream', ' preserve ', 'element_stream_trimmed_used');
        ObserveUsed('element_options_stream', ' preserve ', 'element_options_stream_trimmed_used');
        ObserveUsed('node_stream', ' preserve ', 'node_stream_trimmed_used');
        ObserveUsed('document_stream', ' preserve ', 'document_stream_trimmed_used');
        ObserveUsed('document_options_stream', ' preserve ', 'document_options_stream_trimmed_used');
        Observer.Expect('element_stream_trimmed_stream', 'done 29 <e xml:space="preserve" />');
        Observer.Expect('element_options_stream_trimmed_stream', 'done 29 <e xml:space="preserve" />');
        Observer.Expect('node_stream_trimmed_stream', 'done 29 <e xml:space="preserve" />');
        Observer.Expect('document_stream_trimmed_stream', 'done 69 <?xml version="1.0" encoding="utf-8"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Expect('document_options_stream_trimmed_stream', 'done 67 <?xml version="1.0" encoding="utf-8"?><e xml:space="preserve" />');
        Observer.Expect('element_stream_trimmed_used', 'Yes 29 <e xml:space="preserve" />');
        Observer.Expect('element_options_stream_trimmed_used', 'Yes 29 <e xml:space="preserve" />');
        Observer.Expect('node_stream_trimmed_used', 'Yes 29 <e xml:space="preserve" />');
        Observer.Expect('document_stream_trimmed_used', 'Yes 69 <?xml version="1.0" encoding="utf-8"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Expect('document_options_stream_trimmed_used', 'Yes 67 <?xml version="1.0" encoding="utf-8"?><e xml:space="preserve" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSpace_SpacesAroundTheValue_EachWrite()
    // CLAIM: every WriteTo drops the spaces around an xml:space value, also of one that was read; InnerXml keeps them
    begin
        Observer.Observe('document_trimmed', RouteResult('document', ' preserve '));
        Observer.Observe('parent_trimmed', RouteResult('parent', ' preserve '));
        Observer.Observe('inner_xml_trimmed', RouteResult('inner_xml', ' preserve '));
        Observer.Observe('node_trimmed', RouteResult('node', ' preserve '));
        Observer.Observe('set_attribute_trimmed', RouteResult('set_attribute', ' preserve '));
        Observer.Observe('collection_set_trimmed', RouteResult('collection_set', ' preserve '));
        Observer.Observe('value_set_later_trimmed', RouteResult('value_set_later', ' preserve '));
        Observer.Observe('copied_element_trimmed', RouteResult('copied_element', ' preserve '));
        Observer.Observe('read_element_trimmed', RouteResult('read_element', ' preserve '));
        Observer.Observe('read_document_trimmed', RouteResult('read_document', ' preserve '));
        Observer.Expect('document_trimmed', '<?xml version="1.0" encoding="utf-16"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Expect('parent_trimmed', '<p>{CR}{LF}  <e xml:space="preserve" />{CR}{LF}</p>');
        Observer.Expect('inner_xml_trimmed', '<e xml:space=" preserve " />');
        Observer.Expect('node_trimmed', '<e xml:space="preserve" />');
        Observer.Expect('set_attribute_trimmed', '<p xml:space="preserve" />');
        Observer.Expect('collection_set_trimmed', '<p xml:space="preserve" />');
        Observer.Expect('value_set_later_trimmed', '<p xml:space="preserve" />');
        Observer.Expect('copied_element_trimmed', '<q>{CR}{LF}  <e xml:space="preserve" />{CR}{LF}</q>');
        Observer.Expect('read_element_trimmed', '<e xml:space="preserve" />');
        Observer.Expect('read_document_trimmed', '<?xml version="1.0" encoding="utf-16"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_XmlSpace_ReadAndWritten()
    // CLAIM: an xml:space attribute on its own: its value is read as it was given and written without the spaces around it; an invalid value is read but not written
    begin
        ObserveRead('spacev_det_local', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'local');
        ObserveRead('spacev_det_uri', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'uri');
        ObserveRead('spacev_det_value', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'value');
        ObserveRead('spacev_det_is_declaration', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'is_declaration');
        ObserveRead('spacev_det_written', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'written');
        ObserveRead('spacev_det_written_used', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', false, 'written_used');
        ObserveRead('spacev_att_name', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'name');
        ObserveRead('spacev_att_prefix', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'prefix');
        ObserveRead('spacev_att_local', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'local');
        ObserveRead('spacev_att_uri', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'uri');
        ObserveRead('spacev_att_value', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'value');
        ObserveRead('spacev_att_is_declaration', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'is_declaration');
        ObserveRead('spacev_att_written', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'written');
        ObserveRead('spacev_att_written_used', 'space', 'http://www.w3.org/XML/1998/namespace', 'v', '-', true, 'written_used');
        ObserveRead('spacetrim_det_name', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'name');
        ObserveRead('spacetrim_det_prefix', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'prefix');
        ObserveRead('spacetrim_det_local', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'local');
        ObserveRead('spacetrim_det_uri', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'uri');
        ObserveRead('spacetrim_det_value', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'value');
        ObserveRead('spacetrim_det_is_declaration', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'is_declaration');
        ObserveRead('spacetrim_det_written', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'written');
        ObserveRead('spacetrim_det_written_used', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'written_used');
        ObserveRead('spacetrim_det_stream', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', false, 'stream');
        ObserveRead('spacetrim_att_name', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'name');
        ObserveRead('spacetrim_att_prefix', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'prefix');
        ObserveRead('spacetrim_att_local', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'local');
        ObserveRead('spacetrim_att_uri', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'uri');
        ObserveRead('spacetrim_att_value', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'value');
        ObserveRead('spacetrim_att_is_declaration', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'is_declaration');
        ObserveRead('spacetrim_att_written', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'written');
        ObserveRead('spacetrim_att_written_used', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'written_used');
        ObserveRead('spacetrim_att_stream', 'space', 'http://www.w3.org/XML/1998/namespace', ' preserve ', '-', true, 'stream');
        ObserveRead('spacelater_det_written', 'space', 'http://www.w3.org/XML/1998/namespace', 'default', 'v', false, 'written');
        ObserveRead('spacelater_att_name', 'space', 'http://www.w3.org/XML/1998/namespace', 'default', 'v', true, 'name');
        ObserveRead('spacelater_att_written', 'space', 'http://www.w3.org/XML/1998/namespace', 'default', 'v', true, 'written');
        Observer.Expect('spacev_det_local', 'space');
        Observer.Expect('spacev_det_uri', 'http://www.w3.org/XML/1998/namespace');
        Observer.Expect('spacev_det_value', 'v');
        Observer.Expect('spacev_det_is_declaration', 'No');
        Observer.Expect('spacev_det_written', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('spacev_det_written_used', 'No before');
        Observer.Expect('spacev_att_name', 'xml:space');
        Observer.Expect('spacev_att_prefix', 'xml');
        Observer.Expect('spacev_att_local', 'space');
        Observer.Expect('spacev_att_uri', 'http://www.w3.org/XML/1998/namespace');
        Observer.Expect('spacev_att_value', 'v');
        Observer.Expect('spacev_att_is_declaration', 'No');
        Observer.Expect('spacev_att_written', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('spacev_att_written_used', 'No before');
        Observer.Expect('spacetrim_det_name', 'xml:space');
        Observer.Expect('spacetrim_det_prefix', 'xml');
        Observer.Expect('spacetrim_det_local', 'space');
        Observer.Expect('spacetrim_det_uri', 'http://www.w3.org/XML/1998/namespace');
        Observer.Expect('spacetrim_det_value', ' preserve ');
        Observer.Expect('spacetrim_det_is_declaration', 'No');
        Observer.Expect('spacetrim_det_written', 'xml:space="preserve"');
        Observer.Expect('spacetrim_det_written_used', 'Yes xml:space="preserve"');
        Observer.Expect('spacetrim_det_stream', '20 xml:space="preserve"');
        Observer.Expect('spacetrim_att_name', 'xml:space');
        Observer.Expect('spacetrim_att_prefix', 'xml');
        Observer.Expect('spacetrim_att_local', 'space');
        Observer.Expect('spacetrim_att_uri', 'http://www.w3.org/XML/1998/namespace');
        Observer.Expect('spacetrim_att_value', ' preserve ');
        Observer.Expect('spacetrim_att_is_declaration', 'No');
        Observer.Expect('spacetrim_att_written', 'xml:space="preserve"');
        Observer.Expect('spacetrim_att_written_used', 'Yes xml:space="preserve"');
        Observer.Expect('spacetrim_att_stream', '20 xml:space="preserve"');
        Observer.Expect('spacelater_det_written', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Expect('spacelater_att_name', 'xml:space');
        Observer.Expect('spacelater_att_written', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. before');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_WriteTo_OrdinaryNamespace_KeepsP0()
    // CLAIM: an attribute with an ordinary namespace written on its own has the prefix p0, on an element that does not declare the namespace too
    begin
        ObserveAttribute('ordinary', 'k', 'urn:x', 'v');
        ObserveRead('ordinary_det_is_declaration', 'k', 'urn:x', 'v', '-', false, 'is_declaration');
        ObserveRead('ordinary_det_written', 'k', 'urn:x', 'v', '-', false, 'written');
        ObserveRead('ordinary_det_written_used', 'k', 'urn:x', 'v', '-', false, 'written_used');
        ObserveRead('ordinary_det_stream', 'k', 'urn:x', 'v', '-', false, 'stream');
        ObserveRead('ordinary_att_is_declaration', 'k', 'urn:x', 'v', '-', true, 'is_declaration');
        ObserveRead('ordinary_att_written', 'k', 'urn:x', 'v', '-', true, 'written');
        ObserveRead('ordinary_att_written_used', 'k', 'urn:x', 'v', '-', true, 'written_used');
        ObserveRead('ordinary_att_stream', 'k', 'urn:x', 'v', '-', true, 'stream');
        Observer.Expect('ordinary_detached', 'p0:k|p0|k|urn:x No');
        Observer.Expect('ordinary_detached_written', 'p0:k="v"');
        Observer.Expect('ordinary_attached', ':k||k|urn:x');
        Observer.Expect('ordinary_attached_written', 'p0:k="v"');
        Observer.Expect('ordinary_element', '<e p1:k="v" xmlns:p1="urn:x" />');
        Observer.Expect('ordinary_det_is_declaration', 'No');
        Observer.Expect('ordinary_det_written', 'p0:k="v"');
        Observer.Expect('ordinary_det_written_used', 'Yes p0:k="v"');
        Observer.Expect('ordinary_det_stream', '8 p0:k="v"');
        Observer.Expect('ordinary_att_is_declaration', 'No');
        Observer.Expect('ordinary_att_written', 'p0:k="v"');
        Observer.Expect('ordinary_att_written_used', 'Yes p0:k="v"');
        Observer.Expect('ordinary_att_stream', '8 p0:k="v"');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_WriteTo_Namespace_KeepsItsPrefix()
    // CLAIM: an attribute in the xml or the xmlns namespace written on its own has that prefix, detached and on an element
    begin
        ObserveRead('lang_det_is_declaration', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', false, 'is_declaration');
        ObserveRead('lang_det_written', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', false, 'written');
        ObserveRead('lang_det_written_used', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', false, 'written_used');
        ObserveRead('lang_det_stream', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', false, 'stream');
        ObserveRead('lang_att_is_declaration', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', true, 'is_declaration');
        ObserveRead('lang_att_written', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', true, 'written');
        ObserveRead('lang_att_written_used', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', true, 'written_used');
        ObserveRead('lang_att_stream', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en', '-', true, 'stream');
        ObserveRead('decl_det_is_declaration', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', false, 'is_declaration');
        ObserveRead('decl_det_written', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', false, 'written');
        ObserveRead('decl_det_written_used', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', false, 'written_used');
        ObserveRead('decl_det_stream', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', false, 'stream');
        ObserveRead('decl_att_is_declaration', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', true, 'is_declaration');
        ObserveRead('decl_att_written', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', true, 'written');
        ObserveRead('decl_att_written_used', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', true, 'written_used');
        ObserveRead('decl_att_stream', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x', '-', true, 'stream');
        Observer.Expect('lang_det_is_declaration', 'No');
        Observer.Expect('lang_det_written', 'xml:lang="en"');
        Observer.Expect('lang_det_written_used', 'Yes xml:lang="en"');
        Observer.Expect('lang_det_stream', '13 xml:lang="en"');
        Observer.Expect('lang_att_is_declaration', 'No');
        Observer.Expect('lang_att_written', 'xml:lang="en"');
        Observer.Expect('lang_att_written_used', 'Yes xml:lang="en"');
        Observer.Expect('lang_att_stream', '13 xml:lang="en"');
        Observer.Expect('decl_det_is_declaration', 'Yes');
        Observer.Expect('decl_det_written', 'xmlns:n="urn:x"');
        Observer.Expect('decl_det_written_used', 'Yes xmlns:n="urn:x"');
        Observer.Expect('decl_det_stream', '15 xmlns:n="urn:x"');
        Observer.Expect('decl_att_is_declaration', 'Yes');
        Observer.Expect('decl_att_written', 'xmlns:n="urn:x"');
        Observer.Expect('decl_att_written_used', 'Yes xmlns:n="urn:x"');
        Observer.Expect('decl_att_stream', '15 xmlns:n="urn:x"');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_Create_ReservedNamespace_EachShape()
    // CLAIM: an attribute made with the xml or the xmlns namespace has that prefix; the default declaration and one XML does not allow raise in Create
    begin
        ObserveAttribute('xml_lang', 'lang', 'http://www.w3.org/XML/1998/namespace', 'en');
        ObserveAttribute('xml_id', 'id', 'http://www.w3.org/XML/1998/namespace', 'i');
        ObserveAttribute('declaration', 'n', 'http://www.w3.org/2000/xmlns/', 'urn:x');
        ObserveAttribute('declaration_empty', 'n', 'http://www.w3.org/2000/xmlns/', '');
        ObserveAttribute('declaration_of_xml', 'n', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        ObserveAttribute('declaration_of_xmlns', 'n', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/2000/xmlns/');
        ObserveAttribute('default_declaration', 'xmlns', 'http://www.w3.org/2000/xmlns/', 'urn:x');
        ObserveAttribute('default_declaration_empty', 'xmlns', 'http://www.w3.org/2000/xmlns/', '');
        ObserveAttribute('xml_declared', 'xml', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        ObserveAttribute('xml_declared_other', 'xml', 'http://www.w3.org/2000/xmlns/', 'urn:x');
        Observer.Expect('xml_lang_detached', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace No');
        Observer.Expect('xml_lang_detached_written', 'xml:lang="en"');
        Observer.Expect('xml_lang_attached', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_lang_attached_written', 'xml:lang="en"');
        Observer.Expect('xml_lang_element', '<e xml:lang="en" />');
        Observer.Expect('xml_id_detached', 'xml:id|xml|id|http://www.w3.org/XML/1998/namespace No');
        Observer.Expect('xml_id_detached_written', 'xml:id="i"');
        Observer.Expect('xml_id_attached', 'xml:id|xml|id|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_id_attached_written', 'xml:id="i"');
        Observer.Expect('xml_id_element', '<e xml:id="i" />');
        Observer.Expect('declaration_detached', 'xmlns:n|xmlns|n|http://www.w3.org/2000/xmlns/ Yes');
        Observer.Expect('declaration_detached_written', 'xmlns:n="urn:x"');
        Observer.Expect('declaration_attached', 'xmlns:n|xmlns|n|http://www.w3.org/2000/xmlns/');
        Observer.Expect('declaration_attached_written', 'xmlns:n="urn:x"');
        Observer.Expect('declaration_element', '<e xmlns:n="urn:x" />');
        Observer.Expect('declaration_empty_create', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('declaration_of_xml_create', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('declaration_of_xmlns_create', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('default_declaration_create', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('default_declaration_empty_create', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('xml_declared_detached', 'xmlns:xml|xmlns|xml|http://www.w3.org/2000/xmlns/ Yes');
        Observer.Expect('xml_declared_detached_written', 'xmlns:xml="http://www.w3.org/XML/1998/namespace"');
        Observer.Expect('xml_declared_attached', 'xmlns:xml|xmlns|xml|http://www.w3.org/2000/xmlns/');
        Observer.Expect('xml_declared_attached_written', 'xmlns:xml="http://www.w3.org/XML/1998/namespace"');
        Observer.Expect('xml_declared_element', '<e xmlns:xml="http://www.w3.org/XML/1998/namespace" />');
        Observer.Expect('xml_declared_other_create', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_NamespacePrefix_ElementInItsNamespace()
    // CLAIM: an attribute in the namespace of its element has the prefix of a declaration only
    begin
        ObserveBuilt('in_ns_a', XmlElement.Create('e', 'urn:x'), 'a');
        ObserveBuilt('in_ns_na', XmlElement.Create('e', 'urn:x'), 'na');
        Observer.Expect('in_ns_a_name', ':k||k|urn:x');
        Observer.Expect('in_ns_a_xml', '<e p1:k="v" xmlns:p1="urn:x" xmlns="urn:x" />');
        Observer.Expect('in_ns_na_name', 'n:k|n|k|urn:x');
        Observer.Expect('in_ns_na_xml', '<n:e xmlns:n="urn:x" n:k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Set_Namespace_NamesTheAttribute()
    // CLAIM: an attribute that XmlAttributeCollection.Set made with a namespace is named and written as one that XmlAttribute.Create made
    begin
        ObserveSets('collection');
        ObserveSetValue('collection_xml_ok', 'collection', 'xml', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        ObserveSetValue('collection_empty_lang', 'collection', 'lang', 'http://www.w3.org/XML/1998/namespace', '');
        ObserveSetValue('collection_emptyname_uri', 'collection', 'k', '', 'v');
        Observer.Expect('xml_ns_collection_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_collection_xml', '<e xml:lang="en" />');
        Observer.Expect('xml_ns_other_declared_collection_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_other_declared_collection_xml', '<e xmlns:n="urn:x" xml:lang="en" />');
        Observer.Expect('xml_ns_declared_collection_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_declared_collection_xml', '<e xmlns:xml="http://www.w3.org/XML/1998/namespace" xml:lang="en" />');
        Observer.Expect('xml_ns_beside_plain_collection_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_beside_plain_collection_xml', '<e k="w" xml:lang="en" />');
        Observer.Expect('xmlns_ns_collection_name', 'xmlns:n|xmlns|n|http://www.w3.org/2000/xmlns/');
        Observer.Expect('xmlns_ns_collection_xml', '<e xmlns:n="en" />');
        Observer.Expect('collection_xml_ok', '<e xmlns:xml="http://www.w3.org/XML/1998/namespace" />');
        Observer.Expect('collection_empty_lang', '<e xml:lang="" />');
        Observer.Expect('collection_emptyname_uri', '<e k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_SetAttribute_Namespace_NamesTheAttribute()
    // CLAIM: an attribute that XmlElement.SetAttribute made with a namespace is named and written as one that XmlAttribute.Create made; the default declaration raises
    begin
        ObserveSets('element');
        ObserveSetValue('element_xml_ok', 'element', 'xml', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        ObserveSetValue('element_empty_lang', 'element', 'lang', 'http://www.w3.org/XML/1998/namespace', '');
        ObserveSetValue('element_emptyname_uri', 'element', 'k', '', 'v');
        Observer.Expect('xml_ns_element_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_element_xml', '<e xml:lang="en" />');
        Observer.Expect('xml_ns_other_declared_element_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_other_declared_element_xml', '<e xmlns:n="urn:x" xml:lang="en" />');
        Observer.Expect('xml_ns_declared_element_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_declared_element_xml', '<e xmlns:xml="http://www.w3.org/XML/1998/namespace" xml:lang="en" />');
        Observer.Expect('xml_ns_beside_plain_element_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_beside_plain_element_xml', '<e k="w" xml:lang="en" />');
        Observer.Expect('xmlns_ns_element_name', 'xmlns:n|xmlns|n|http://www.w3.org/2000/xmlns/');
        Observer.Expect('xmlns_ns_element_xml', '<e xmlns:n="en" />');
        Observer.Expect('xmlns_ns_default_element_set', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('xmlns_ns_default_element_name', 'not found');
        Observer.Expect('xmlns_ns_default_element_xml', '<e />');
        Observer.Expect('element_xml_ok', '<e xmlns:xml="http://www.w3.org/XML/1998/namespace" />');
        Observer.Expect('element_empty_lang', '<e xml:lang="" />');
        Observer.Expect('element_emptyname_uri', '<e k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Set_ReplacedOrOrdinaryNamespace_NamesTheAttribute()
    // CLAIM: an attribute with a namespace set again, or set with an ordinary namespace: its name, prefix and written text
    begin
        ObserveOtherSets('collection');
        Observer.Expect('xml_ns_replaces_created_collection_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_replaces_created_collection_xml', '<e xml:lang="en" />');
        Observer.Expect('xml_ns_replaces_read_collection_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_replaces_read_collection_xml', '<e xml:lang="en" />');
        Observer.Expect('ordinary_ns_collection_name', ':k||k|urn:x');
        Observer.Expect('ordinary_ns_collection_xml', '<e p1:k="en" xmlns:p1="urn:x" />');
        Observer.Expect('ordinary_ns_declared_collection_name', 'n:k|n|k|urn:x');
        Observer.Expect('ordinary_ns_declared_collection_xml', '<e xmlns:n="urn:x" n:k="en" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_SetAttribute_ReplacedOrOrdinaryNamespace_NamesTheAttribute()
    // CLAIM: an attribute with a namespace set again, or set with an ordinary namespace: its name, prefix and written text
    begin
        ObserveOtherSets('element');
        Observer.Expect('xml_ns_replaces_created_element_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_replaces_created_element_xml', '<e xml:lang="en" />');
        Observer.Expect('xml_ns_replaces_read_element_name', 'xml:lang|xml|lang|http://www.w3.org/XML/1998/namespace');
        Observer.Expect('xml_ns_replaces_read_element_xml', '<e xml:lang="en" />');
        Observer.Expect('ordinary_ns_element_name', ':k||k|urn:x');
        Observer.Expect('ordinary_ns_element_xml', '<e p1:k="en" xmlns:p1="urn:x" />');
        Observer.Expect('ordinary_ns_declared_element_name', 'n:k|n|k|urn:x');
        Observer.Expect('ordinary_ns_declared_element_xml', '<e xmlns:n="urn:x" n:k="en" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_SetAttribute_InvalidDeclaration_Throws()
    // CLAIM: SetAttribute raises for a declaration XML does not allow
    begin
        ObserveSetValue('element_empty', 'element', 'n', 'http://www.w3.org/2000/xmlns/', '');
        ObserveSetValue('element_of_xml', 'element', 'n', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        ObserveSetValue('element_of_xmlns', 'element', 'n', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/2000/xmlns/');
        ObserveSetValue('element_xml_other', 'element', 'xml', 'http://www.w3.org/2000/xmlns/', 'urn:x');
        Observer.Expect('element_empty', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('element_of_xml', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('element_of_xmlns', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('element_xml_other', 'raised Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_ReadFrom_XmlSpaceInvalidValue_Throws()
    // CLAIM: a text with an xml:space value other than default and preserve cannot be read
    begin
        ObserveRoute('read_element');
        ObserveRoute('read_document');
        Observer.Expect('read_element_v', 'raised Xml:Xml: The following exception was encountered when processing XML data: ''''v'' is an invalid xml:space value. Line 1, position 4.'' at line 1 and position 4. before');
        Observer.Expect('read_element_preserve', '<e xml:space="preserve" />');
        Observer.Expect('read_document_v', 'raised Xml:Xml: The following exception was encountered when processing XML data: ''''v'' is an invalid xml:space value. Line 1, position 4.'' at line 1 and position 4. before');
        Observer.Expect('read_document_preserve', '<?xml version="1.0" encoding="utf-16"?>{CR}{LF}<e xml:space="preserve" />');
        Observer.Verify();
    end;
}
