// Split from P104NsManager.al (corpus restructure): the tests of this file that belong to language/attributes/scope.

codeunit 50195 "LT P104 NsManager Lang"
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
