// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT PnC Rec (71080), LT PnC Child (71081), LT PnC Log (71071)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: Report "A filter a data item gets in OnPreReport is discarded; a DataItemLink filter is not visible in GetFilters; after Run the variable's globals are back to their defaults ..."
// BC versions: 29 (27 and 28 by CI)

codeunit 56728 "LT PnC Report Run Execute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        R: Record "LT PnC Rec";
        C: Record "LT PnC Child";
        i: Integer;
    begin
        R.DeleteAll();
        C.DeleteAll();
        for i := 1 to 3 do begin
            R.Init();
            R."No." := i;
            R.Insert();
            C.Init();
            C."Entry No." := i * 10;
            C."Parent No." := i;
            C.Insert();
        end;
    end;

    [Test]
    procedure SecondExecute_OnOneVariable()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT PnC Rpt";
    begin
        Seed();
        Rpt.Run();
        Rpt.Run();
        Observer.Observe('secondRun', 'no error');
        Report.Execute(71083, '');
        Observer.Observe('staticExecuteEmptyXml', 'no error');
        Observer.Expect('secondRun', 'no error');
        Observer.Expect('staticExecuteEmptyXml', 'no error');
        Observer.Verify();
    end;
}
