// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-class
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 81850, pages 81851-81853 (UnopenedFixtures.al)
// Probe: corpus issue 673 item 1 (al-runtime-rs #292). Every literal asserted below is what BC 27.5, 28.5 and 29.0 produced in the corpus CI.
// Facts: CurrPage methods (Update(false/true), SaveRecord, Activate, Caption, Editable, SetSelectionFilter, Rec) run by a procedure of a Page variable that was never opened: ListPart with a temporary Integer source, List and Card with a table; called directly and through a TryFunction; with SetRecord/SetTableView before; RunModal of the same variable afterwards.
// BC versions: 27+

codeunit 81855 "LT BL Unopened CurrPage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerSeen: Text;

    local procedure Seed()
    var
        Row: Record "ALT Shape 01";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
    end;

    // The al-runtime-rs #292 repro: a ListPart with a temporary Integer source, the procedure called directly (no TryFunction).
    [Test]
    procedure Direct_Part_UpdateFalse()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT BL Unopened Part";
    begin
        Observer.Observe('log', P.Act('update-false'));
        Observer.Expect('log', 'start end');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Part_UpdateTrue()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT BL Unopened Part";
    begin
        Observer.Observe('log', P.Act('update-true'));
        Observer.Expect('log', 'start end');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_List_UpdateFalse_Twice()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT BL Unopened List";
    begin
        Seed();
        Observer.Observe('first', P.Act('update-false'));
        Observer.Observe('second', P.Act('update-true'));
        Observer.Expect('first', 'start end');
        Observer.Expect('second', 'start end');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecord_Then_Update_List()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 01";
        P: Page "LT BL Unopened List";
    begin
        Seed();
        Row.Get(2);
        P.SetRecord(Row);
        Observer.Observe('rec-before', P.Act('rec'));
        Observer.Observe('update-false', P.Act('update-false'));
        Observer.Observe('rec-after', P.Act('rec'));
        Observer.Expect('rec-before', 'start [2] [] end');
        Observer.Expect('update-false', 'start end');
        Observer.Expect('rec-after', 'start [2] [] end');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_Then_Update_Card()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 01";
        P: Page "LT BL Unopened Card";
    begin
        Seed();
        Row.SetRange(Id, 2);
        P.SetTableView(Row);
        Observer.Observe('rec-before', P.Act('rec'));
        Observer.Observe('update-true', P.Act('update-true'));
        Observer.Observe('rec-after', P.Act('rec'));
        Observer.Expect('rec-before', 'start [0] [Id: 2] end');
        Observer.Expect('update-true', 'start end');
        Observer.Expect('rec-after', 'start [0] [Id: 2] end');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ReadCardModal(var P: TestPage "LT BL Unopened Card")
    begin
        HandlerSeen := 'card id=' + P.KeyCtl.Value();
        P.Close();
    end;

    [ModalPageHandler]
    procedure ReadCardModalNoClose(var P: TestPage "LT BL Unopened Card")
    begin
        HandlerSeen := 'card id=' + P.KeyCtl.Value();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "LT BL Unopened Card"; var Result: Action)
    begin
        Result := P.RunModal();
    end;

    // The handler closes the TestPage itself.
    [Test]
    [HandlerFunctions('ReadCardModal')]
    procedure Update_Then_RunModal_Card_HandlerCloses()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 01";
        P: Page "LT BL Unopened Card";
    begin
        Seed();
        Row.Get(2);
        P.SetRecord(Row);
        Observer.Observe('update-false', P.Act('update-false'));
        HandlerSeen := '';
        asserterror P.RunModal();
        Observer.ObserveError('runmodal');
        Observer.Observe('handler', HandlerSeen);
        Observer.Observe('rec-after-close', P.Act('rec'));
        Observer.Expect('update-false', 'start end');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 81853 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('handler', 'card id=2');
        Observer.Expect('rec-after-close', 'start [0] [] end');
        Observer.Verify();
    end;

    // The handler only reads; the page closes when the handler returns.
    [Test]
    [HandlerFunctions('ReadCardModalNoClose')]
    procedure Update_Then_RunModal_Card_HandlerReads()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 01";
        P: Page "LT BL Unopened Card";
        Result: Action;
    begin
        Seed();
        Row.Get(2);
        P.SetRecord(Row);
        Observer.Observe('update-true', P.Act('update-true'));
        HandlerSeen := '';
        ClearLastError();
        if TryRunModal(P, Result) then
            Observer.Observe('runmodal', 'ok ' + Format(Result))
        else
            Observer.Observe('runmodal', 'error [' + GetLastErrorText() + '] [' + GetLastErrorCode() + ']');
        Observer.Observe('handler', HandlerSeen);
        Observer.Observe('rec-after-close', P.Act('rec'));
        Observer.Expect('update-true', 'start end');
        Observer.Expect('runmodal', 'ok OK');
        Observer.Expect('handler', 'card id=2');
        Observer.Expect('rec-after-close', 'start [2] [] end');
        Observer.Verify();
    end;
}
