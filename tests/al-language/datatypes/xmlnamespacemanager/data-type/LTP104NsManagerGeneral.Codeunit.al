// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace
// BC versions: 29 (27 and 28 by CI)

codeunit 57145 "LT P104 NsManager General"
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

    [Test]
    procedure P104_Scopes_Nested()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.PushScope();
        Mgr.AddNamespace('a', 'urn:1');
        Mgr.PushScope();
        Mgr.AddNamespace('b', 'urn:2');
        Mgr.PushScope();
        Mgr.AddNamespace('c', 'urn:3');
        Has(Observer, Mgr, 'level3_a', 'a');
        Has(Observer, Mgr, 'level3_b', 'b');
        Has(Observer, Mgr, 'level3_c', 'c');
        Mgr.PopScope();
        Has(Observer, Mgr, 'level2_b', 'b');
        Has(Observer, Mgr, 'level2_c', 'c');
        Mgr.PopScope();
        Has(Observer, Mgr, 'level1_a', 'a');
        Has(Observer, Mgr, 'level1_b', 'b');
        Mgr.PopScope();
        Has(Observer, Mgr, 'level0_a', 'a');
        Observer.Expect('level3_a', 'No:Yes:[urn:1]');
        Observer.Expect('level3_b', 'No:Yes:[urn:2]');
        Observer.Expect('level3_c', 'Yes:Yes:[urn:3]');
        Observer.Expect('level2_b', 'Yes:Yes:[urn:2]');
        Observer.Expect('level2_c', 'No:No:[]');
        Observer.Expect('level1_a', 'Yes:Yes:[urn:1]');
        Observer.Expect('level1_b', 'No:No:[]');
        Observer.Expect('level0_a', 'No:No:[]');
        Observer.Verify();
    end;
}
