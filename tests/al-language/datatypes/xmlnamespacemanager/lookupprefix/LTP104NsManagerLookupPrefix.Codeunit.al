// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace
// BC versions: 29 (27 and 28 by CI)

codeunit 57143 "LT P104 NsManager LookupPrefix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryLookup(var Mgr: XmlNamespaceManager; Uri: Text; var Found: Boolean; var Result: Text)
    begin
        Found := Mgr.LookupPrefix(Uri, Result);
    end;

    local procedure Lk(var Observer: Codeunit "Probe Observer"; var Mgr: XmlNamespaceManager; Name: Text; Uri: Text)
    var
        Found: Boolean;
        R: Text;
    begin
        R := 'unset';
        if TryLookup(Mgr, Uri, Found, R) then
            Observer.Observe(Name, Format(Found) + ':[' + R + ']')
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure P104_LookupPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Lk(Observer, Mgr, 'empty_manager', 'urn:p');
        Mgr.AddNamespace('p', 'urn:p');
        Lk(Observer, Mgr, 'found', 'urn:p');
        Lk(Observer, Mgr, 'missing', 'urn:zz');
        Lk(Observer, Mgr, 'empty_uri', '');
        Lk(Observer, Mgr, 'case_differs', 'URN:P');
        Lk(Observer, Mgr, 'xml_uri', 'http://www.w3.org/XML/1998/namespace');
        Lk(Observer, Mgr, 'xmlns_uri', 'http://www.w3.org/2000/xmlns/');
        Mgr.AddNamespace('q', 'urn:p');
        Lk(Observer, Mgr, 'two_prefixes_same_uri', 'urn:p');
        Mgr.AddNamespace('', 'urn:default');
        Lk(Observer, Mgr, 'default_prefix', 'urn:default');
        Mgr.AddNamespace('r', '');
        Lk(Observer, Mgr, 'empty_uri_added', '');
        Mgr.AddNamespace('p', 'urn:other');
        Lk(Observer, Mgr, 'redefined_old', 'urn:p');
        Lk(Observer, Mgr, 'redefined_new', 'urn:other');
        Observer.Expect('empty_manager', 'No:[unset]');
        Observer.Expect('found', 'Yes:[p]');
        Observer.Expect('missing', 'No:[unset]');
        Observer.Expect('empty_uri', 'Yes:[]');
        Observer.Expect('case_differs', 'No:[unset]');
        Observer.Expect('xml_uri', 'Yes:[xml]');
        Observer.Expect('xmlns_uri', 'Yes:[xmlns]');
        Observer.Expect('two_prefixes_same_uri', 'Yes:[q]');
        Observer.Expect('default_prefix', 'Yes:[]');
        Observer.Expect('empty_uri_added', 'Yes:[r]');
        Observer.Expect('redefined_old', 'Yes:[q]');
        Observer.Expect('redefined_new', 'Yes:[p]');
        Observer.Verify();
    end;
}
