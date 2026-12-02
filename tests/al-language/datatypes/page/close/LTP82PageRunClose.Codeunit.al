// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Page.Run / Page.RunModal overloads (number; number and record; number, record and field), the Action returned by RunModal, SetRecord, SetTableView, GetRecord, LookupMode of a Page variable
// BC versions: 29

codeunit 56477 "LT P82 Page Run Close"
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
    procedure CardActClose(var P: TestPage "LT P82 Card")
    begin
        Observer.Observe('card-no', P.NoCtl.Value());
        P.ActClose.Invoke();
    end;

    [ModalPageHandler]
    procedure ListClose(var P: TestPage "LT P82 List")
    begin
        P.ActClose.Invoke();
    end;

    [Test]
    [HandlerFunctions('CardActClose')]
    procedure RunModal_CurrPageClose_Action()
    var
        Item: Record "LT P82 Item";
        Result: Action;
    begin
        Seed();
        Item.Get('A');
        Result := Page.RunModal(Page::"LT P82 Card", Item);
        Observer.Observe('action', Format(Result));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('card-no', 'A');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(A);OnAfterGetRecord(A);OnQueryClosePage(LookupCancel);OnClosePage;OnAfterGetRecord(A)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListClose')]
    procedure RunModal_List_CurrPageClose_Action()
    var
        Result: Action;
    begin
        Seed();
        Result := Page.RunModal(Page::"LT P82 List");
        Observer.Observe('action', Format(Result));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'List OnOpenPage filter=');
        Observer.Verify();
    end;
}
