// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace
// BC versions: 29 (27 and 28 by CI)

codeunit 57144 "LT P104 NsManager PushScope"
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

    [Test]
    procedure P104_PushScope_PopScope()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('p', 'urn:outer');
        Mgr.PushScope();
        Has(Observer, Mgr, 'inner_sees_outer', 'p');
        Mgr.AddNamespace('q', 'urn:inner');
        Has(Observer, Mgr, 'inner_q', 'q');
        Mgr.AddNamespace('p', 'urn:shadow');
        Has(Observer, Mgr, 'inner_p_shadow', 'p');
        Lk(Observer, Mgr, 'inner_lookup_outer_uri', 'urn:outer');
        Lk(Observer, Mgr, 'inner_lookup_shadow_uri', 'urn:shadow');
        Mgr.PopScope();
        Has(Observer, Mgr, 'popped_q', 'q');
        Has(Observer, Mgr, 'popped_p', 'p');
        Lk(Observer, Mgr, 'popped_lookup_inner', 'urn:inner');
        Lk(Observer, Mgr, 'popped_lookup_outer', 'urn:outer');
        Observer.Expect('inner_sees_outer', 'No:Yes:[urn:outer]');
        Observer.Expect('inner_q', 'Yes:Yes:[urn:inner]');
        Observer.Expect('inner_p_shadow', 'Yes:Yes:[urn:shadow]');
        Observer.Expect('inner_lookup_outer_uri', 'No:[unset]');
        Observer.Expect('inner_lookup_shadow_uri', 'Yes:[p]');
        Observer.Expect('popped_q', 'No:No:[]');
        Observer.Expect('popped_p', 'Yes:Yes:[urn:outer]');
        Observer.Expect('popped_lookup_inner', 'No:[unset]');
        Observer.Expect('popped_lookup_outer', 'Yes:[p]');
        Observer.Verify();
    end;
}
