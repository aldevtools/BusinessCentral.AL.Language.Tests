// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-class
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 81850, pages 81851-81853 (UnopenedFixtures.al)
// Probe: corpus issue 673 item 1 (al-runtime-rs #292). Every literal asserted below is what BC 27.5, 28.5 and 29.0 produced in the corpus CI.
// Facts: CurrPage methods (Update(false/true), SaveRecord, Activate, Caption, Editable, SetSelectionFilter, Rec) run by a procedure of a Page variable that was never opened: ListPart with a temporary Integer source, List and Card with a table; called directly and through a TryFunction; with SetRecord/SetTableView before; RunModal of the same variable afterwards.
// BC versions: 27+

codeunit 56404 "LT BL Unopened Cu SetTableView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerSeen: Text;

    local procedure Seed()
    var
        Row: Record "ALT Shape 01";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
    end;

    [Test]
    procedure SetTableView_Then_Update_Card()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 01";
        P: Page "LT BL Unopened Card";
    begin
        Seed();
        Row.SetRange(Id, 2);
        P.SetTableView(Row);
        Observer.Observe('rec-before', P.Act('rec'));
        Observer.Observe('update-true', P.Act('update-true'));
        Observer.Observe('rec-after', P.Act('rec'));
        Observer.Expect('rec-before', 'start [0] [Id: 2] end');
        Observer.Expect('update-true', 'start end');
        Observer.Expect('rec-after', 'start [0] [Id: 2] end');
        Observer.Verify();
    end;
}
