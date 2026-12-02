// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73404
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 73404 "LT XmT XPath Namespaces"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Load(Src: Text; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(Src, Doc);
    end;

    local procedure Names(L: XmlNodeList): Text
    var
        N: XmlNode;
        Acc: Text;
    begin
        foreach N in L do
            if N.IsXmlElement() then
                Acc += N.AsXmlElement().Name() + ','
            else
                if N.IsXmlAttribute() then
                    Acc += '@' + N.AsXmlAttribute().Name() + '=' + N.AsXmlAttribute().Value() + ','
                else
                    Acc += '#,';
        exit(Acc);
    end;

    [Test]
    procedure SelectNodes_Doc_Basic()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
    begin
        Load('<a><b>1</b><b>2</b><c><b>3</b></c></a>', Doc);
        Observer.Observe('abs', Format(Doc.SelectNodes('/a/b', L)));
        Observer.Observe('abs_count', Format(L.Count()));
        Observer.Observe('desc', Format(Doc.SelectNodes('//b', L)));
        Observer.Observe('desc_count', Format(L.Count()));
        Observer.Observe('none', Format(Doc.SelectNodes('/a/zz', L)));
        Observer.Observe('none_count', Format(L.Count()));
        Observer.Observe('star', Format(Doc.SelectNodes('/a/*', L)));
        Observer.Observe('star_names', Names(L));
        Observer.Observe('pos', Format(Doc.SelectNodes('/a/b[2]', L)));
        Observer.Observe('pos_text', Names(L) + Format(L.Count()));
        Observer.Observe('last', Format(Doc.SelectNodes('/a/b[last()]', L)));
        Observer.Observe('last_count', Format(L.Count()));
        Observer.Observe('text_nodes', Format(Doc.SelectNodes('//b/text()', L)));
        Observer.Observe('text_count', Format(L.Count()));
        Observer.Expect('abs', 'Yes');
        Observer.Expect('abs_count', '2');
        Observer.Expect('desc', 'Yes');
        Observer.Expect('desc_count', '3');
        Observer.Expect('none', 'Yes');
        Observer.Expect('none_count', '0');
        Observer.Expect('star', 'Yes');
        Observer.Expect('star_names', 'b,b,c,');
        Observer.Expect('pos', 'Yes');
        Observer.Expect('pos_text', 'b,1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_count', '1');
        Observer.Expect('text_nodes', 'Yes');
        Observer.Expect('text_count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Predicates()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
    begin
        Load('<a><i k="1" t="x"/><i k="2" t="y"/><i k="3" t="x"/></a>', Doc);
        Doc.SelectNodes('//i[@t=''x'']', L);
        Observer.Observe('attr_eq', Format(L.Count()));
        Doc.SelectNodes('//i[@k>1]', L);
        Observer.Observe('attr_gt', Format(L.Count()));
        Doc.SelectNodes('//i/@k', L);
        Observer.Observe('attr_nodes', Names(L));
        Doc.SelectNodes('//i[not(@t=''x'')]', L);
        Observer.Observe('not', Format(L.Count()));
        Doc.SelectNodes('//i[@k=1 or @k=3]', L);
        Observer.Observe('or', Format(L.Count()));
        Doc.SelectNodes('//i[position()<3]', L);
        Observer.Observe('position', Format(L.Count()));
        Doc.SelectNodes('//i[@zz]', L);
        Observer.Observe('missing_attr', Format(L.Count()));
        Observer.Expect('attr_eq', '2');
        Observer.Expect('attr_gt', '2');
        Observer.Expect('attr_nodes', '@k=1,@k=2,@k=3,');
        Observer.Expect('not', '1');
        Observer.Expect('or', '2');
        Observer.Expect('position', '2');
        Observer.Expect('missing_attr', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Axes_Functions()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<a><b id="1"><c/></b><b id="2"/>text</a>', Doc);
        Doc.SelectNodes('//c/parent::*', L);
        Observer.Observe('parent', Names(L));
        Doc.SelectNodes('//c/..', L);
        Observer.Observe('dotdot', Names(L));
        Doc.SelectNodes('//b[1]/following-sibling::*', L);
        Observer.Observe('following', Names(L));
        Doc.SelectNodes('//b[2]/preceding-sibling::*', L);
        Observer.Observe('preceding', Names(L));
        Doc.SelectNodes('//c/ancestor::*', L);
        Observer.Observe('ancestor', Names(L));
        Doc.SelectNodes('/a/node()', L);
        Observer.Observe('node_count', Format(L.Count()));
        Doc.SelectNodes('//b[name()=''b'']', L);
        Observer.Observe('name_fn', Format(L.Count()));
        Doc.SelectNodes('//*[local-name()=''c'']', L);
        Observer.Observe('local_name_fn', Format(L.Count()));
        Doc.SelectNodes('//b[count(*)=1]', L);
        Observer.Observe('count_fn', Format(L.Count()));
        Doc.SelectNodes('//b[contains(@id,''2'')]', L);
        Observer.Observe('contains_fn', Format(L.Count()));
        Doc.SelectNodes('//b | //c', L);
        Observer.Observe('union', Names(L));
        Observer.Expect('parent', 'b,');
        Observer.Expect('dotdot', 'b,');
        Observer.Expect('following', 'b,');
        Observer.Expect('preceding', 'b,');
        Observer.Expect('ancestor', 'a,b,');
        Observer.Expect('node_count', '3');
        Observer.Expect('name_fn', '2');
        Observer.Expect('local_name_fn', '1');
        Observer.Expect('count_fn', '1');
        Observer.Expect('contains_fn', '1');
        Observer.Expect('union', 'b,c,b,');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Invalid_XPath()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
    begin
        Load('<a><b/></a>', Doc);
        asserterror Doc.SelectNodes('/a/[', L);
        Observer.ObserveError('bracket');
        asserterror Doc.SelectNodes('', L);
        Observer.ObserveError('empty');
        asserterror Doc.SelectNodes('///', L);
        Observer.ObserveError('slashes');
        asserterror Doc.SelectNodes('a b', L);
        Observer.ObserveError('two_names');
        asserterror Doc.SelectNodes('//p:b', L);
        Observer.ObserveError('unknown_prefix');
        asserterror Doc.SelectNodes('foo(', L);
        Observer.ObserveError('open_paren');
        asserterror Doc.SelectNodes('unknownfn()', L);
        Observer.ObserveError('unknown_function');
        Observer.Expect('bracket|text', 'Expression must evaluate to a node-set.');
        Observer.Expect('bracket|code', 'Xml:XPath');
        Observer.Expect('empty|text', 'Expression must evaluate to a node-set.');
        Observer.Expect('empty|code', 'Xml:XPath');
        Observer.Expect('slashes|text', 'Expression must evaluate to a node-set.');
        Observer.Expect('slashes|code', 'Xml:XPath');
        Observer.Expect('two_names|text', '''a b'' has an invalid token.');
        Observer.Expect('two_names|code', 'Xml:XPath');
        Observer.Expect('unknown_prefix|text', 'Namespace Manager or XsltContext needed. This query has a prefix, variable, or user-defined function.');
        Observer.Expect('unknown_prefix|code', 'Xml:XPath');
        Observer.Expect('open_paren|text', 'Expression must evaluate to a node-set.');
        Observer.Expect('open_paren|code', 'Xml:XPath');
        Observer.Expect('unknown_function|text', 'Namespace Manager or XsltContext needed. This query has a prefix, variable, or user-defined function.');
        Observer.Expect('unknown_function|code', 'Xml:XPath');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_NonNodeset_Result()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
    begin
        Load('<a><b/></a>', Doc);
        Doc.SelectNodes('count(//b)', L);
        Observer.Observe('count', 'no error');
        Doc.SelectNodes('1 + 1', L);
        Observer.Observe('arith', 'no error');
        Doc.SelectNodes('''text''', L);
        Observer.Observe('string', 'no error');
        Observer.Expect('count', 'no error');
        Observer.Expect('arith', 'no error');
        Observer.Expect('string', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Element_Relative()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<a><b><c>1</c></b><b><c>2</c></b></a>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('rel', Format(Root.SelectNodes('b/c', L)));
        Observer.Observe('rel_count', Format(L.Count()));
        Root.SelectNodes('//c', L);
        Observer.Observe('abs_from_element', Format(L.Count()));
        Root.SelectNodes('.', L);
        Observer.Observe('self', Names(L));
        Root.SelectNodes('..', L);
        Observer.Observe('parent_of_root', Format(L.Count()));
        Root.SelectNodes('/a/b', L);
        Observer.Observe('doc_abs', Format(L.Count()));
        Root.SelectSingleNode('b/c', N);
        Observer.Observe('single', N.AsXmlElement().InnerText());
        Root.SelectNodes('descendant::c', L);
        Observer.Observe('descendant_axis', Format(L.Count()));
        Observer.Expect('rel', 'Yes');
        Observer.Expect('rel_count', '2');
        Observer.Expect('abs_from_element', '2');
        Observer.Expect('self', 'a,');
        Observer.Expect('parent_of_root', '1');
        Observer.Expect('doc_abs', '2');
        Observer.Expect('single', '1');
        Observer.Expect('descendant_axis', '2');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Detached_Element()
    var
        E: XmlElement;
        L: XmlNodeList;
    begin
        E := XmlElement.Create('a');
        E.Add(XmlElement.Create('b'));
        Observer.Observe('rel', Format(E.SelectNodes('b', L)));
        Observer.Observe('rel_count', Format(L.Count()));
        E.SelectNodes('/a/b', L);
        Observer.Observe('abs_count', Format(L.Count()));
        E.SelectNodes('//b', L);
        Observer.Observe('desc_count', Format(L.Count()));
        Observer.Expect('rel', 'Yes');
        Observer.Expect('rel_count', '1');
        Observer.Expect('abs_count', '0');
        Observer.Expect('desc_count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Namespaces_NoManager()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<a xmlns="urn:d" xmlns:p="urn:p"><b/><p:b/></a>', Doc);
        Observer.Observe('plain_b', Format(Doc.SelectNodes('//b', L)));
        Observer.Observe('plain_b_count', Format(L.Count()));
        Doc.SelectNodes('//*[local-name()=''b'']', L);
        Observer.Observe('local_name_b', Format(L.Count()));
        Doc.SelectNodes('//*[local-name()=''b'' and namespace-uri()=''urn:p'']', L);
        Observer.Observe('local_ns_b', Format(L.Count()));
        asserterror Doc.SelectNodes('//p:b', L);
        Observer.ObserveError('prefix_without_manager');
        Observer.Observe('single_plain', Format(Doc.SelectSingleNode('/a', N)));
        Doc.SelectNodes('/a', L);
        Observer.Observe('root_plain', Format(L.Count()));
        Observer.Expect('plain_b', 'Yes');
        Observer.Expect('plain_b_count', '0');
        Observer.Expect('local_name_b', '2');
        Observer.Expect('local_ns_b', '1');
        Observer.Expect('prefix_without_manager|text', 'Namespace Manager or XsltContext needed. This query has a prefix, variable, or user-defined function.');
        Observer.Expect('prefix_without_manager|code', 'Xml:XPath');
        Observer.Expect('single_plain', 'No');
        Observer.Expect('root_plain', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_WithNamespaceManager()
    var
        Doc: XmlDocument;
        NsMgr: XmlNamespaceManager;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<a xmlns="urn:d" xmlns:p="urn:p"><b/><p:b/><p:c/></a>', Doc);
        NsMgr.AddNamespace('d', 'urn:d');
        NsMgr.AddNamespace('x', 'urn:p');
        Observer.Observe('d_b', Format(Doc.SelectNodes('//d:b', NsMgr, L)));
        Observer.Observe('d_b_count', Format(L.Count()));
        Observer.Observe('x_b', Format(Doc.SelectNodes('//x:b', NsMgr, L)));
        Observer.Observe('x_b_count', Format(L.Count()));
        Doc.SelectNodes('//x:*', NsMgr, L);
        Observer.Observe('x_star', Format(L.Count()));
        Doc.SelectNodes('/d:a/*', NsMgr, L);
        Observer.Observe('children', Format(L.Count()));
        Doc.SelectNodes('//b', NsMgr, L);
        Observer.Observe('unprefixed', Format(L.Count()));
        asserterror Doc.SelectNodes('//q:b', NsMgr, L);
        Observer.ObserveError('unknown_prefix');
        Observer.Observe('single', Format(Doc.SelectSingleNode('//x:c', NsMgr, N)));
        Observer.Observe('single_name', N.AsXmlElement().Name());
        Observer.Observe('single_missing', Format(Doc.SelectSingleNode('//x:zz', NsMgr, N)));
        Observer.Expect('d_b', 'Yes');
        Observer.Expect('d_b_count', '1');
        Observer.Expect('x_b', 'Yes');
        Observer.Expect('x_b_count', '1');
        Observer.Expect('x_star', '2');
        Observer.Expect('children', '3');
        Observer.Expect('unprefixed', '0');
        Observer.Expect('unknown_prefix|text', 'Namespace prefix ''q'' is not defined.');
        Observer.Expect('unknown_prefix|code', 'Xml:XPath');
        Observer.Expect('single', 'Yes');
        Observer.Expect('single_name', 'p:c');
        Observer.Expect('single_missing', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SelectNodes_Element_WithNamespaceManager()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        NsMgr: XmlNamespaceManager;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<a xmlns="urn:d"><b><c/></b></a>', Doc);
        Doc.GetRoot(Root);
        NsMgr.AddNamespace('d', 'urn:d');
        Observer.Observe('rel', Format(Root.SelectNodes('d:b/d:c', NsMgr, L)));
        Observer.Observe('rel_count', Format(L.Count()));
        Observer.Observe('single', Format(Root.SelectSingleNode('d:b', NsMgr, N)));
        Observer.Observe('single_name', N.AsXmlElement().Name());
        Observer.Expect('rel', 'Yes');
        Observer.Expect('rel_count', '1');
        Observer.Expect('single', 'Yes');
        Observer.Expect('single_name', ':b');
        Observer.Verify();
    end;

    // Corpus issue 671 item 94 (microsoft/AL#5267): a backslash path is no valid XPath. The call with its result unused, and inside 'if'.
    [Test]
    procedure SelectNodes_Backslash_Path()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
        N: XmlNode;
    begin
        Load('<root><contract>1</contract></root>', Doc);
        asserterror Doc.SelectNodes('\\contract', L);
        Observer.ObserveError('nodes_unused');
        ClearLastError();
        if Doc.SelectNodes('\\contract', L) then
            Observer.Observe('nodes_if', 'true')
        else
            Observer.Observe('nodes_if', 'false');
        Observer.ObserveError('nodes_if');
        Observer.Observe('nodes_if_count', Format(L.Count()));
        asserterror Doc.SelectSingleNode('\\contract', N);
        Observer.ObserveError('single_unused');
        ClearLastError();
        Observer.Observe('single_if', Format(Doc.SelectSingleNode('\\contract', N)));
        Observer.ObserveError('single_if');
        Observer.Observe('forward_slashes', Format(Doc.SelectNodes('//contract', L)) + '|' + Format(L.Count()));
        Observer.Expect('nodes_unused|text', '''\\contract'' has an invalid token.');
        Observer.Expect('nodes_unused|code', 'Xml:XPath');
        Observer.Expect('nodes_if', 'false');
        Observer.Expect('nodes_if|text', '''\\contract'' has an invalid token.');
        Observer.Expect('nodes_if|code', 'Xml:XPath');
        Observer.Expect('nodes_if_count', '0');
        Observer.Expect('single_unused|text', '''\\contract'' has an invalid token.');
        Observer.Expect('single_unused|code', 'Xml:XPath');
        Observer.Expect('single_if', 'No');
        Observer.Expect('single_if|text', '''\\contract'' has an invalid token.');
        Observer.Expect('single_if|code', 'Xml:XPath');
        Observer.Expect('forward_slashes', 'Yes|1');
        Observer.Verify();
    end;
}
