// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000), "TP NSU Log" and "TP NSU Trig Mode" (NoSrcPartOwnUpdatePages.al);
//   pages 63351..63358 (NoSrcPartStaleTextPages.al)
//
// When a part WITHOUT a SourceTable shows a page global that a host row trigger set without the part's CurrPage.Update
// (al-runner issue 11165). NoSrcPartOwnUpdate.al measured the first move (GoToRecord on a Document, Next on a List): the part
// keeps the text of its last refresh. This probe observes what keeps or refreshes it: later moves and an action on a
// Document, Card, List, ListPlus and Worksheet host; on the Document also Next, Previous, Last, First, GoToKey, a GoToRecord
// onto the same row, a sibling part's Update, the host's own Update, a trapped Page.Run, a modal run, a host SetValue, the
// part field's Visible and Enabled and typed reads, with a ListPart beside the CardParts.
// Not measured: OpenNew and New(), OK().Invoke, a move under a filter, a ListPart with a repeater, the lagging part's own
// Update after the set, a part linked by SubPageLink, a host without a SourceTable, a host SetValue on the other host types.
// BC versions: 27, 28, 29 by CI

codeunit 63350 "TP NSS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP NSU Log";
        Observer: Codeunit "Probe Observer";
        ModalOpen: Text;
        ModalMoved: Text;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        Log.Reset();
    end;

    local procedure SeedRows()
    var
        Row: Record "ALT Universal";
        Number: Integer;
    begin
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row."Text Field" := 'Hello from R' + Format(Number);
            Row.Insert();
        end;
    end;

    [Test]
    procedure Doc_GoToTwice_Action_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryActionDoc(Host);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_GoToTwice_Action_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoToTwice_Action_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_View_Next_Previous_Last_First()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenView();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryNextDoc(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 next', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryPreviousDoc(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 previous', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryLastDoc(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 last', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryFirstDoc(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 first', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_View_Next_Previous_Last_First_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_View_Next_Previous_Last_First_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoToKey()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryGoToKeyDoc(Host, 2, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 gotokey2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryGoToKeyDoc(Host, 3, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 gotokey3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_GoToKey_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoToKey_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoToSameRow()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto1', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_GoToSameRow_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoToSameRow_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_AGR_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(2, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_AGR_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_AGR_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Card_GoToTwice_Action_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Card";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateCard(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToCard(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateCard(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToCard(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryActionCard(Host);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' log=' + Log.Take() + StateCard(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToCard(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' log=' + Log.Take() + StateCard(Host));
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Card_GoToTwice_Action_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Card_GoToTwice_Action_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Card_View_Next_Previous()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Card";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenView();
        Observer.Observe('open', 'log=' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryNextCard(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 next', Shown + ' log=' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryPreviousCard(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 previous', Shown + ' log=' + Log.Take() + StateCard(Host));
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Card_View_Next_Previous_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Card_View_Next_Previous_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_View_Next_Action_Next()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS List";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenView();
        Observer.Observe('open', 'log=' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryNextList(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 next', Shown + ' log=' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryActionList(Host);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 action', Shown + ' log=' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryNextList(Host, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 next', Shown + ' log=' + Log.Take() + StateList(Host));
        Observer.Observe('close ok', Format(TryCloseList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure List_View_Next_Action_Next_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_View_Next_Action_Next_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_GoToTwice_Action_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS List";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateList(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToList(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateList(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToList(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryActionList(Host);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' log=' + Log.Take() + StateList(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToList(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' log=' + Log.Take() + StateList(Host));
        Observer.Observe('close ok', Format(TryCloseList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure List_GoToTwice_Action_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_GoToTwice_Action_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure ListPlus_GoToTwice_Action_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS ListPlus";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateListPlus(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToListPlus(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateListPlus(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToListPlus(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateListPlus(Host));
        Found := false;
        Ok := TryActionListPlus(Host);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' log=' + Log.Take() + StateListPlus(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToListPlus(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' log=' + Log.Take() + StateListPlus(Host));
        Observer.Observe('close ok', Format(TryCloseListPlus(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlus_GoToTwice_Action_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure ListPlus_GoToTwice_Action_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Worksheet_GoToTwice_Action_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Worksheet";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateWks(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToWks(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateWks(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToWks(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateWks(Host));
        Found := false;
        Ok := TryActionWks(Host);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' log=' + Log.Take() + StateWks(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToWks(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' log=' + Log.Take() + StateWks(Host));
        Observer.Observe('close ok', Format(TryCloseWks(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_GoToTwice_Action_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Worksheet_GoToTwice_Action_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_OtherPartUpdates_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 5, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_OtherPartUpdates_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_OtherPartUpdates_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_HostUpdates_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 6, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_HostUpdates_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_HostUpdates_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_Trap_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.Trap();
        Row.Get(1);
        Observer.Observe('run', Format(TryRunDoc(Row)));
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_Trap_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_Trap_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('DocModalHandler')]
    procedure Doc_Modal_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Row.Get(1);
        ModalOpen := '';
        ModalMoved := '';
        Page.RunModal(Page::"TP NSS Doc", Row);
        Observer.Observe('open', ModalOpen);
        Observer.Observe('1 goto2', ModalMoved);
        Observer.Observe('after close log', Log.Take());
        Observer.Finish();
    end;

    [ModalPageHandler]
    procedure DocModalHandler(var Host: TestPage "TP NSS Doc")
    var
        Row: Record "ALT Universal";
        Found: Boolean;
        Ok: Boolean;
    begin
        ModalOpen := 'log=' + Log.Take() + StateDoc(Host);
        Row.Get(2);
        Ok := TryGoToDoc(Host, Row, Found);
        ModalMoved := 'ok=' + Format(Ok) + ' found=' + Format(Found) + ' log=' + Log.Take() + StateDoc(Host);
    end;

    [Test]
    procedure Doc_Modal_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_Modal_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoTo_HostSetValue_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Found := false;
        Host.Note.SetValue('typed');
        Observer.Observe('2 setnote', 'found=' + Format(Found) + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Found := Host.GoToRecord(Row);
        Observer.Observe('3 goto3', 'found=' + Format(Found) + ' log=' + Log.Take() + StateDoc(Host));
        Host.Close();
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_GoTo_HostSetValue_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoTo_HostSetValue_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoTo_Visible_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Shown := '';
        Ok := TryVisibleDoc(Host, Shown);
        Shown := 'ok=' + Format(Ok) + ' ' + Shown;
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 visible', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 goto3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_GoTo_Visible_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoTo_Visible_GoTo_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoTo_TypedReads_GoTo()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Host.OpenEdit();
        Observer.Observe('open', 'log=' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Shown := '';
        Ok := TryTypedDoc(Host, Shown);
        Shown := 'ok=' + Format(Ok) + ' ' + Shown;
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Shown += ' assertOld=' + Format(TryAssertOldDoc(Host));
        Observer.Observe('2 typed', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := 'ok=' + Format(Ok) + ' found=' + Format(Found);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 goto3', Shown + ' log=' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_GoTo_TypedReads_GoTo_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_GoTo_TypedReads_GoTo_More2()
    begin
        Observer.More();
    end;

    local procedure StateDoc(var Host: TestPage "TP NSS Doc"): Text
    var
        Result: Text;
        Shown: Text;
    begin
        Shown := '';
        if not TryRowDoc(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result := ' row=' + Shown;
        Shown := '';
        if not TryReadDocMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Msg=' + Shown;
        Shown := '';
        if not TryReadDocOtherPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Other=' + Shown;
        Shown := '';
        if not TryReadDocLinePart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Line=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadDocMsgPart(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + '|' + Host.MsgPart.NumText.Value() + '|' + Host.MsgPart.FlagText.Value() + '|' + Host.MsgPart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryReadDocOtherPart(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.OtherPart.MsgText.Value() + '|' + Host.OtherPart.NumText.Value() + '|' + Host.OtherPart.FlagText.Value() + '|' + Host.OtherPart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryReadDocLinePart(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.LinePart.MsgText.Value() + '|' + Host.LinePart.NumText.Value() + '|' + Host.LinePart.FlagText.Value() + '|' + Host.LinePart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryRowDoc(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryGoToDoc(var Host: TestPage "TP NSS Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryGoToKeyDoc(var Host: TestPage "TP NSS Doc"; EntryNo: Integer; var Found: Boolean)
    begin
        Found := Host.GoToKey(EntryNo);
    end;

    [TryFunction]
    local procedure TryNextDoc(var Host: TestPage "TP NSS Doc"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryPreviousDoc(var Host: TestPage "TP NSS Doc"; var Found: Boolean)
    begin
        Found := Host.Previous();
    end;

    [TryFunction]
    local procedure TryFirstDoc(var Host: TestPage "TP NSS Doc"; var Found: Boolean)
    begin
        Found := Host.First();
    end;

    [TryFunction]
    local procedure TryLastDoc(var Host: TestPage "TP NSS Doc"; var Found: Boolean)
    begin
        Found := Host.Last();
    end;

    [TryFunction]
    local procedure TryActionDoc(var Host: TestPage "TP NSS Doc")
    begin
        Host.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TryVisibleDoc(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Format(Host.MsgPart.MsgText.Visible()) + '|' + Format(Host.MsgPart.MsgText.Enabled());
    end;

    [TryFunction]
    local procedure TryTypedDoc(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Format(Host.MsgPart.NumText.AsInteger()) + '|' + Format(Host.MsgPart.FlagText.AsBoolean()) + '|' + Format(Host.MsgPart.AmtText.AsDecimal(), 0, 9);
    end;

    [TryFunction]
    local procedure TryAssertOldDoc(var Host: TestPage "TP NSS Doc")
    begin
        Host.MsgPart.MsgText.AssertEquals('Hello from R1');
    end;

    [TryFunction]
    local procedure TryCloseDoc(var Host: TestPage "TP NSS Doc")
    begin
        Host.Close();
    end;

    local procedure StateCard(var Host: TestPage "TP NSS Card"): Text
    var
        Result: Text;
        Shown: Text;
    begin
        Shown := '';
        if not TryRowCard(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result := ' row=' + Shown;
        Shown := '';
        if not TryReadCardMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Msg=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadCardMsgPart(var Host: TestPage "TP NSS Card"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + '|' + Host.MsgPart.NumText.Value() + '|' + Host.MsgPart.FlagText.Value() + '|' + Host.MsgPart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryRowCard(var Host: TestPage "TP NSS Card"; var Shown: Text)
    begin
        Shown := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryGoToCard(var Host: TestPage "TP NSS Card"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryNextCard(var Host: TestPage "TP NSS Card"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryPreviousCard(var Host: TestPage "TP NSS Card"; var Found: Boolean)
    begin
        Found := Host.Previous();
    end;

    [TryFunction]
    local procedure TryActionCard(var Host: TestPage "TP NSS Card")
    begin
        Host.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCard(var Host: TestPage "TP NSS Card")
    begin
        Host.Close();
    end;

    local procedure StateList(var Host: TestPage "TP NSS List"): Text
    var
        Result: Text;
        Shown: Text;
    begin
        Shown := '';
        if not TryRowList(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result := ' row=' + Shown;
        Shown := '';
        if not TryReadListMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Msg=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadListMsgPart(var Host: TestPage "TP NSS List"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + '|' + Host.MsgPart.NumText.Value() + '|' + Host.MsgPart.FlagText.Value() + '|' + Host.MsgPart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryRowList(var Host: TestPage "TP NSS List"; var Shown: Text)
    begin
        Shown := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryGoToList(var Host: TestPage "TP NSS List"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryNextList(var Host: TestPage "TP NSS List"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryActionList(var Host: TestPage "TP NSS List")
    begin
        Host.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseList(var Host: TestPage "TP NSS List")
    begin
        Host.Close();
    end;

    local procedure StateListPlus(var Host: TestPage "TP NSS ListPlus"): Text
    var
        Result: Text;
        Shown: Text;
    begin
        Shown := '';
        if not TryRowListPlus(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result := ' row=' + Shown;
        Shown := '';
        if not TryReadListPlusMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Msg=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadListPlusMsgPart(var Host: TestPage "TP NSS ListPlus"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + '|' + Host.MsgPart.NumText.Value() + '|' + Host.MsgPart.FlagText.Value() + '|' + Host.MsgPart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryRowListPlus(var Host: TestPage "TP NSS ListPlus"; var Shown: Text)
    begin
        Shown := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryGoToListPlus(var Host: TestPage "TP NSS ListPlus"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryActionListPlus(var Host: TestPage "TP NSS ListPlus")
    begin
        Host.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var Host: TestPage "TP NSS ListPlus")
    begin
        Host.Close();
    end;

    local procedure StateWks(var Host: TestPage "TP NSS Worksheet"): Text
    var
        Result: Text;
        Shown: Text;
    begin
        Shown := '';
        if not TryRowWks(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result := ' row=' + Shown;
        Shown := '';
        if not TryReadWksMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' Msg=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadWksMsgPart(var Host: TestPage "TP NSS Worksheet"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + '|' + Host.MsgPart.NumText.Value() + '|' + Host.MsgPart.FlagText.Value() + '|' + Host.MsgPart.AmtText.Value();
    end;

    [TryFunction]
    local procedure TryRowWks(var Host: TestPage "TP NSS Worksheet"; var Shown: Text)
    begin
        Shown := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryGoToWks(var Host: TestPage "TP NSS Worksheet"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryActionWks(var Host: TestPage "TP NSS Worksheet")
    begin
        Host.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TryCloseWks(var Host: TestPage "TP NSS Worksheet")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryRunDoc(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSS Doc", Row);
    end;
}
