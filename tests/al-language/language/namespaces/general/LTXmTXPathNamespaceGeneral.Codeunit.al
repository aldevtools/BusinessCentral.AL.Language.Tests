// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73404
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57134 "LT XmT XPath Namespace General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Load(Src: Text; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(Src, Doc);
    end;

    [Test]
    procedure NamespaceManager_AddLookup()
    var
        NsMgr: XmlNamespaceManager;
        Uri: Text;
    begin
        Observer.Observe('has_p_before', Format(NsMgr.HasNamespace('p')));
        NsMgr.AddNamespace('p', 'urn:p');
        Observer.Observe('has_p_after', Format(NsMgr.HasNamespace('p')));
        Observer.Observe('lookup', Format(NsMgr.LookupNamespace('p', Uri)));
        Observer.Observe('lookup_value', Uri);
        Observer.Observe('lookup_missing', Format(NsMgr.LookupNamespace('zz', Uri)));
        Observer.Observe('lookup_missing_value', '[' + Uri + ']');
        Observer.Observe('has_xml', Format(NsMgr.HasNamespace('xml')));
        Observer.Observe('lookup_xml', Format(NsMgr.LookupNamespace('xml', Uri)));
        Observer.Observe('xml_value', Uri);
        Observer.Observe('has_xmlns', Format(NsMgr.HasNamespace('xmlns')));
        Observer.Observe('has_empty', Format(NsMgr.HasNamespace('')));
        Observer.Observe('lookup_empty', Format(NsMgr.LookupNamespace('', Uri)));
        Observer.Observe('empty_value', '[' + Uri + ']');
        Observer.Expect('has_p_before', 'No');
        Observer.Expect('has_p_after', 'Yes');
        Observer.Expect('lookup', 'Yes');
        Observer.Expect('lookup_value', 'urn:p');
        Observer.Expect('lookup_missing', 'No');
        Observer.Expect('lookup_missing_value', '[urn:p]');
        Observer.Expect('has_xml', 'No');
        Observer.Expect('lookup_xml', 'Yes');
        Observer.Expect('xml_value', 'http://www.w3.org/XML/1998/namespace');
        Observer.Expect('has_xmlns', 'No');
        Observer.Expect('has_empty', 'No');
        Observer.Expect('lookup_empty', 'Yes');
        Observer.Expect('empty_value', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceManager_AddErrors()
    var
        NsMgr: XmlNamespaceManager;
        Uri: Text;
    begin
        NsMgr.AddNamespace('p', 'urn:p');
        NsMgr.AddNamespace('p', 'urn:other');
        NsMgr.LookupNamespace('p', Uri);
        Observer.Observe('redefine', Uri);
        NsMgr.AddNamespace('a b', 'urn:foo');
        Observer.Observe('bad_prefix', 'no error');
        NsMgr.AddNamespace('', 'urn:default');
        NsMgr.LookupNamespace('', Uri);
        Observer.Observe('add_empty_prefix', Uri);
        NsMgr.AddNamespace('q', '');
        NsMgr.LookupNamespace('q', Uri);
        Observer.Observe('empty_uri', '[' + Uri + ']');
        Observer.Expect('redefine', 'urn:other');
        Observer.Expect('bad_prefix', 'no error');
        Observer.Expect('add_empty_prefix', 'urn:default');
        Observer.Expect('empty_uri', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceManager_Default_Prefix_XPath()
    var
        Doc: XmlDocument;
        NsMgr: XmlNamespaceManager;
        L: XmlNodeList;
    begin
        Load('<a xmlns="urn:d"><b/></a>', Doc);
        NsMgr.AddNamespace('', 'urn:d');
        Observer.Observe('empty_prefix_unprefixed_xpath', Format(Doc.SelectNodes('//b', NsMgr, L)));
        Observer.Observe('count', Format(L.Count()));
        Observer.Expect('empty_prefix_unprefixed_xpath', 'Yes');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceManager_Uninitialized_Use()
    var
        Doc: XmlDocument;
        NsMgr: XmlNamespaceManager;
        L: XmlNodeList;
    begin
        Load('<a><b/></a>', Doc);
        Observer.Observe('empty_manager', Format(Doc.SelectNodes('//b', NsMgr, L)));
        Observer.Observe('count', Format(L.Count()));
        Observer.Expect('empty_manager', 'Yes');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Namespaces_Declaration_Output()
    var
        E: XmlElement;
        Txt: Text;
        Doc: XmlDocument;
    begin
        E := XmlElement.Create('a', 'urn:d');
        E.Add(XmlElement.Create('b', 'urn:d'));
        E.Add(XmlElement.Create('c', 'urn:e'));
        E.Add(XmlElement.Create('d'));
        E.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Doc := XmlDocument.Create();
        Doc.Add(E);
        Doc.WriteTo(Txt);
        Observer.Observe('doc_out', Txt);
        Observer.Expect('out', '<a xmlns="urn:d">\r\n  <b />\r\n  <c xmlns="urn:e" />\r\n  <d xmlns="" />\r\n</a>');
        Observer.Expect('doc_out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a xmlns="urn:d">\r\n  <b />\r\n  <c xmlns="urn:e" />\r\n  <d xmlns="" />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Namespaces_Prefix_Preserved()
    var
        Doc: XmlDocument;
        Txt: Text;
    begin
        Load('<p:a xmlns:p="urn:p"><p:b/><c xmlns="urn:q"/></p:a>', Doc);
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<p:a xmlns:p="urn:p">\r\n  <p:b />\r\n  <c xmlns="urn:q" />\r\n</p:a>');
        Observer.Verify();
    end;

    [Test]
    procedure Namespaces_SetDefault_Via_Attribute()
    var
        E: XmlElement;
        Txt: Text;
    begin
        E := XmlElement.Create('a');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        asserterror E.Add(XmlAttribute.CreateNamespaceDeclaration('', 'urn:d'));
        Observer.ObserveError('af476');
        E.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Observe('ns', '[' + E.NamespaceUri() + ']');
        Observer.Expect('af476|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('af476|code', 'Argument');
        Observer.Expect('out', '<a xmlns:p="urn:p" />');
        Observer.Expect('ns', '[]');
        Observer.Verify();
    end;
}
