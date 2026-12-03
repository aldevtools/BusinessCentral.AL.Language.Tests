// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT PnC Rec (71080), LT PnC Child (71081), LT PnC Log (71071)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: Report "A filter a data item gets in OnPreReport is discarded; a DataItemLink filter is not visible in GetFilters; after Run the variable's globals are back to their defaults ..."
// BC versions: 29 (27 and 28 by CI)

codeunit 56727 "LT PnC Report TransactionType"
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
    procedure TransactionTypeSnapshot()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnC Log 2";
        Rpt: Report "LT PnC Rpt Snap";
    begin
        Seed();
        Log.Reset();
        asserterror Rpt.Run();
        Observer.ObserveError('af253');
        Observer.Observe('withPendingWrites', Log.Joined());
        Observer.Expect('af253|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('af253|code', 'DB:Ok');
        Observer.Expect('withPendingWrites', '');
        Observer.Verify();
    end;

    [Test]
    procedure TransactionTypeSnapshot_ThenWrite()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnC Log 2";
        Rpt: Report "LT PnC Rpt Snap";
        R: Record "LT PnC Rec";
    begin
        Seed();
        asserterror Rpt.Run();
        Observer.ObserveError('af268');
        Log.Reset();
        R."No." := 99;
        R.Insert();
        asserterror Rpt.Run();
        Observer.ObserveError('af273');
        Observer.Observe('afterAnotherWrite', Log.Joined());
        Observer.Expect('af268|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('af268|code', 'DB:Ok');
        Observer.Expect('af273|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('af273|code', 'DB:Ok');
        Observer.Expect('afterAnotherWrite', '');
        Observer.Verify();
    end;
}
