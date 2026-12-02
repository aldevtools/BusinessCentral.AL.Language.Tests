// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: CurrPage.Update(false/true/default), Close, Editable, SaveRecord, SetSelectionFilter, ObjectId(true/false), Caption (read and assigned) called from page actions, with the trigger log and the stored rows
// BC versions: 29

codeunit 71202 "LT P82 CurrPage"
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
    procedure Update_False_KeepsPendingEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Item: Record "LT P82 Item";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('A');
        Observer.Observe('log-open', Log.Dump());
        Log.Reset();
        Card.NameCtl.SetValue('Edited');
        Observer.Observe('log-after-setvalue', Log.Dump());
        Log.Reset();
        Card.ActUpdate.Invoke();
        Observer.Observe('log-after-update-false', Log.Dump());
        Observer.Observe('name-on-page', Card.NameCtl.Value());
        Item.Get('A');
        Observer.Observe('name-stored', Item.Name);
        Card.Close();
        Item.Get('A');
        Observer.Observe('name-stored-after-close', Item.Name);
        Observer.Expect('log-open', 'OnOpenPage;OnAfterGetRecord(A);OnAfterGetRecord(A)');
        Observer.Expect('log-after-setvalue', '');
        Observer.Expect('log-after-update-false', 'OnAfterGetRecord(A);OnAfterGetRecord(A);OnAfterGetRecord(A)');
        Observer.Expect('name-on-page', 'Edited');
        Observer.Expect('name-stored', 'Edited');
        Observer.Expect('name-stored-after-close', 'Edited');
        Observer.Verify();
    end;

    [Test]
    procedure Update_True_SavesPendingEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Item: Record "LT P82 Item";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('B');
        Card.NameCtl.SetValue('Edited B');
        Log.Reset();
        Card.ActUpdateSave.Invoke();
        Observer.Observe('log-after-update-true', Log.Dump());
        Item.Get('B');
        Observer.Observe('name-stored', Item.Name);
        Card.Close();
        Observer.Expect('log-after-update-true', 'OnAfterGetRecord(B);OnAfterGetRecord(B);OnAfterGetRecord(B)');
        Observer.Expect('name-stored', 'Edited B');
        Observer.Verify();
    end;

    [Test]
    procedure Update_Default_Overload()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Item: Record "LT P82 Item";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('B');
        Card.NameCtl.SetValue('Edited default');
        Log.Reset();
        Card.ActUpdateDefault.Invoke();
        Observer.Observe('log-after-update', Log.Dump());
        Item.Get('B');
        Observer.Observe('name-stored', Item.Name);
        Card.Close();
        Observer.Expect('log-after-update', 'OnAfterGetRecord(B);OnAfterGetRecord(B);OnAfterGetRecord(B)');
        Observer.Expect('name-stored', 'Edited default');
        Observer.Verify();
    end;

    [Test]
    procedure Update_PicksUpRowChangedBehindThePage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Item: Record "LT P82 Item";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('C');
        Observer.Observe('name-before', Card.NameCtl.Value());
        Item.Get('C');
        Item.Name := 'Changed behind';
        Item.Modify();
        Observer.Observe('name-before-update', Card.NameCtl.Value());
        Card.ActUpdate.Invoke();
        Observer.Observe('name-after-update', Card.NameCtl.Value());
        Card.Close();
        Observer.Expect('name-before', 'Gamma');
        Observer.Expect('name-before-update', 'Gamma');
        Observer.Expect('name-after-update', 'Changed behind');
        Observer.Verify();
    end;
}
