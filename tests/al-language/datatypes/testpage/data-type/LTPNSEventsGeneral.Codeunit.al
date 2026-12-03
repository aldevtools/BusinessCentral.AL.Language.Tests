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

codeunit 56292 "LT PNS Events General"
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
    procedure NoSourceCard_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalCard(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after run', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;handler Card;Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure NoSourceList_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalList(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after run', 'List.page.OnOpenPage;List.OnOpenPageEvent;List.page.OnAfterGetCurrRecord;List.OnAfterGetCurrRecordEvent;handler List;List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleWorksheet')]
    procedure NoSourceWorksheet_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalWorksheet(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after run', 'Worksheet.page.OnOpenPage;Worksheet.OnOpenPageEvent;Worksheet.page.OnAfterGetCurrRecord;Worksheet.OnAfterGetCurrRecordEvent;handler Worksheet;Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleStdDialog')]
    procedure NoSourceStdDialog_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalStdDialog(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after run', 'StdDialog.page.OnOpenPage;StdDialog.OnOpenPageEvent;StdDialog.page.OnAfterGetCurrRecord;StdDialog.OnAfterGetCurrRecordEvent;handler StdDialog;StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleNavPage')]
    procedure NoSourceNavPage_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalNavPage(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'OK');
        Observer.Expect('log after run', 'NavPage.page.OnOpenPage;NavPage.OnOpenPageEvent;NavPage.page.OnAfterGetCurrRecord;NavPage.OnAfterGetCurrRecordEvent;handler NavPage;NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCardPart')]
    procedure NoSourceCardPart_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalCardPart(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'OK');
        Observer.Expect('log after run', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;CardPart.page.OnAfterGetCurrRecord;CardPart.OnAfterGetCurrRecordEvent;handler CardPart;CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleListPart')]
    procedure NoSourceListPart_RunModal_OK_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Ran: Boolean;
    begin
        Initialize();
        Log.SetMode('OK');
        Ran := TryRunModalListPart(Act);
        Observer.Observe('run ok', Format(Ran));
        if not Ran then
            Observer.ObserveError('run error');
        Observer.Observe('action', Format(Act));
        Observer.Observe('log after run', Log.Dump());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('action', 'OK');
        Observer.Expect('log after run', 'ListPart.page.OnOpenPage;ListPart.OnOpenPageEvent;ListPart.page.OnAfterGetCurrRecord;ListPart.OnAfterGetCurrRecordEvent;handler ListPart;ListPart.page.OnQueryClosePage;ListPart.OnQueryClosePageEvent;ListPart.page.OnClosePage;ListPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_Action_UpdateTrue_EventLog()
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
            Acted := TryActUpdateTrueCard(Pg);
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
        Observer.Expect('log after action', 'Card.action.UpdateTrue;Card.action.UpdateTrue done;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_Action_UpdateFalse_EventLog()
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
            Acted := TryActUpdateFalseCard(Pg);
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
        Observer.Expect('log after action', 'Card.action.UpdateFalse;Card.action.UpdateFalse done;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_Action_UpdateTrue_EventLog()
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
            Acted := TryActUpdateTrueList(Pg);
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
        Observer.Expect('log after action', 'List.action.UpdateTrue;List.action.UpdateTrue done;List.page.OnAfterGetCurrRecord;List.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_Action_UpdateFalse_EventLog()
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
            Acted := TryActUpdateFalseList(Pg);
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
        Observer.Expect('log after action', 'List.action.UpdateFalse;List.action.UpdateFalse done;List.page.OnAfterGetCurrRecord;List.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_Action_UpdateTrue_EventLog()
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
            Acted := TryActUpdateTrueWorksheet(Pg);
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
        Observer.Expect('log after action', 'Worksheet.action.UpdateTrue;Worksheet.action.UpdateTrue done;Worksheet.page.OnAfterGetCurrRecord;Worksheet.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_Action_UpdateFalse_EventLog()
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
            Acted := TryActUpdateFalseWorksheet(Pg);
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
        Observer.Expect('log after action', 'Worksheet.action.UpdateFalse;Worksheet.action.UpdateFalse done;Worksheet.page.OnAfterGetCurrRecord;Worksheet.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_Action_UpdateTrue_EventLog()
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
            Acted := TryActUpdateTrueStdDialog(Pg);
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
    procedure NoSourceStdDialog_Action_UpdateFalse_EventLog()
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
            Acted := TryActUpdateFalseStdDialog(Pg);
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
    procedure NoSourceNavPage_Action_UpdateTrue_EventLog()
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
            Acted := TryActUpdateTrueNavPage(Pg);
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
        Observer.Expect('log after action', 'NavPage.action.UpdateTrue;NavPage.action.UpdateTrue done;NavPage.page.OnAfterGetCurrRecord;NavPage.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceNavPage_Action_UpdateFalse_EventLog()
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
            Acted := TryActUpdateFalseNavPage(Pg);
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
        Observer.Expect('log after action', 'NavPage.action.UpdateFalse;NavPage.action.UpdateFalse done;NavPage.page.OnAfterGetCurrRecord;NavPage.OnAfterGetCurrRecordEvent;');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('log after close', 'NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_SetValue_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Pg.TxtF.SetValue('typed');
            Observer.Observe('log after setvalue', Log.Dump());
            Observer.Observe('value', Pg.TxtF.Value());
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after setvalue', 'Card.field.OnValidate;');
        Observer.Expect('value', 'typed');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_SetValue_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditList(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Pg.TxtF.SetValue('typed');
            Observer.Observe('log after setvalue', Log.Dump());
            Observer.Observe('value', Pg.TxtF.Value());
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after setvalue', 'List.field.OnValidate;');
        Observer.Expect('value', 'typed');
        Observer.Expect('log after close', 'List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_SetValue_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditWorksheet(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Pg.TxtF.SetValue('typed');
            Observer.Observe('log after setvalue', Log.Dump());
            Observer.Observe('value', Pg.TxtF.Value());
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after setvalue', 'Worksheet.field.OnValidate;');
        Observer.Expect('value', 'typed');
        Observer.Expect('log after close', 'Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_SetValue_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditStdDialog(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Pg.TxtF.SetValue('typed');
            Observer.Observe('log after setvalue', Log.Dump());
            Observer.Observe('value', Pg.TxtF.Value());
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after setvalue', 'StdDialog.field.OnValidate;');
        Observer.Expect('value', 'typed');
        Observer.Expect('log after close', 'StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceNavPage_SetValue_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditNavPage(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Pg.TxtF.SetValue('typed');
            Observer.Observe('log after setvalue', Log.Dump());
            Observer.Observe('value', Pg.TxtF.Value());
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after setvalue', 'NavPage.field.OnValidate;');
        Observer.Expect('value', 'typed');
        Observer.Expect('log after close', 'NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_CurrPage_UpdateTrueInOpen_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Log.SetMode('UpdateTrueInOpen');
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
    procedure NoSourceCard_CurrPage_UpdateFalseInOpen_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Closed: Boolean;
    begin
        Initialize();
        Log.SetMode('UpdateFalseInOpen');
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
    procedure NoSourceCard_ManualBinding_BoundBeforeOpen_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Manual: Codeunit "LT PNS Subs Manual";
        Opened: Boolean;
    begin
        Initialize();
        BindSubscription(Manual);
        Opened := TryOpenEditCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        UnbindSubscription(Manual);
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;CardManual.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;CardManual.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;CardManual.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;CardManual.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_ManualBinding_BoundAfterOpen_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Manual: Codeunit "LT PNS Subs Manual";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            BindSubscription(Manual);
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
            UnbindSubscription(Manual);
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;CardManual.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;CardManual.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_ManualBinding_NotBound_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Manual: Codeunit "LT PNS Subs Manual";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCard(Pg);
        Observer.Observe('manual subscriber instance exists', Format(Opened));
        Observer.Observe('log after open', Log.Dump());
        if Opened then
            Pg.Close();
        Observer.Expect('manual subscriber instance exists', 'Yes');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;');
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
    local procedure TryOpenViewCard(var P: TestPage "LT PNS Card")
    begin
        P.OpenView();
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
    local procedure TryActUpdateTrueCard(var P: TestPage "LT PNS Card")
    begin
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryActUpdateFalseCard(var P: TestPage "LT PNS Card")
    begin
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryRunModalCard(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS Card");
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "LT PNS Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActUpdateTrueList(var P: TestPage "LT PNS List")
    begin
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryActUpdateFalseList(var P: TestPage "LT PNS List")
    begin
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryRunModalList(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS List");
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT PNS List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActUpdateTrueWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryActUpdateFalseWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryRunModalWorksheet(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS Worksheet");
    end;

    [TryFunction]
    local procedure TryCloseWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActUpdateTrueStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryActUpdateFalseStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryRunModalStdDialog(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS StdDialog");
    end;

    [TryFunction]
    local procedure TryCloseStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActUpdateTrueNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryActUpdateFalseNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryRunModalNavPage(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS NavPage");
    end;

    [TryFunction]
    local procedure TryCloseNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.Close();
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
