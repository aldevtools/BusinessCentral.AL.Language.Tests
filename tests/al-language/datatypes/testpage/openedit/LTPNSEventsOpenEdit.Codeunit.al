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

codeunit 56293 "LT PNS Events OpenEdit"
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
    procedure NoSourceCard_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Card";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditCard(Pg);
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
    procedure NoSourceList_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS List";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditList(Pg);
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
    procedure NoSourceWorksheet_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS Worksheet";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditWorksheet(Pg);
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
    procedure NoSourceListPlus_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPlus";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditListPlus(Pg);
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
    procedure NoSourceStdDialog_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS StdDialog";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditStdDialog(Pg);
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
    procedure NoSourceNavPage_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS NavPage";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditNavPage(Pg);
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
    procedure NoSourceCardPart_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS CardPart";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditCardPart(Pg);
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
    procedure NoSourceListPart_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ListPart";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditListPart(Pg);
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
    procedure NoSourceRoleCenter_OpenEdit_EventLog()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS RoleCenter";
        Opened: Boolean;
    begin
        Initialize();
        Opened := TryOpenEditRoleCenter(Pg);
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
    procedure NoSourceHostCard_OpenEdit_PartSetValue_Log()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS HostCard";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Reset();
        Pg.CP.TxtF.SetValue('typed');
        Observer.Observe('log after part setvalue', Log.Dump());
        Observer.Observe('part value', Pg.CP.TxtF.Value());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('log after part setvalue', 'CardPart.field.OnValidate;');
        Observer.Expect('part value', 'typed');
        Observer.Expect('log after close', 'ListPart.page.OnQueryClosePage;ListPart.OnQueryClosePageEvent;CardPart.page.OnQueryClosePage;CardPart.OnQueryClosePageEvent;Host.OnQueryClosePageEvent;ListPart.page.OnClosePage;ListPart.OnClosePageEvent;CardPart.page.OnClosePage;CardPart.OnClosePageEvent;Host.page.OnClosePage;Host.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure NoSourceExtBase_OpenEdit_PageExtensionTriggersAndSubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT PNS ExtBase";
    begin
        Initialize();
        Pg.OpenEdit();
        Observer.Observe('log after open', Log.Dump());
        Log.Reset();
        Pg.Close();
        Observer.Observe('log after close', Log.Dump());
        Observer.Expect('log after open', 'ExtBase.page.OnOpenPage;ExtBase.ext.OnOpenPage;ExtBase.OnOpenPageEvent;ExtBase.page.OnAfterGetCurrRecord;ExtBase.ext.OnAfterGetCurrRecord;ExtBase.OnAfterGetCurrRecordEvent;');
        Observer.Expect('log after close', 'ExtBase.OnQueryClosePageEvent;ExtBase.page.OnClosePage;ExtBase.ext.OnClosePage;ExtBase.OnClosePageEvent;');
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
    local procedure TryOpenEditCardPart(var P: TestPage "LT PNS CardPart")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditListPart(var P: TestPage "LT PNS ListPart")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenEditRoleCenter(var P: TestPage "LT PNS RoleCenter")
    begin
        P.OpenEdit();
    end;
}
