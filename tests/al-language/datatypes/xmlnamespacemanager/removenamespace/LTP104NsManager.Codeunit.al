// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace
// BC versions: 29 (27 and 28 by CI)

codeunit 71830 "LT P104 NsManager"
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

    local procedure Has(var Observer: Codeunit "Probe Observer"; var Mgr: XmlNamespaceManager; Name: Text; Prefix: Text)
    var
        Uri: Text;
        Found: Boolean;
    begin
        Found := Mgr.LookupNamespace(Prefix, Uri);
        Observer.Observe(Name, Format(Mgr.HasNamespace(Prefix)) + ':' + Format(Found) + ':[' + Uri + ']');
    end;

    [TryFunction]
    local procedure TryRemove(var Mgr: XmlNamespaceManager; Prefix: Text; Uri: Text)
    begin
        Mgr.RemoveNamespace(Prefix, Uri);
    end;

    [Test]
    procedure P104_RemoveNamespace()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('p', 'urn:p');
        Mgr.AddNamespace('q', 'urn:q');
        Mgr.RemoveNamespace('p', 'urn:p');
        Has(Observer, Mgr, 'p_removed', 'p');
        Has(Observer, Mgr, 'q_kept', 'q');
        Lk(Observer, Mgr, 'p_uri_gone', 'urn:p');
        if TryRemove(Mgr, 'p', 'urn:p') then
            Observer.Observe('remove_again', 'ok')
        else
            Observer.ObserveError('remove_again');
        if TryRemove(Mgr, 'zz', 'urn:zz') then
            Observer.Observe('remove_unknown', 'ok')
        else
            Observer.ObserveError('remove_unknown');
        if TryRemove(Mgr, 'q', 'urn:wrong') then
            Observer.Observe('remove_wrong_uri', 'ok')
        else
            Observer.ObserveError('remove_wrong_uri');
        Has(Observer, Mgr, 'q_after_wrong_uri', 'q');
        if TryRemove(Mgr, '', '') then
            Observer.Observe('remove_empty', 'ok')
        else
            Observer.ObserveError('remove_empty');
        if TryRemove(Mgr, 'xml', 'http://www.w3.org/XML/1998/namespace') then
            Observer.Observe('remove_xml', 'ok')
        else
            Observer.ObserveError('remove_xml');
        Has(Observer, Mgr, 'xml_after', 'xml');
        Observer.Expect('p_removed', 'No:No:[]');
        Observer.Expect('q_kept', 'Yes:Yes:[urn:q]');
        Observer.Expect('p_uri_gone', 'No:[unset]');
        Observer.Expect('remove_again', 'ok');
        Observer.Expect('remove_unknown', 'ok');
        Observer.Expect('remove_wrong_uri', 'ok');
        Observer.Expect('q_after_wrong_uri', 'Yes:Yes:[urn:q]');
        Observer.Expect('remove_empty', 'ok');
        Observer.Expect('remove_xml', 'ok');
        Observer.Expect('xml_after', 'No:Yes:[http://www.w3.org/XML/1998/namespace]');
        Observer.Verify();
    end;

    [Test]
    procedure P104_RemoveNamespace_InScope()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('p', 'urn:outer');
        Mgr.PushScope();
        Mgr.AddNamespace('q', 'urn:inner');
        Mgr.RemoveNamespace('p', 'urn:outer');
        Has(Observer, Mgr, 'inner_p_removed', 'p');
        Mgr.RemoveNamespace('q', 'urn:inner');
        Has(Observer, Mgr, 'inner_q_removed', 'q');
        Mgr.PopScope();
        Has(Observer, Mgr, 'outer_p_after_pop', 'p');
        Has(Observer, Mgr, 'outer_q_after_pop', 'q');
        Mgr.AddNamespace('p', 'urn:one');
        Mgr.AddNamespace('p', 'urn:two');
        Mgr.RemoveNamespace('p', 'urn:one');
        Has(Observer, Mgr, 'p_redefined_remove_old', 'p');
        Mgr.RemoveNamespace('p', 'urn:two');
        Has(Observer, Mgr, 'p_redefined_remove_new', 'p');
        Observer.Expect('inner_p_removed', 'No:Yes:[urn:outer]');
        Observer.Expect('inner_q_removed', 'No:No:[]');
        Observer.Expect('outer_p_after_pop', 'Yes:Yes:[urn:outer]');
        Observer.Expect('outer_q_after_pop', 'No:No:[]');
        Observer.Expect('p_redefined_remove_old', 'Yes:Yes:[urn:two]');
        Observer.Expect('p_redefined_remove_new', 'No:No:[]');
        Observer.Verify();
    end;
}
