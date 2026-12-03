// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Page.Run / Page.RunModal overloads (number; number and record; number, record and field), the Action returned by RunModal, SetRecord, SetTableView, GetRecord, LookupMode of a Page variable
// BC versions: 29

codeunit 56478 "LT P82 Page Run SetTableView"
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
    procedure ListScan(var P: TestPage "LT P82 List")
    var
        N: Integer;
    begin
        if P.First() then
            repeat
                N += 1;
                Observer.Observe('row' + Format(N), P.NoCtl.Value());
            until not P.Next();
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ListScan')]
    procedure PageVar_SetTableView_Filters()
    var
        Item: Record "LT P82 Item";
        Pg: Page "LT P82 List";
        Result: Action;
    begin
        Seed();
        Item.SetFilter(Qty, '>=2');
        Pg.SetTableView(Item);
        Result := Pg.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('row1', 'B');
        Observer.Expect('row2', 'C');
        Observer.Expect('row3', '');
        Observer.Expect('action', 'OK');
        Observer.Expect('log', 'List OnOpenPage filter=Qty: >=2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListScan')]
    procedure PageVar_SetTableView_Sorting()
    var
        Item: Record "LT P82 Item";
        Pg: Page "LT P82 List";
    begin
        Seed();
        Item.SetCurrentKey(Qty);
        Item.Ascending(false);
        Pg.SetTableView(Item);
        Pg.RunModal();
        Observer.Expect('row1', 'C');
        Observer.Expect('row2', 'B');
        Observer.Expect('row3', 'A');
        Observer.Expect('row4', '');
        Observer.Verify();
    end;
}
