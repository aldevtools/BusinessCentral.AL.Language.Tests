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

codeunit 97690 "LT PNS Events"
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
    procedure NoSourceCard_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;Card.page.OnAfterGetCurrRecord;Card.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKCard(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'Card.page.OnQueryClosePage;Card.OnQueryClosePageEvent;Card.page.OnClosePage;Card.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCard_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelCard(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewList(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'List.page.OnOpenPage;List.OnOpenPageEvent;List.page.OnAfterGetCurrRecord;List.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewList(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKList(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'List.page.OnQueryClosePage;List.OnQueryClosePageEvent;List.page.OnClosePage;List.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewList(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelList(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewWorksheet(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'Worksheet.page.OnOpenPage;Worksheet.OnOpenPageEvent;Worksheet.page.OnAfterGetCurrRecord;Worksheet.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewWorksheet(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKWorksheet(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'Worksheet.page.OnQueryClosePage;Worksheet.OnQueryClosePageEvent;Worksheet.page.OnClosePage;Worksheet.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewWorksheet(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelWorksheet(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPlus_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPlus";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewListPlus(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'ListPlus.page.OnOpenPage;ListPlus.OnOpenPageEvent;ListPlus.page.OnAfterGetCurrRecord;ListPlus.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'ListPlus.page.OnQueryClosePage;ListPlus.OnQueryClosePageEvent;ListPlus.page.OnClosePage;ListPlus.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPlus_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPlus";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewListPlus(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKListPlus(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'ListPlus.page.OnQueryClosePage;ListPlus.OnQueryClosePageEvent;ListPlus.page.OnClosePage;ListPlus.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPlus_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPlus";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewListPlus(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelListPlus(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewStdDialog(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'StdDialog.page.OnOpenPage;StdDialog.OnOpenPageEvent;StdDialog.page.OnAfterGetCurrRecord;StdDialog.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewStdDialog(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKStdDialog(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewStdDialog(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelStdDialog(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after Cancel', 'StdDialog.page.OnQueryClosePage;StdDialog.OnQueryClosePageEvent;StdDialog.page.OnClosePage;StdDialog.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceNavPage_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewNavPage(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'NavPage.page.OnOpenPage;NavPage.OnOpenPageEvent;NavPage.page.OnAfterGetCurrRecord;NavPage.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceNavPage_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewNavPage(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKNavPage(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'NavPage.page.OnQueryClosePage;NavPage.OnQueryClosePageEvent;NavPage.page.OnClosePage;NavPage.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceNavPage_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewNavPage(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelNavPage(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCardPart_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS CardPart";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCardPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;CardPart.page.OnAfterGetCurrRecord;CardPart.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCardPart_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS CardPart";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCardPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKCardPart(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceCardPart_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS CardPart";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewCardPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelCardPart(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPart_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPart";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewListPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'ListPart.page.OnOpenPage;ListPart.OnOpenPageEvent;ListPart.page.OnAfterGetCurrRecord;ListPart.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'ListPart.page.OnQueryClosePage;ListPart.OnQueryClosePageEvent;ListPart.page.OnClosePage;ListPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPart_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPart";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewListPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKListPart(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'Yes');
        Observer.Expect('log after OK', 'ListPart.page.OnQueryClosePage;ListPart.OnQueryClosePageEvent;ListPart.page.OnClosePage;ListPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPart_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPart";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewListPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelListPart(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceRoleCenter_OpenView_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewRoleCenter(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('log after open', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;Cue.page.OnOpenPage;Cue.OnOpenPageEvent 0;');
        Observer.Expect('log after close', 'CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;Cue.OnClosePageEvent 0;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceRoleCenter_OpenView_ThenOKAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewRoleCenter(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActOKRoleCenter(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after OK', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = OK is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after OK', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceRoleCenter_OpenView_ThenCancelAction_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
        Opened: Boolean;
        Acted: Boolean;
    begin
        Initialize();
        Opened := TryOpenViewRoleCenter(Pg);
        Observer.Observe('open ok', Format(Opened));
        if Opened then begin
            Log.Reset();
            Acted := TryActCancelRoleCenter(Pg);
            Observer.Observe('action ok', Format(Acted));
            if not Acted then
                Observer.ObserveError('action error');
            Observer.Observe('log after Cancel', Log.Dump());
            if not Acted then
                Pg.Close();
        end;
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('action ok', 'No');
        Observer.Expect('action error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('action error|code', 'TestActionNotFound');
        Observer.Expect('log after Cancel', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceHostCard_OpenView_PartsAndHostLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS HostCard";
    begin
        Initialize();
        Pg.OpenView();
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('log after open', 'Host.page.OnOpenPage;Host.OnOpenPageEvent;CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;ListPart.page.OnOpenPage;ListPart.OnOpenPageEvent;Host.page.OnAfterGetCurrRecord;Host.OnAfterGetCurrRecordEvent;CardPart.page.OnAfterGetCurrRecord;CardPart.OnAfterGetCurrRecordEvent;ListPart.page.OnAfterGetCurrRecord;ListPart.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'ListPart.page.OnQueryClosePage;ListPart.OnQueryClosePageEvent;CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;Host.OnQueryClosePageEvent;ListPart.page.OnClosePage;ListPart.OnClosePageEvent;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;Host.page.OnClosePage;Host.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceRoleCenterCue_OpenView_RowExists_ReadCue()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
        Row: Record "LT PNS Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Pg.OpenView();
        Observer.Observe('cue value', Pg.CueP.CueId.Value());
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('cue value', '0');
        Observer.Expect('log after open', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;Cue.page.OnOpenPage;Cue.OnOpenPageEvent 0;');
        Observer.Expect('log after close', 'CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;Cue.OnClosePageEvent 0;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceRoleCenterCue_OpenView_NoRow_ReadCue()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
    begin
        Initialize();
        Pg.OpenView();
        Observer.Observe('cue value', Pg.CueP.CueId.Value());
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('cue value', '0');
        Observer.Expect('log after open', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;Cue.page.OnOpenPage;Cue.OnOpenPageEvent 0;');
        Observer.Expect('log after close', 'CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;Cue.OnClosePageEvent 0;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceRoleCenterCue_OpenView_FindFirstInCueOpenPage_ReadCue()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
        Row: Record "LT PNS Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.SetMode('CueFindFirst');
        Pg.OpenView();
        Observer.Observe('cue value', Pg.CueP.CueId.Value());
        Observer.Observe('log after open', Log.Dump());
        Observer.Expect('cue value', '0');
        Observer.Expect('log after open', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;Cue.page.OnOpenPage;Cue.OnOpenPageEvent 7;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceExtBase_OpenView_PageExtensionTriggersAndSubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ExtBase";
    begin
        Initialize();
        Pg.OpenView();
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('log after open', 'ExtBase.page.OnOpenPage;ExtBase.ext.OnOpenPage;ExtBase.OnOpenPageEvent;ExtBase.page.OnAfterGetCurrRecord;ExtBase.ext.OnAfterGetCurrRecord;ExtBase.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'ExtBase.OnQueryClosePageEvent;ExtBase.page.OnClosePage;ExtBase.ext.OnClosePage;ExtBase.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceArgsCard_OpenView_SubscribersWithOtherParameters()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ArgsCard";
    begin
        Initialize();
        Pg.OpenView();
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('log after open', '');
        Observer.Expect('log after close', 'ArgsCard.page.OnQueryClosePage;CardArgs.OnQueryClosePageEvent Yes;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenViewCard(var P: TestPage "LT PNS Card")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewList(var P: TestPage "LT PNS List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewCardPart(var P: TestPage "LT PNS CardPart")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewListPart(var P: TestPage "LT PNS ListPart")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenViewRoleCenter(var P: TestPage "LT PNS RoleCenter")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenNewRoleCenter(var P: TestPage "LT PNS RoleCenter")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryActOKCard(var P: TestPage "LT PNS Card")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelCard(var P: TestPage "LT PNS Card")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryActOKList(var P: TestPage "LT PNS List")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelList(var P: TestPage "LT PNS List")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryActOKWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryActOKListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryActOKStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryActOKNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryActOKCardPart(var P: TestPage "LT PNS CardPart")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelCardPart(var P: TestPage "LT PNS CardPart")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCardPart(var P: TestPage "LT PNS CardPart")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActOKListPart(var P: TestPage "LT PNS ListPart")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelListPart(var P: TestPage "LT PNS ListPart")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseListPart(var P: TestPage "LT PNS ListPart")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryActOKRoleCenter(var P: TestPage "LT PNS RoleCenter")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryActCancelRoleCenter(var P: TestPage "LT PNS RoleCenter")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunRoleCenter()
    begin
        Page.Run(Page::"LT PNS RoleCenter");
    end;

    [TryFunction]
    local procedure TryRunModalRoleCenter(var Act: Action)
    begin
        Act := Page.RunModal(Page::"LT PNS RoleCenter");
    end;

    [TryFunction]
    local procedure TryCloseRoleCenter(var P: TestPage "LT PNS RoleCenter")
    begin
        P.Close();
    end;
}
