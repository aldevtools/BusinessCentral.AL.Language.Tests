// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000); pages 64181..64188, "TP NSS Log" (64189) and "TP NSS Mode" (64190)
//   (all in NoSrcPartStaleTextPages.al)
//
// When a part WITHOUT a SourceTable shows a page global that a host row trigger set without the part's CurrPage.Update
// (al-runner issue 11165). NoSrcPartOwnUpdate.al measured the first move (GoToRecord on a Document, Next on a List): the part
// keeps the text of its last refresh. This probe measures what keeps or refreshes it: later moves and an action on a
// Document, Card, List, ListPlus and Worksheet host; on the Document also Next, Previous, Last, First, GoToKey, a GoToRecord
// onto the same row, a sibling part's Update, the host's own Update, a trapped Page.Run, a modal run, a host SetValue, the
// part field's Visible and Enabled and typed reads, with a ListPart beside the CardParts.
// Result: the part's text and number are those of its last refresh: the host's open, a host action (also after moves, on all
// five host types; the row triggers set the globals again after the action), or the part's own CurrPage.Update in a procedure
// the host trigger calls (that part only). They stay across GoToRecord, GoToKey, Next, Previous, Last, First, a GoToRecord
// onto the same row, another part's Update, the host's own Update from OnAfterGetCurrRecord, a host SetValue and the part
// field's Visible, Enabled and typed reads. A host opened by a trapped Page.Run or run modally keeps them across GoToRecord.
// Not measured: OpenNew and New(), OK().Invoke, a move under a filter, a ListPart with a repeater, the lagging part's own
// Update after the set, a part linked by SubPageLink, a host without a SourceTable, a host SetValue on the other host types, an action after which no trigger sets the globals
// again, sets from OnAfterGetRecord beyond two GoToRecord moves on a Document, Next/Previous/Last/First after OpenEdit,
// GoToRecord/GoToKey after OpenView, and any move on a host type no test here makes it on.
// Observed strings are short, so one test's observations fit in Probe Observer's message. A log: a = OnAfterGetRecord and c =
// OnAfterGetCurrRecord of the host, M, O, L = the part (MsgPart, OtherPart, LinePart) set its globals, Ou = OtherPart's Update
// returned, U / u = before and after the host's Update, A = the host action. A state: r = the host's row, M=, O=, L= = the
// part's text and number.
// BC versions: 27, 28, 29 by CI

codeunit 64180 "TP NSS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP NSS Log";
        Observer: Codeunit "Probe Observer";
        ModalOpen: Text;
        ModalMoved: Text;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        Log.Reset();
        Observer.Discard();
    end;

    local procedure SeedRows()
    var
        Row: Record "ALT Universal";
        Number: Integer;
    begin
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row."Text Field" := 'R' + Format(Number);
            Row.Insert();
        end;
    end;

    // CLAIM: a Document's sourceless parts keep their text across two GoToRecord moves and show the current one after a host action.
    [Test]
    procedure Doc_GoToRecord_TwiceThenAction_PartKeepsTextUntilAction()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryActionDoc(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 goto3', 'truetrue acMOLacMOLacMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('3 action', 'truefalse aAaacMOL r3 M=R33 O=R33 L=R33');
        Observer.Expect('4 goto1', 'truetrue acMOL r1 M=R33 O=R33 L=R33');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: after OpenView, Next, Previous, Last and First leave the parts showing the text they showed at open.
    [Test]
    procedure Doc_Navigate_NextPreviousLastFirst_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryNextDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 next', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryPreviousDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 previous', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryLastDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 last', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryFirstDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 first', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 next', 'truetrue acMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 previous', 'truetrue acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('3 last', 'truetrue acMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('4 first', 'truetrue acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: on a Document, GoToKey leaves the parts showing the text they showed at open.
    [Test]
    procedure Doc_GoToKey_Twice_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryGoToKeyDoc(Host, 2, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 gotokey2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryGoToKeyDoc(Host, 3, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 gotokey3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 gotokey2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 gotokey3', 'truetrue acMOLacMOLacMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: on a Document, GoToRecord onto the current row and onto another row leaves the parts showing the text they showed at open.
    [Test]
    procedure Doc_GoToRecord_SameAndOtherRow_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto1', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto1', 'truetrue acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('2 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('3 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: globals set from a Document host\s OnAfterGetRecord are not shown after GoToRecord.
    [Test]
    procedure Doc_GoToRecord_SetFromOnAfterGetRecord_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(2, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'aMOLc r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue aMOLcaMOLc r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 goto3', 'truetrue aMOLcaMOLcaMOLc r3 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a Card's sourceless part keeps its text across two GoToRecord moves and shows the current one after a host action.
    [Test]
    procedure Card_GoToRecord_TwiceThenAction_PartKeepsTextUntilAction()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Card";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateCard(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToCard(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateCard(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToCard(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryActionCard(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateCard(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToCard(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' ' + Log.Take() + StateCard(Host));
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acM r1 M=R11');
        Observer.Expect('1 goto2', 'truetrue acMacM r2 M=R11');
        Observer.Expect('2 goto3', 'truetrue acMacMacM r3 M=R11');
        Observer.Expect('3 action', 'truefalse aAaacM r3 M=R33');
        Observer.Expect('4 goto1', 'truetrue acM r1 M=R33');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: on a Card opened with OpenView, Next and Previous leave the part showing the text it showed at open.
    [Test]
    procedure Card_Navigate_NextPrevious_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Card";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryNextCard(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 next', Shown + ' ' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryPreviousCard(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 previous', Shown + ' ' + Log.Take() + StateCard(Host));
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acM r1 M=R11');
        Observer.Expect('1 next', 'truetrue acM r2 M=R11');
        Observer.Expect('2 previous', 'truetrue acM r1 M=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: Last, Previous and First leave a Document's parts showing the text of their last refresh.
    [Test]
    procedure Doc_Navigate_PreviousAndFirst_PartKeepsLastRefresh()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryLastDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 last', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryPreviousDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 previous', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryActionDoc(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Ok := TryFirstDoc(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 first', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 last', 'truetrue acMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('2 previous', 'truetrue acMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('3 action', 'truefalse aAaacMOL r2 M=R22 O=R22 L=R22');
        Observer.Expect('4 first', 'truetrue acMOL r1 M=R22 O=R22 L=R22');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: Last, Previous and First leave a Card's part showing the text of its last refresh.
    [Test]
    procedure Card_Navigate_PreviousAndFirst_PartKeepsLastRefresh()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Card";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryLastCard(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 last', Shown + ' ' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryPreviousCard(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 previous', Shown + ' ' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryActionCard(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateCard(Host));
        Found := false;
        Ok := TryFirstCard(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 first', Shown + ' ' + Log.Take() + StateCard(Host));
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acM r1 M=R11');
        Observer.Expect('1 last', 'truetrue acM r3 M=R11');
        Observer.Expect('2 previous', 'truetrue acM r2 M=R11');
        Observer.Expect('3 action', 'truefalse aAaacM r2 M=R22');
        Observer.Expect('4 first', 'truetrue acM r1 M=R22');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a List's sourceless part keeps its text across Next and shows the current one after a host action.
    [Test]
    procedure List_Navigate_NextThenAction_PartKeepsTextUntilAction()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS List";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + StateList(Host));
        Found := false;
        Ok := TryNextList(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 next', Shown + ' ' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryActionList(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 action', Shown + ' ' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryNextList(Host, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 next', Shown + ' ' + Log.Take() + StateList(Host));
        Observer.Observe('close ok', Format(TryCloseList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'aaaaacM r1 M=R11');
        Observer.Expect('1 next', 'truetrue aacM r2 M=R11');
        Observer.Expect('2 action', 'truefalse aAaaaaaaacM r2 M=R22');
        Observer.Expect('3 next', 'truetrue aacM r3 M=R22');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a List's sourceless part keeps its text across two GoToRecord moves and shows the current one after a host action.
    [Test]
    procedure List_GoToRecord_TwiceThenAction_PartKeepsTextUntilAction()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS List";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateList(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToList(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateList(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToList(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateList(Host));
        Found := false;
        Ok := TryActionList(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateList(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToList(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' ' + Log.Take() + StateList(Host));
        Observer.Observe('close ok', Format(TryCloseList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'aaaaacM r1 M=R11');
        Observer.Expect('1 goto2', 'truetrue aacM r2 M=R11');
        Observer.Expect('2 goto3', 'truetrue aacMaacMaacM r3 M=R11');
        Observer.Expect('3 action', 'truefalse aAaaaaaacM r3 M=R33');
        Observer.Expect('4 goto1', 'truetrue aacM r1 M=R33');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a ListPlus page's sourceless part keeps its text across two GoToRecord moves and shows the current one after a host action.
    [Test]
    procedure ListPlus_GoToRecord_TwiceThenAction_PartKeepsTextUntilAction()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS ListPlus";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateListPlus(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToListPlus(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateListPlus(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToListPlus(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateListPlus(Host));
        Found := false;
        Ok := TryActionListPlus(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateListPlus(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToListPlus(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' ' + Log.Take() + StateListPlus(Host));
        Observer.Observe('close ok', Format(TryCloseListPlus(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acM r1 M=R11');
        Observer.Expect('1 goto2', 'truetrue acMacM r2 M=R11');
        Observer.Expect('2 goto3', 'truetrue acMacMacM r3 M=R11');
        Observer.Expect('3 action', 'truefalse aAaacM r3 M=R33');
        Observer.Expect('4 goto1', 'truetrue acM r1 M=R33');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet's sourceless part keeps its text across two GoToRecord moves and shows the current one after a host action.
    [Test]
    procedure Worksheet_GoToRecord_TwiceThenAction_PartKeepsTextUntilAction()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Worksheet";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateWks(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToWks(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateWks(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToWks(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateWks(Host));
        Found := false;
        Ok := TryActionWks(Host);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 action', Shown + ' ' + Log.Take() + StateWks(Host));
        Row.Get(1);
        Found := false;
        Ok := TryGoToWks(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('4 goto1', Shown + ' ' + Log.Take() + StateWks(Host));
        Observer.Observe('close ok', Format(TryCloseWks(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'aaaaacM r1 M=R11');
        Observer.Expect('1 goto2', 'truetrue aacM r2 M=R11');
        Observer.Expect('2 goto3', 'truetrue aacMaacMaacM r3 M=R11');
        Observer.Expect('3 action', 'truefalse aAaaaaaacM r3 M=R33');
        Observer.Expect('4 goto1', 'truetrue aacM r1 M=R33');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a part's own CurrPage.Update refreshes that part and leaves a Document's other parts showing their old text.
    [Test]
    procedure Doc_GoToRecord_OnePartUpdates_OnlyThatPartRefreshes()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 5);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOOuL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue acMOOuLacMOOuL r2 M=R11 O=R22 L=R11');
        Observer.Expect('2 goto3', 'truetrue acMOOuLacMOOuLacMOOuL r3 M=R11 O=R33 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a Document host's CurrPage.Update from OnAfterGetCurrRecord does not refresh a sourceless part.
    [Test]
    procedure Doc_GoToRecord_HostUpdates_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 6);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 goto3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMUu r1 M=R11 O=0 L=0');
        Observer.Expect('1 goto2', 'truetrue acMacMUu r2 M=R11 O=0 L=0');
        Observer.Expect('2 goto3', 'truetrue acMUuacMUuacMUu r3 M=R11 O=0 L=0');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a Document opened by a trapped Page.Run leaves the parts showing their old text after GoToRecord.
    [Test]
    procedure Doc_GoToRecord_TrappedPageRun_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.Trap();
        Row.Get(1);
        Observer.Observe('run', Format(TryRunDoc(Row)));
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('run', 'Yes');
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: a Document run modally leaves the parts showing their old text after GoToRecord.
    [Test]
    [HandlerFunctions('DocModalHandler')]
    procedure Doc_GoToRecord_RunModal_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Row.Get(1);
        ModalOpen := '';
        ModalMoved := '';
        Page.RunModal(Page::"TP NSS Doc", Row);
        Observer.Observe('open', ModalOpen);
        Observer.Observe('1 goto2', ModalMoved);
        Observer.Observe('after close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue log=acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('after close log', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DocModalHandler(var Host: TestPage "TP NSS Doc")
    var
        Row: Record "ALT Universal";
        Found: Boolean;
        Ok: Boolean;
    begin
        ModalOpen := Log.Take() + StateDoc(Host);
        Row.Get(2);
        Ok := TryGoToDoc(Host, Row, Found);
        ModalMoved := '' + Format(Ok, 0, 9) + Format(Found, 0, 9) + ' log=' + Log.Take() + StateDoc(Host);
    end;

    // CLAIM: a SetValue on a Document's field between two GoToRecord moves does not refresh the parts.
    [Test]
    procedure Doc_SetValue_OnHostBetweenMoves_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Found := false;
        Host.Note.SetValue('typed');
        Observer.Observe('2 setnote', Format(Found, 0, 9) + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Found := Host.GoToRecord(Row);
        Observer.Observe('3 goto3', Format(Found, 0, 9) + ' ' + Log.Take() + StateDoc(Host));
        Host.Close();
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 setnote', 'false  r2 M=R11 O=R11 L=R11');
        Observer.Expect('3 goto3', 'true acMOLacMOLacMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: on a Document, reading a part field's Visible and Enabled between moves does not refresh the part.
    [Test]
    procedure Doc_Visible_ReadBetweenMoves_PartKeepsOpenText()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Shown := '';
        Ok := TryVisibleDoc(Host, Shown);
        Shown := Format(Ok, 0, 9) + ' ' + Shown;
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('2 visible', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 goto3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 visible', 'true Yes|Yes  r2 M=R11 O=R11 L=R11');
        Observer.Expect('3 goto3', 'truetrue acMOLacMOLacMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    // CLAIM: AsInteger, AsBoolean, AsDecimal and AssertEquals on a Document after a move answer from the part's old values.
    [Test]
    procedure Doc_AsInteger_TypedReadsAfterMove_ReturnOpenValues()
    var
        Mode: Codeunit "TP NSS Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSS Doc";
        Shown: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + StateDoc(Host));
        Row.Get(2);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('1 goto2', Shown + ' ' + Log.Take() + StateDoc(Host));
        Shown := '';
        Ok := TryTypedDoc(Host, Shown);
        Shown := Format(Ok, 0, 9) + ' ' + Shown;
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Shown += ' assertOld=' + Format(TryAssertOldDoc(Host));
        Observer.Observe('2 typed', Shown + ' ' + Log.Take() + StateDoc(Host));
        Row.Get(3);
        Found := false;
        Ok := TryGoToDoc(Host, Row, Found);
        Shown := '' + Format(Ok, 0, 9) + Format(Found, 0, 9);
        if not Ok then
            Shown += ' err=' + GetLastErrorText();
        Observer.Observe('3 goto3', Shown + ' ' + Log.Take() + StateDoc(Host));
        Observer.Observe('close ok', Format(TryCloseDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('close log', Log.Take());
        Observer.Expect('open', 'acMOL r1 M=R11 O=R11 L=R11');
        Observer.Expect('1 goto2', 'truetrue acMOLacMOL r2 M=R11 O=R11 L=R11');
        Observer.Expect('2 typed', 'true 1|No|1.5 assertOld=Yes  r2 M=R11 O=R11 L=R11');
        Observer.Expect('3 goto3', 'truetrue acMOLacMOLacMOL r3 M=R11 O=R11 L=R11');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close log', '');
        Observer.Verify();
    end;

    local procedure StateDoc(var Host: TestPage "TP NSS Doc"): Text
    var
        Result: Text;
        Shown: Text;
    begin
        Shown := '';
        if not TryRowDoc(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result := ' r' + Shown;
        Shown := '';
        if not TryReadDocMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' M=' + Shown;
        Shown := '';
        if not TryReadDocOtherPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' O=' + Shown;
        Shown := '';
        if not TryReadDocLinePart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' L=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadDocMsgPart(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + Host.MsgPart.NumText.Value();
    end;

    [TryFunction]
    local procedure TryReadDocOtherPart(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.OtherPart.MsgText.Value() + Host.OtherPart.NumText.Value();
    end;

    [TryFunction]
    local procedure TryReadDocLinePart(var Host: TestPage "TP NSS Doc"; var Shown: Text)
    begin
        Shown := Host.LinePart.MsgText.Value() + Host.LinePart.NumText.Value();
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
        Host.MsgPart.MsgText.AssertEquals('R1');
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
        Result := ' r' + Shown;
        Shown := '';
        if not TryReadCardMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' M=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadCardMsgPart(var Host: TestPage "TP NSS Card"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + Host.MsgPart.NumText.Value();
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
    local procedure TryFirstCard(var Host: TestPage "TP NSS Card"; var Found: Boolean)
    begin
        Found := Host.First();
    end;

    [TryFunction]
    local procedure TryLastCard(var Host: TestPage "TP NSS Card"; var Found: Boolean)
    begin
        Found := Host.Last();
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
        Result := ' r' + Shown;
        Shown := '';
        if not TryReadListMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' M=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadListMsgPart(var Host: TestPage "TP NSS List"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + Host.MsgPart.NumText.Value();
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
        Result := ' r' + Shown;
        Shown := '';
        if not TryReadListPlusMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' M=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadListPlusMsgPart(var Host: TestPage "TP NSS ListPlus"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + Host.MsgPart.NumText.Value();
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
        Result := ' r' + Shown;
        Shown := '';
        if not TryReadWksMsgPart(Host, Shown) then
            Shown := 'ERR ' + GetLastErrorText();
        Result += ' M=' + Shown;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadWksMsgPart(var Host: TestPage "TP NSS Worksheet"; var Shown: Text)
    begin
        Shown := Host.MsgPart.MsgText.Value() + Host.MsgPart.NumText.Value();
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
