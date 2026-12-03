// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: CurrPage.Update(false/true/default), Close, Editable, SaveRecord, SetSelectionFilter, ObjectId(true/false), Caption (read and assigned) called from page actions, with the trigger log and the stored rows
// BC versions: 29

codeunit 56464 "LT P82 CurrPage SaveRecord"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Item: Record "LT P82 Item";
        Log: Codeunit "LT P82 Log";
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

    [Test]
    procedure SaveRecord_StoresPendingEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Item: Record "LT P82 Item";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('A');
        Card.NameCtl.SetValue('Saved by action');
        Item.Get('A');
        Observer.Observe('stored-before', Item.Name);
        Card.ActSave.Invoke();
        Item.Get('A');
        Observer.Observe('stored-after', Item.Name);
        Observer.Observe('log', Log.Dump());
        Card.Close();
        Observer.Expect('stored-before', 'Alpha');
        Observer.Expect('stored-after', 'Saved by action');
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(A);OnAfterGetRecord(A);OnAfterGetRecord(A);saved;OnAfterGetRecord(A)');
        Observer.Verify();
    end;

    [Test]
    procedure SaveRecord_InViewMode()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenView();
        Card.ActSave.Invoke();
        Observer.Observe('log', Log.Dump());
        Card.Close();
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(A);OnAfterGetRecord(A);saved;OnAfterGetRecord(A)');
        Observer.Verify();
    end;

    [Test]
    procedure SaveRecord_NewRecordWithoutKey()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT P82 Item";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenNew();
        Card.NameCtl.SetValue('No key yet');
        Card.ActSave.Invoke();
        Observer.Observe('save-without-key', 'no error');
        Observer.Observe('count', Format(Item.Count()));
        Observer.Expect('save-without-key', 'no error');
        Observer.Expect('count', '4');
        Observer.Verify();
    end;
}
