// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Page.Run / Page.RunModal overloads (number; number and record; number, record and field), the Action returned by RunModal, SetRecord, SetTableView, GetRecord, LookupMode of a Page variable
// BC versions: 29

codeunit 56476 "LT P82 Page Run LookupMode"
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
    procedure ListPickC(var P: TestPage "LT P82 List")
    begin
        P.GoToKey('C');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ListCancel(var P: TestPage "LT P82 List")
    begin
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ListPickC')]
    procedure PageVar_LookupMode_GetRecord()
    var
        Item: Record "LT P82 Item";
        Picked: Record "LT P82 Item";
        Pg: Page "LT P82 List";
        Result: Action;
    begin
        Seed();
        Observer.Observe('lookupmode-default', Format(Pg.LookupMode()));
        Pg.LookupMode(true);
        Observer.Observe('lookupmode-set', Format(Pg.LookupMode()));
        Item.Get('A');
        Pg.SetRecord(Item);
        Result := Pg.RunModal();
        Observer.Observe('action', Format(Result));
        Pg.GetRecord(Picked);
        Observer.Observe('picked', Picked."No.");
        Observer.Observe('picked-name', Picked.Name);
        Observer.Observe('lookupmode-after', Format(Pg.LookupMode()));
        Observer.Expect('lookupmode-default', 'No');
        Observer.Expect('lookupmode-set', 'Yes');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', 'C');
        Observer.Expect('picked-name', 'Gamma');
        Observer.Expect('lookupmode-after', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure PageVar_LookupMode_Cancel_Action()
    var
        Pg: Page "LT P82 List";
        Result: Action;
    begin
        Seed();
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Expect('action', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPickC')]
    procedure PageVar_NotLookupMode_HandlerSees()
    var
        Pg: Page "LT P82 List";
        Result: Action;
    begin
        Seed();
        Result := Pg.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Expect('action', 'OK');
        Observer.Verify();
    end;
}
