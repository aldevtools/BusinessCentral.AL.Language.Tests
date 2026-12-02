// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT PnC Rec (71080), LT PnC Child (71081), LT PnC Log (71071)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: Report "A filter a data item gets in OnPreReport is discarded; a DataItemLink filter is not visible in GetFilters; after Run the variable's globals are back to their defaults ..."
// BC versions: 29 (27 and 28 by CI)

codeunit 56729 "LT PnC Report Run SetTableView"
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
    procedure SetTableView_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnC Log 2";
        Rpt: Report "LT PnC Rpt";
        R: Record "LT PnC Rec";
    begin
        Seed();
        Log.Reset();
        R.SetRange("No.", 2, 3);
        Rpt.SetTableView(R);
        Rpt.Run();
        Observer.Observe('range', Log.Joined());
        Clear(Rpt);
        Log.Reset();
        R.Reset();
        R.SetCurrentKey(Name);
        Rpt.SetTableView(R);
        Rpt.Run();
        Observer.Observe('keyOnly', Log.Joined());
        Clear(Rpt);
        Log.Reset();
        R.Reset();
        R.SetFilter("No.", '<>2');
        R.SetCurrentKey("No.");
        Rpt.SetTableView(R);
        Rpt.Run();
        Observer.Observe('filterAndKey', Log.Joined());
        Observer.Expect('range', 'Init|PreReport:|PreDI:2:No.: 2..3|R2|KidFilters:|K20|R3|KidFilters:|K30|PostReport:No.: 2..3');
        Observer.Expect('keyOnly', 'Init|PreReport:|PreDI:3:|R1|KidFilters:|K10|R2|KidFilters:|K20|R3|KidFilters:|K30|PostReport:');
        Observer.Expect('filterAndKey', 'Init|PreReport:|PreDI:2:No.: <>2|R1|KidFilters:|K10|R3|KidFilters:|K30|PostReport:No.: <>2');
        Observer.Verify();
    end;
}
