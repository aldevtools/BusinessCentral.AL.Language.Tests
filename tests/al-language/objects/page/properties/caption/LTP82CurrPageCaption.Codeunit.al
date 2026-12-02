// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: CurrPage.Update(false/true/default), Close, Editable, SaveRecord, SetSelectionFilter, ObjectId(true/false), Caption (read and assigned) called from page actions, with the trigger log and the stored rows
// BC versions: 29

codeunit 56466 "LT P82 CurrPage Caption"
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
    procedure Caption_ReadAndAssign()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Card: TestPage "LT P82 Card";
    begin
        Seed();
        Card.OpenView();
        Observer.Observe('testpage-caption-before', Card.Caption());
        Card.ActCaption.Invoke();
        Card.ActSetCaption.Invoke();
        Observer.Observe('testpage-caption-after', Card.Caption());
        Observer.Observe('log', Log.Dump());
        Card.Close();
        Card.OpenView();
        Observer.Observe('testpage-caption-reopened', Card.Caption());
        Card.Close();
        Observer.Expect('testpage-caption-before', 'LT P82 Card Caption - A');
        Observer.Expect('testpage-caption-after', 'Changed caption - A');
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(A);OnAfterGetRecord(A);caption=LT P82 Card Caption;OnAfterGetRecord(A);OnAfterGetRecord(A);OnAfterGetRecord(A);caption=Changed caption;OnAfterGetRecord(A);OnAfterGetRecord(A)');
        Observer.Expect('testpage-caption-reopened', 'LT P82 Card Caption - A');
        Observer.Verify();
    end;

    [Test]
    procedure Caption_List_Open()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT P82 List";
    begin
        Seed();
        List.OpenView();
        Observer.Observe('list-caption', List.Caption());
        List.Close();
        List.OpenEdit();
        Observer.Observe('list-caption-edit', List.Caption());
        List.Close();
        Observer.Expect('list-caption', 'LT P82 List Caption');
        Observer.Expect('list-caption-edit', 'LT P82 List Caption');
        Observer.Verify();
    end;
}
