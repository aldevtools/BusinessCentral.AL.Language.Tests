// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Facts: Page variable members that P82PageVar.al does not cover: Update() without an argument on a variable that never ran and after its modal page closed,
// Update(true) after close, and Activate(), Activate(true), Update(), Update(false) on the variable while its page is shown (Page.Run caught by TestPage.Trap):
// ok or the error text, which row triggers run (log), and whether the page shows a change made to the row in the database before the call.
// BC versions: 27, 28, 29

codeunit 56480 "LT SM P82 Shown Var Activate"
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
        Item."No." := 'V1';
        Item.Name := 'Var one';
        Item.Qty := 1;
        Item.Insert();
        Item."No." := 'V2';
        Item.Name := 'Var two';
        Item.Qty := 2;
        Item.Insert();
    end;

    local procedure Rename(No: Code[20]; NewName: Text[50])
    var
        Item: Record "LT P82 Item";
    begin
        Item.Get(No);
        Item.Name := NewName;
        Item.Modify();
    end;

    [TryFunction]
    local procedure TryActivate(var Pg: Page "LT P82 Card"; Refresh: Boolean)
    begin
        Pg.Activate(Refresh);
    end;

    [TryFunction]
    local procedure TryActivateNoArg(var Pg: Page "LT P82 Card")
    begin
        Pg.Activate();
    end;

    local procedure Step(Name: Text; Ok: Boolean)
    begin
        Observer.Observe(Name, Format(Ok));
        Observer.Observe(Name + '-error', GetLastErrorText());
        Observer.Observe(Name + '-log', Log.Dump());
        Log.Reset();
        ClearLastError();
    end;

    [Test]
    procedure Shown_ActivateNoArg_AfterDatabaseChange()
    var
        Pg: Page "LT P82 Card";
        TP: TestPage "LT P82 Card";
        Item: Record "LT P82 Item";
    begin
        Seed();
        Item.Get('V1');
        Pg.SetRecord(Item);
        TP.Trap();
        Pg.Run();
        Observer.Observe('open-log', Log.Dump());
        Log.Reset();
        Rename('V1', 'Changed one');
        Step('activate', TryActivateNoArg(Pg));
        Observer.Observe('name', TP.NameCtl.Value());
        TP.Close();
        Observer.Observe('close-log', Log.Dump());
        Observer.Expect('open-log', 'OnOpenPage;OnAfterGetRecord(V1)');
        Observer.Expect('activate', 'Yes');
        Observer.Expect('activate-error', '');
        Observer.Expect('activate-log', '');
        Observer.Expect('name', 'Var one');
        Observer.Expect('close-log', 'OnQueryClosePage(OK);OnClosePage');
        Observer.Verify();
    end;

    [Test]
    procedure Shown_ActivateTrue_AfterDatabaseChange()
    var
        Pg: Page "LT P82 Card";
        TP: TestPage "LT P82 Card";
        Item: Record "LT P82 Item";
    begin
        Seed();
        Item.Get('V1');
        Pg.SetRecord(Item);
        TP.Trap();
        Pg.Run();
        Log.Reset();
        Rename('V1', 'Changed one');
        Step('activate-true', TryActivate(Pg, true));
        Observer.Observe('name', TP.NameCtl.Value());
        TP.Close();
        Observer.Expect('activate-true', 'Yes');
        Observer.Expect('activate-true-error', '');
        Observer.Expect('activate-true-log', '');
        Observer.Expect('name', 'Var one');
        Observer.Verify();
    end;

    [Test]
    procedure Shown_ActivateFalse_AfterDatabaseChange()
    var
        Pg: Page "LT P82 Card";
        TP: TestPage "LT P82 Card";
        Item: Record "LT P82 Item";
    begin
        Seed();
        Item.Get('V1');
        Pg.SetRecord(Item);
        TP.Trap();
        Pg.Run();
        Log.Reset();
        Rename('V1', 'Changed one');
        Step('activate-false', TryActivate(Pg, false));
        Observer.Observe('name', TP.NameCtl.Value());
        TP.Close();
        Observer.Expect('activate-false', 'Yes');
        Observer.Expect('activate-false-error', '');
        Observer.Expect('activate-false-log', '');
        Observer.Expect('name', 'Var one');
        Observer.Verify();
    end;
}
