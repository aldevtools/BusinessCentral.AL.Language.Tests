// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace
// BC versions: 29 (27 and 28 by CI)

codeunit 57147 "LT P104 NsManager Scope"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P104_Scope_With_XPath()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
        R: XmlElement;
        NL: XmlNodeList;
    begin
        R := XmlElement.Create('r', 'urn:a');
        R.Add(XmlElement.Create('c', 'urn:a'));
        R.Add(XmlElement.Create('c', 'urn:b'));
        Doc := XmlDocument.Create();
        Doc.Add(R);
        Mgr.AddNamespace('p', 'urn:a');
        Observer.Observe('outer', Format(Doc.SelectNodes('/p:r/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Mgr.PushScope();
        Mgr.AddNamespace('p', 'urn:b');
        Observer.Observe('shadowed', Format(Doc.SelectNodes('/p:r/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Observer.Observe('shadowed_c', Format(Doc.SelectNodes('/*/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Mgr.PopScope();
        Observer.Observe('restored', Format(Doc.SelectNodes('/p:r/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Mgr.RemoveNamespace('p', 'urn:a');
        asserterror Doc.SelectNodes('/p:r/p:c', Mgr, NL);
        Observer.ObserveError('after_remove');
        Observer.Expect('outer', 'Yes:1');
        Observer.Expect('shadowed', 'Yes:0');
        Observer.Expect('shadowed_c', 'Yes:1');
        Observer.Expect('restored', 'Yes:1');
        Observer.Expect('after_remove|text', 'Namespace prefix ''p'' is not defined.');
        Observer.Expect('after_remove|code', 'Xml:XPath');
        Observer.Verify();
    end;
}
