// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: CurrPage.Update(false/true/default), Close, Editable, SaveRecord, SetSelectionFilter, ObjectId(true/false), Caption (read and assigned) called from page actions, with the trigger log and the stored rows
// BC versions: 29

codeunit 56463 "LT P82 CurrPage Close"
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
    procedure Close_FromAction_Triggers()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenView();
        Card.GoToKey('A');
        Log.Reset();
        Card.ActClose.Invoke();
        Observer.Observe('log-after-currpage-close', Log.Dump());
        Observer.Expect('log-after-currpage-close', 'OnAfterGetRecord(A);OnQueryClosePage(OK);OnClosePage;OnAfterGetRecord(A)');
        Observer.Verify();
    end;

    [Test]
    procedure Close_TestPageClose_Triggers()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenView();
        Log.Reset();
        Card.Close();
        Observer.Observe('log-after-testpage-close', Log.Dump());
        Observer.Expect('log-after-testpage-close', 'OnQueryClosePage(OK);OnClosePage');
        Observer.Verify();
    end;

    [Test]
    procedure Close_ThenUseTestPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenView();
        Card.ActClose.Invoke();
        asserterror Observer.Observe('name-after-close', Card.NameCtl.Value());
        Observer.ObserveError('value-after-currpage-close');
        asserterror Card.ActUpdate.Invoke();
        Observer.ObserveError('invoke-after-currpage-close');
        asserterror Card.Close();
        Observer.ObserveError('close-after-currpage-close');
        Observer.Expect('value-after-currpage-close|text', 'The TestPage is not open.');
        Observer.Expect('value-after-currpage-close|code', 'TestPageNotOpened');
        Observer.Expect('invoke-after-currpage-close|text', 'The TestPage is not open.');
        Observer.Expect('invoke-after-currpage-close|code', 'TestPageNotOpened');
        Observer.Expect('close-after-currpage-close|text', 'The TestPage is not open.');
        Observer.Expect('close-after-currpage-close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;
}
