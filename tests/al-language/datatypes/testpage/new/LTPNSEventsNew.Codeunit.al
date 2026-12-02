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

codeunit 56299 "LT PNS Events New"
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
    procedure NoSourceCard_Navigate_New_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Moved: Boolean;
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Reset();
        Moved := TryNavNewCard(Pg);
        Observer.Observe('New ok', Format(Moved));
        if not Moved then
            Observer.ObserveError('New error');
        Observer.Observe('log after New', Log.Dump());
        Observer.Expect('New ok', 'No');
        Observer.Expect('New error|text', 'New method failed because Insert is not allowed. Page = LT PNS Card, Id = 97610.');
        Observer.Expect('New error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after New', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceList_Navigate_New_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Moved: Boolean;
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Reset();
        Moved := TryNavNewList(Pg);
        Observer.Observe('New ok', Format(Moved));
        if not Moved then
            Observer.ObserveError('New error');
        Observer.Observe('log after New', Log.Dump());
        Observer.Expect('New ok', 'No');
        Observer.Expect('New error|text', 'New method failed because Insert is not allowed. Page = LT PNS List, Id = 97611.');
        Observer.Expect('New error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after New', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceWorksheet_Navigate_New_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Moved: Boolean;
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Reset();
        Moved := TryNavNewWorksheet(Pg);
        Observer.Observe('New ok', Format(Moved));
        if not Moved then
            Observer.ObserveError('New error');
        Observer.Observe('log after New', Log.Dump());
        Observer.Expect('New ok', 'No');
        Observer.Expect('New error|text', 'New method failed because Insert is not allowed. Page = LT PNS Worksheet, Id = 97612.');
        Observer.Expect('New error|code', 'DB:ClientInsertDenied');
        Observer.Expect('log after New', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNavNewCard(var P: TestPage "LT PNS Card")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryNavNewList(var P: TestPage "LT PNS List")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryNavNewWorksheet(var P: TestPage "LT PNS Worksheet")
    begin
        P.New();
    end;
}
