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

codeunit 56294 "LT PNS Events OpenNew"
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
    procedure NoSourceCard_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'Sorry, the current permissions prevented the action. (Page 97610 LT PNS Card Insert: AL Language Coverage Tests)');
        Observer.Expect('open error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after open', 'Card.page.OnOpenPage;Card.OnOpenPageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewList(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'Sorry, the current permissions prevented the action. (Page 97611 LT PNS List Insert: AL Language Coverage Tests)');
        Observer.Expect('open error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after open', 'List.page.OnOpenPage;List.OnOpenPageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewWorksheet(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'The view mode ''Create'' is not supported by the page ID ''97612''.');
        Observer.Expect('open error|code', 'NotSupportedPageViewMode');
        Observer.Expect('log after open', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPlus_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPlus";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewListPlus(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'Sorry, the current permissions prevented the action. (Page 97613 LT PNS ListPlus Insert: AL Language Coverage Tests)');
        Observer.Expect('open error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after open', 'ListPlus.page.OnOpenPage;ListPlus.OnOpenPageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceStdDialog_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewStdDialog(Pg);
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
    procedure NoSourceNavPage_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewNavPage(Pg);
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
    procedure NoSourceCardPart_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS CardPart";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewCardPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'Sorry, the current permissions prevented the action. (Page 97616 LT PNS CardPart Insert: AL Language Coverage Tests)');
        Observer.Expect('open error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after open', 'CardPart.page.OnOpenPage;CardPart.OnOpenPageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceListPart_OpenNew_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPart";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewListPart(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        if Opened then begin
            Log.Reset();
            Pg.Close();
            Observer.Observe('log after close', Log.Dump());
        end;
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'Sorry, the current permissions prevented the action. (Page 97617 LT PNS ListPart Insert: AL Language Coverage Tests)');
        Observer.Expect('open error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after open', 'ListPart.page.OnOpenPage;ListPart.OnOpenPageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceArgsCard_OpenNew_SubscribersWithOtherParameters()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ArgsCard";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenNewArgsCard(Pg);
        Observer.Observe('open ok', Format(Opened));
        if not Opened then
            Observer.ObserveError('open error');
        Observer.Observe('log after open', Log.Dump());
        Observer.Expect('open ok', 'No');
        Observer.Expect('open error|text', 'Sorry, the current permissions prevented the action. (Page 97623 LT PNS ArgsCard Insert: AL Language Coverage Tests)');
        Observer.Expect('open error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after open', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenNewCard(var P: TestPage "LT PNS Card")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewList(var P: TestPage "LT PNS List")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewListPlus(var P: TestPage "LT PNS ListPlus")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewStdDialog(var P: TestPage "LT PNS StdDialog")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewNavPage(var P: TestPage "LT PNS NavPage")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewCardPart(var P: TestPage "LT PNS CardPart")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewListPart(var P: TestPage "LT PNS ListPart")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryOpenNewArgsCard(var P: TestPage "LT PNS ArgsCard")
    begin
        P.OpenNew();
    end;
}
