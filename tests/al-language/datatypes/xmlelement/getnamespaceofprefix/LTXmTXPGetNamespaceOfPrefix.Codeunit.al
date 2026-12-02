// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73404
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57137 "LT XmT XP GetNamespaceOfPrefix"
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
    procedure Namespaces_XPath_GetNamespaceOfPrefix()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Uri: Text;
        Prefix: Text;
    begin
        Load('<p:a xmlns:p="urn:p" xmlns="urn:d"/>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('ns_of_p', Format(Root.GetNamespaceOfPrefix('p', Uri)));
        Observer.Observe('ns_of_p_value', Uri);
        Observer.Observe('ns_of_empty', Format(Root.GetNamespaceOfPrefix('', Uri)));
        Observer.Observe('ns_of_empty_value', Uri);
        Observer.Observe('ns_of_missing', Format(Root.GetNamespaceOfPrefix('zz', Uri)));
        Observer.Observe('prefix_of_p', Format(Root.GetPrefixOfNamespace('urn:p', Prefix)));
        Observer.Observe('prefix_of_p_value', Prefix);
        Observer.Observe('prefix_of_d', Format(Root.GetPrefixOfNamespace('urn:d', Prefix)));
        Observer.Observe('prefix_of_d_value', '[' + Prefix + ']');
        Observer.Observe('prefix_of_missing', Format(Root.GetPrefixOfNamespace('urn:zz', Prefix)));
        Observer.Expect('ns_of_p', 'Yes');
        Observer.Expect('ns_of_p_value', 'urn:p');
        Observer.Expect('ns_of_empty', 'No');
        Observer.Expect('ns_of_empty_value', 'urn:p');
        Observer.Expect('ns_of_missing', 'No');
        Observer.Expect('prefix_of_p', 'Yes');
        Observer.Expect('prefix_of_p_value', 'p');
        Observer.Expect('prefix_of_d', 'Yes');
        Observer.Expect('prefix_of_d_value', '[]');
        Observer.Expect('prefix_of_missing', 'Yes');
        Observer.Verify();
    end;
}
