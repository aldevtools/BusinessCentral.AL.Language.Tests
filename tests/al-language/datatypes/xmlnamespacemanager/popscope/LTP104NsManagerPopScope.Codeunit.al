// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace
// BC versions: 29 (27 and 28 by CI)

codeunit 57146 "LT P104 NsManager PopScope"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Has(var Observer: Codeunit "Probe Observer"; var Mgr: XmlNamespaceManager; Name: Text; Prefix: Text)
    var
        Uri: Text;
        Found: Boolean;
    begin
        Found := Mgr.LookupNamespace(Prefix, Uri);
        Observer.Observe(Name, Format(Mgr.HasNamespace(Prefix)) + ':' + Format(Found) + ':[' + Uri + ']');
    end;

    [TryFunction]
    local procedure TryPop(var Mgr: XmlNamespaceManager)
    begin
        Mgr.PopScope();
    end;

    [Test]
    procedure P104_PopScope_Unbalanced()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        if TryPop(Mgr) then
            Observer.Observe('pop_fresh', 'ok')
        else
            Observer.ObserveError('pop_fresh');
        Mgr.AddNamespace('p', 'urn:p');
        if TryPop(Mgr) then
            Observer.Observe('pop_without_push', 'ok')
        else
            Observer.ObserveError('pop_without_push');
        Has(Observer, Mgr, 'p_after_unbalanced_pop', 'p');
        Mgr.PushScope();
        Mgr.PopScope();
        if TryPop(Mgr) then
            Observer.Observe('pop_second', 'ok')
        else
            Observer.ObserveError('pop_second');
        Mgr.PushScope();
        Mgr.PushScope();
        Mgr.PopScope();
        Mgr.PopScope();
        Has(Observer, Mgr, 'balanced_p', 'p');
        Observer.Expect('pop_fresh', 'ok');
        Observer.Expect('pop_without_push', 'ok');
        Observer.Expect('p_after_unbalanced_pop', 'Yes:Yes:[urn:p]');
        Observer.Expect('pop_second', 'ok');
        Observer.Expect('balanced_p', 'Yes:Yes:[urn:p]');
        Observer.Verify();
    end;
}
