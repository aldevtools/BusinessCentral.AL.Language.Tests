// Observe-only probes (writer A). Rows: XML WriteTo shape, whitespace, adjacent text, add parent copy/share, root/parent,
// XPath, ReadFrom invalid, DocumentType, ReadFrom(InStream).
codeunit 57064 "PA Xml Co GetNamespaceOfPrefix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure GetNamespaceOfPrefix_Empty_Statement()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        Ns: Text;
    begin
        XmlDocument.ReadFrom('<r xmlns="urn:def"/>', Doc);
        Doc.GetRoot(Root);
        asserterror Root.GetNamespaceOfPrefix('', Ns);
        O.ObserveError('empty_prefix_statement');
        O.Observe('ns_after', Ns);
        O.Observe('namespace_uri', Root.NamespaceUri());
        asserterror Root.GetNamespaceOfPrefix('nope', Ns);
        O.ObserveError('unknown_prefix_statement');
        O.Expect('empty_prefix_statement|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        O.Expect('empty_prefix_statement|code', 'Argument');
        O.Expect('ns_after', '');
        O.Expect('namespace_uri', 'urn:def');
        O.Expect('unknown_prefix_statement|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        O.Expect('unknown_prefix_statement|code', 'Argument');
        O.Verify();
    end;
}
