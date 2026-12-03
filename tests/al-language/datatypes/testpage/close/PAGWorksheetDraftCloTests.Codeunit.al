// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

codeunit 51711 "PAG WorksheetDraftClo Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CloseStoresWorksheetRowWithoutReadingEmptyPart()
    var
        Header: Record "Draft Probe Header";
        Trace: Codeunit "Draft Probe Trace 51708";
        Worksheet: TestPage "Draft Probe Worksheet";
    begin
        Initialize();
        Header.DeleteAll();
        Worksheet.OpenEdit();
        Worksheet.Item.SetValue('ITEM');
        Worksheet.Quantity.SetValue(1);
        Trace.Reset();
        Worksheet.Close();
        if Trace.Read() <> '' then
            Error('Closing read the empty part: %1', Trace.Read());
        Header.Get('PLAN', 10000);
        Header.TestField(Item, 'ITEM');
        Header.TestField(Quantity, 1);
    end;

    local procedure Initialize()
    var
        ProbeTable1: Record "Draft Probe Header";
        ProbeTable2: Record "Draft Probe Detail 51707";
    begin
        ProbeTable2.DeleteAll();
        ProbeTable1.DeleteAll();
    end;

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

    [TryFunction]
    local procedure TryUpdateNoArg(var Pg: Page "LT P82 Card")
    begin
        Pg.Update();
    end;

    [TryFunction]
    local procedure TryUpdate(var Pg: Page "LT P82 Card"; Save: Boolean)
    begin
        Pg.Update(Save);
    end;

    [TryFunction]
    local procedure TryActivate(var Pg: Page "LT P82 Card"; Refresh: Boolean)
    begin
        Pg.Activate(Refresh);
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
    procedure AfterTestPageClose_UpdateTrue_ActivateTrue()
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
        TP.Close();
        Log.Reset();
        Step('update-true', TryUpdate(Pg, true));
        Step('update', TryUpdateNoArg(Pg));
        Step('activate-true', TryActivate(Pg, true));
        Observer.Expect('update-true', 'Yes');
        Observer.Expect('update-true-error', '');
        Observer.Expect('update-true-log', '');
        Observer.Expect('update', 'Yes');
        Observer.Expect('update-error', '');
        Observer.Expect('update-log', '');
        Observer.Expect('activate-true', 'Yes');
        Observer.Expect('activate-true-error', '');
        Observer.Expect('activate-true-log', '');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";
}
