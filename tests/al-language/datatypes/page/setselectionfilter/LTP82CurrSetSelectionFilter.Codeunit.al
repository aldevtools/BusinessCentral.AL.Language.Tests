// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: CurrPage.Update(false/true/default), Close, Editable, SaveRecord, SetSelectionFilter, ObjectId(true/false), Caption (read and assigned) called from page actions, with the trigger log and the stored rows
// BC versions: 29

codeunit 56465 "LT P82 Curr SetSelectionFilter"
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
    procedure SetSelectionFilter_OnTheCurrentRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        List: TestPage "LT P82 List";
    begin
        Seed();
        List.OpenView();
        Observer.Observe('log-open', Log.Dump());
        Log.Reset();
        List.First();
        List.ActSelFilter.Invoke();
        List.Next();
        List.ActSelFilter.Invoke();
        List.Last();
        List.ActSelFilter.Invoke();
        Observer.Observe('log', Log.Dump());
        List.Close();
        Observer.Expect('log-open', 'List OnOpenPage filter=');
        Observer.Expect('log', 'sel=1 filter=A;sel=1 filter=B;sel=1 filter=C');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_WithPageFilter()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        List: TestPage "LT P82 List";
    begin
        Seed();
        List.OpenView();
        List.Filter.SetFilter(Qty, '>=2');
        List.First();
        List.ActSelFilter.Invoke();
        Observer.Observe('log', Log.Dump());
        List.Close();
        Observer.Expect('log', 'List OnOpenPage filter=;sel=1 filter=B');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_EmptyPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
        Item: Record "LT P82 Item";
        List: TestPage "LT P82 List";
    begin
        Item.DeleteAll();
        Log.Reset();
        List.OpenView();
        List.ActSelFilter.Invoke();
        Observer.Observe('log', Log.Dump());
        List.Close();
        Observer.Expect('log', 'List OnOpenPage filter=;sel=0 filter=''''');
        Observer.Verify();
    end;
}
