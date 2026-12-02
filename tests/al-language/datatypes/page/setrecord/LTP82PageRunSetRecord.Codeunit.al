// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Page.Run / Page.RunModal overloads (number; number and record; number, record and field), the Action returned by RunModal, SetRecord, SetTableView, GetRecord, LookupMode of a Page variable
// BC versions: 29

codeunit 56479 "LT P82 Page Run SetRecord"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";

    local procedure Seed()
    var
        Item: Record "LT P82 Item";
    begin
        Item.DeleteAll();
        Log.Reset();
        Item."No." := 'A';
        Item.Name := 'Alpha';
        Item.Qty := 1;
        Item.Insert();
        Item."No." := 'B';
        Item.Name := 'Beta';
        Item.Qty := 2;
        Item.Insert();
        Item."No." := 'C';
        Item.Name := 'Gamma';
        Item.Qty := 3;
        Item.Insert();
    end;

    [ModalPageHandler]
    procedure ListOk(var P: TestPage "LT P82 List")
    begin
        Observer.Observe('list-no', P.NoCtl.Value());
        Observer.Observe('list-caption', P.Caption());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ListOk')]
    procedure PageVar_SetRecord_Positions()
    var
        Item: Record "LT P82 Item";
        Pg: Page "LT P82 List";
    begin
        Seed();
        Item.Get('C');
        Pg.SetRecord(Item);
        Pg.RunModal();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('list-no', 'C');
        Observer.Expect('list-caption', 'LT P82 List Caption');
        Observer.Expect('log', 'List OnOpenPage filter=');
        Observer.Verify();
    end;
}
