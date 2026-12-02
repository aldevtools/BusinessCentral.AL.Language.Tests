// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); NoSourcePageFixtures.al (pages 97610-97625 without SourceTable, subscribers 97630-97650, log 97600)
// Probe: written against a BC service tier (al-runner issue 7430); every literal asserted below is what that tier produced.
// local object: the test codeunit only; its page and subscriber objects are in NoSourcePageFixtures.al.
// Facts: the nine page trigger events (OnOpenPageEvent, OnClosePageEvent, OnQueryClosePageEvent, OnAfterGetRecordEvent, OnAfterGetCurrRecordEvent,
//   OnNewRecordEvent, OnInsertRecordEvent, OnModifyRecordEvent, OnDeleteRecordEvent) on pages WITHOUT a SourceTable, for every page type: which
//   fire, in which order against the page's own triggers, on OpenView, OpenEdit, OpenNew, Trap plus Page.Run and Page.RunModal (OK and Cancel);
//   a subscriber that raises; CurrPage.Update and CurrPage.Close in triggers and actions; manual binding; a page extension; parts of a host
//   page; a Role Center with a cue part that has a SourceTable. Existing pins: testpage/P146PageExprSetValue.al QG_NoSource_* (a card without
//   a source table), events/platform-triggers/PageTriggerEventRows.al (with a source table).
// Result (BC 29, Windows service tier, then the corpus CI legs):
//   - Every page type without SourceTable opens with OpenView, OpenEdit, Trap plus Page.Run and RunModal. Only these events fire, in this order:
//     page trigger, then its event: OnOpenPage, OnOpenPageEvent, OnAfterGetCurrRecord, OnAfterGetCurrRecordEvent on open; on close OnQueryClosePage,
//     OnQueryClosePageEvent, OnClosePage, OnClosePageEvent. OnAfterGetRecordEvent, OnNewRecordEvent, OnInsertRecordEvent, OnModifyRecordEvent and
//     OnDeleteRecordEvent never fire (no record), not even for TestPage.New, which fails (DB:ClientInsertDenied).
//   - OpenNew: Card, List, ListPlus, CardPart, ListPart fail with DB:ClientInsertDenied after OnOpenPage and OnOpenPageEvent; Worksheet fails with
//     NotSupportedPageViewMode; StandardDialog and NavigatePage open as with OpenView.
//   - A subscriber with a Rec or xRec parameter does not compile (AL0441, must-not-compile case 3132); a Role Center cannot have triggers (AL0378, case 3133).
//   - In a part host, the host's triggers and events come first, then each part's; on close the parts close first, the host last. A Role Center
//     logs its parts the same way; its cue part with a SourceTable reads 0 through the TestPage even after the cue part found a record.
//   - Not covered because BC raises an unhandled CLR exception (NullReferenceException) that no AL statement can catch: OpenNew and Trap plus Page.Run
//     of a Role Center; RunModal of a Role Center returns without calling a page handler.
// BC versions: 27 to 29 (CI matrix)

codeunit 56295 "LT PNS Events Close"
{
    Subtype = Test;

    var
        Log: Codeunit "LT PNS Log";

    local procedure Initialize()
    var
        Row: Record "LT PNS Row";
    begin
        Row.DeleteAll();
        Log.ClearAll();
    end;

    [Test]
    procedure NoSourceCard_Action_CloseSelf_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Acted: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCloseSelfCard(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after action', Log.Dump());
            Log.Reset();
            Closed := TryCloseCard(Pg);
            Observer.Observe('close ok', Format(Closed));
            if not Closed then
                Observer.ObserveError('close error');
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after action', 'Card.action.CloseSelf;Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;Card.action.CloseSelf done;');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close error|text', 'The TestPage is not open.');
        Observer.Expect('close error|code', 'TestPageNotOpened');
        Observer.Expect('log after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_Action_CloseSelf_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
        Acted: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditList(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCloseSelfList(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after action', Log.Dump());
            Log.Reset();
            Closed := TryCloseList(Pg);
            Observer.Observe('close ok', Format(Closed));
            if not Closed then
                Observer.ObserveError('close error');
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after action', 'List.action.CloseSelf;List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;List.action.CloseSelf done;');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close error|text', 'The TestPage is not open.');
        Observer.Expect('close error|code', 'TestPageNotOpened');
        Observer.Expect('log after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_Action_CloseSelf_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
        Acted: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditWorksheet(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCloseSelfWorksheet(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after action', Log.Dump());
            Log.Reset();
            Closed := TryCloseWorksheet(Pg);
            Observer.Observe('close ok', Format(Closed));
            if not Closed then
                Observer.ObserveError('close error');
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after action', 'Worksheet.action.CloseSelf;Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;Worksheet.action.CloseSelf done;');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close error|text', 'The TestPage is not open.');
        Observer.Expect('close error|code', 'TestPageNotOpened');
        Observer.Expect('log after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPlus_Action_CloseSelf_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPlus";
        Opened: Boolean;
        Acted: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditListPlus(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCloseSelfListPlus(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after action', Log.Dump());
            Log.Reset();
            Closed := TryCloseListPlus(Pg);
            Observer.Observe('close ok', Format(Closed));
            if not Closed then
                Observer.ObserveError('close error');
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after action', 'ListPlus.action.CloseSelf;ListPlus.page.OnQueryClosePage;ListPlus.OnQueryClosePageEvent;ListPlus.page.OnClosePage;ListPlus.OnClosePageEvent;ListPlus.action.CloseSelf done;');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close error|text', 'The TestPage is not open.');
        Observer.Expect('close error|code', 'TestPageNotOpened');
        Observer.Expect('log after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_Action_CloseSelf_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
        Acted: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditStdDialog(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCloseSelfStdDialog(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after action', Log.Dump());
            Log.Reset();
            Closed := TryCloseStdDialog(Pg);
            Observer.Observe('close ok', Format(Closed));
            if not Closed then
                Observer.ObserveError('close error');
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after action', '');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceNavPage_Action_CloseSelf_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
        Acted: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditNavPage(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCloseSelfNavPage(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after action', Log.Dump());
            Log.Reset();
            Closed := TryCloseNavPage(Pg);
            Observer.Observe('close ok', Format(Closed));
            if not Closed then
                Observer.ObserveError('close error');
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after action', 'NavPage.action.CloseSelf;NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;NavPage.action.CloseSelf done;');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close error|text', 'The TestPage is not open.');
        Observer.Expect('close error|code', 'TestPageNotOpened');
        Observer.Expect('log after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_CurrPage_CloseInOpen_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Log.SetMode('CloseInOpen');
        Opened := TryOpenEditCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Closed := TryCloseCard(Pg);
        Observer.Observe('close ok', Format(Closed));
        if not Closed then
            Observer.ObserveError('close error');
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_CurrPage_CloseInAgcr_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Log.SetMode('CloseInAgcr');
        Opened := TryOpenEditCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Closed := TryCloseCard(Pg);
        Observer.Observe('close ok', Format(Closed));
        if not Closed then
            Observer.ObserveError('close error');
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;Card.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close error|text', 'The TestPage is not open.');
        Observer.Expect('close error|code', 'TestPageNotOpened');
        Observer.Expect('log after close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceArgsCard_Close_AllowCloseFalse_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ArgsCard";
        Closed: Boolean;
    begin
        Initialize();
        Pg.OpenView();
        Log.SetMode('DenyClose');
        Log.Reset();
        Closed := TryCloseArgsCard(Pg);
        Observer.Observe('close ok', Format(Closed));
        if not Closed then
            Observer.ObserveError('close error');
        Observer.Observe('log after close', Log.Dump());
        Log.SetMode('');
        Log.Reset();
        Closed := TryCloseArgsCard(Pg);
        Observer.Observe('second close ok', Format(Closed));
        if not Closed then
            Observer.ObserveError('second close error');
        Observer.Observe('log after second close', Log.Dump());
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'ArgsCard.page.OnQueryClosePage;CardArgs.OnQueryClosePageEvent Yes;');
        Observer.Expect('second close ok', 'No');
        Observer.Expect('second close error|text', 'The TestPage is not open.');
        Observer.Expect('second close error|code', 'TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenEditCard(var P: TestPage "LT PNS Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditList(var P: TestPage "LT PNS List")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryActCloseSelfCard(var P: TestPage "LT PNS Card")
    begin
        P.CloseSelf.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "LT PNS Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActCloseSelfList(var P: TestPage "LT PNS List")
    begin
        P.CloseSelf.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT PNS List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActCloseSelfWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.CloseSelf.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActCloseSelfListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.CloseSelf.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActCloseSelfStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.CloseSelf.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActCloseSelfNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.CloseSelf.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseArgsCard(var P: TestPage "LT PNS ArgsCard")
    begin
        P.Close();
    end;
}
