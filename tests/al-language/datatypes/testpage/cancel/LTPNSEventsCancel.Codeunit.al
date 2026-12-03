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

codeunit 56297 "LT PNS Events Cancel"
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
    [HandlerFunctions('HandleCard')]
    procedure NoSourceCard_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalCard(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log after run', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;handler Card;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure NoSourceList_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalList(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log after run', 'List.page.OnOpenPage;List.OnOpenPageEvent;List.page.OnAfterGetCurrRecord;List.OnAfterGetCurrRecordEvent;handler List;List.page.OnAfterGetCurrRecord;List.OnAfterGetCurrRecordEvent;List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleWorksheet')]
    procedure NoSourceWorksheet_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalWorksheet(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log after run', 'Worksheet.page.OnOpenPage;Worksheet.OnOpenPageEvent;Worksheet.page.OnAfterGetCurrRecord;Worksheet.OnAfterGetCurrRecordEvent;handler Worksheet;Worksheet.page.OnAfterGetCurrRecord;Worksheet.OnAfterGetCurrRecordEvent;Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleListPlus')]
    procedure NoSourceListPlus_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalListPlus(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log after run', 'ListPlus.page.OnOpenPage;ListPlus.OnOpenPageEvent;ListPlus.page.OnAfterGetCurrRecord;ListPlus.OnAfterGetCurrRecordEvent;handler ListPlus;ListPlus.page.OnAfterGetCurrRecord;ListPlus.OnAfterGetCurrRecordEvent;ListPlus.page.OnQueryClosePage;ListPlus.OnQueryClosePageEvent;ListPlus.page.OnClosePage;ListPlus.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleStdDialog')]
    procedure NoSourceStdDialog_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalStdDialog(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log after run', 'StdDialog.page.OnOpenPage;StdDialog.OnOpenPageEvent;StdDialog.page.OnAfterGetCurrRecord;StdDialog.OnAfterGetCurrRecordEvent;handler StdDialog;StdDialog.page.OnAfterGetCurrRecord;StdDialog.OnAfterGetCurrRecordEvent;StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleNavPage')]
    procedure NoSourceNavPage_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalNavPage(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'No');
        Observer.Expect('run error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('run error|code', 'TestActionNotFound');
        Observer.Expect('action', 'None');
        Observer.Expect('log after run', 'NavPage.page.OnOpenPage;NavPage.OnOpenPageEvent;NavPage.page.OnAfterGetCurrRecord;NavPage.OnAfterGetCurrRecordEvent;handler NavPage;NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCardPart')]
    procedure NoSourceCardPart_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalCardPart(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'No');
        Observer.Expect('run error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('run error|code', 'TestActionNotFound');
        Observer.Expect('action', 'None');
        Observer.Expect('log after run', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;CardPart.page.OnAfterGetCurrRecord;CardPart.OnAfterGetCurrRecordEvent;handler CardPart;CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleListPart')]
    procedure NoSourceListPart_RunModal_Cancel_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('Cancel');
        Ran := TryRunModalListPart(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'No');
        Observer.Expect('run error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('run error|code', 'TestActionNotFound');
        Observer.Expect('action', 'None');
        Observer.Expect('log after run', 'ListPart.page.OnOpenPage;ListPart.OnOpenPageEvent;ListPart.page.OnAfterGetCurrRecord;ListPart.OnAfterGetCurrRecordEvent;handler ListPart;ListPart.page.OnQueryClosePage;ListPart.OnQueryClosePageEvent;ListPart.page.OnClosePage;ListPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleCard(var P: TestPage "LT PNS Card")
    begin
        Log.Add('handler Card');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleList(var P: TestPage "LT PNS List")
    begin
        Log.Add('handler List');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        Log.Add('handler Worksheet');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        Log.Add('handler ListPlus');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        Log.Add('handler StdDialog');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleNavPage(var P: TestPage "LT PNS NavPage")
    begin
        Log.Add('handler NavPage');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCardPart(var P: TestPage "LT PNS CardPart")
    begin
        Log.Add('handler CardPart');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleListPart(var P: TestPage "LT PNS ListPart")
    begin
        Log.Add('handler ListPart');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModalCard(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS Card");
    end;

    [TryFunction]
    local procedure TryRunModalList(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS List");
    end;

    [TryFunction]
    local procedure TryRunModalWorksheet(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS Worksheet");
    end;

    [TryFunction]
    local procedure TryRunModalListPlus(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS ListPlus");
    end;

    [TryFunction]
    local procedure TryRunModalStdDialog(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS StdDialog");
    end;

    [TryFunction]
    local procedure TryRunModalNavPage(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS NavPage");
    end;

    [TryFunction]
    local procedure TryRunModalCardPart(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS CardPart");
    end;

    [TryFunction]
    local procedure TryRunModalListPart(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS ListPart");
    end;
}
