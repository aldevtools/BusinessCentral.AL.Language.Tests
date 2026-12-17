// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, non-lookup cells); own objects 90610-90611 (LT WB Modal Card, LT WB Modal List)
// Probe (non-lookup cells): al-runner issue 6924 (a partner suite). A system application page (a Card with a ListPart, run by a Page
//   variable and RunModal without LookupMode) has a ModalPageHandler that invokes an action whose code raises an error; the page stays open
//   and RunModal raises that error. The first five cells pin that close only in lookup mode (LookupMode(true), page type Worksheet). Outside
//   lookup mode nothing was measured.
// Area (non-lookup cells): a ModalPageHandler (or the page action it invokes) raises an error and leaves the modal page with a ListPart
//   open; the platform still closes it. Matrix (3 x 3 x 2 x 2 = 36 cells, <Form>_<PageType>_<ErrorSource>_<Close>):
//   - Form, how the page is run: VarNoLookup (Page variable, RunModal), VarLookupFalse (LookupMode(false) first), StaticId
//     (Page.RunModal(Page::...));
//   - PageType: Worksheet (page 90604), Card (90610), List (90611), each with the same ListPart and the same OnQueryClosePage;
//   - ErrorSource: HandlerError (Error in the handler), ActionError (the handler invokes an action whose code raises);
//   - Close: Allowed (the page and part OnQueryClosePage return true), Refused (both return false).
//   Each cell reads the error RunModal raised (text and code) and the close trace (the part and page OnQueryClosePage calls with the
//   CloseAction each received).
// Result: predicted; measuring (Observer.Finish): each cell lists its observations.
// Not measured (non-lookup cells): a page with an unsaved row or a hidden part; a part that is not a ListPart; Page.RunModal with a record;
//   a page whose OnQueryClosePage shows a dialog; a handler that closed the page before it raised.

codeunit 90605 "LT WB Modal Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('LeaveOpenHandler')]
    procedure HandlerErrorLeavesPageOpenAndCloseIsAllowed()
    begin
        // [SCENARIO] A ModalPageHandler raises an error and leaves a modal Worksheet with a ListPart open
        // [GIVEN] The Worksheet and ListPart allow the platform close
        CloseTrace.Reset(true);

        // [WHEN] The ModalPageHandler raises an error without closing the TestPage
        asserterror RunModalWorksheet();

        // [THEN] RunModal raises the handler error after closing the ListPart and Worksheet
        Assert.ExpectedError('Handler failure');
        Assert.AreEqual('Part:None|Page:LookupCancel', CloseTrace.GetTrace(), 'Close lifecycle');
    end;

    [Test]
    [HandlerFunctions('PageErrorHandler')]
    procedure PageActionErrorLeavesPageOpenAndCloseIsAllowed()
    begin
        // [SCENARIO] A page action raises an error through a ModalPageHandler and leaves the page open
        // [GIVEN] The Worksheet and ListPart allow the platform close
        CloseTrace.Reset(true);

        // [WHEN] The ModalPageHandler invokes the erroring page action
        asserterror RunModalWorksheet();

        // [THEN] RunModal raises the page error after closing the ListPart and Worksheet
        Assert.ExpectedError('Page failure');
        Assert.AreEqual('Part:None|Page:LookupCancel', CloseTrace.GetTrace(), 'Close lifecycle');
    end;

    [Test]
    [HandlerFunctions('CancelThenErrorHandler')]
    procedure HandlerErrorAfterExplicitCancelDoesNotCloseAgain()
    begin
        // [SCENARIO] A ModalPageHandler closes a modal page before raising an error
        // [GIVEN] The Worksheet and ListPart allow Cancel
        CloseTrace.Reset(true);

        // [WHEN] The ModalPageHandler invokes Cancel and then raises an error
        asserterror RunModalWorksheet();

        // [THEN] RunModal raises the handler error without another platform close
        Assert.ExpectedError('Handler failure');
        Assert.AreEqual('Part:None|Page:LookupCancel', CloseTrace.GetTrace(), 'Close lifecycle');
    end;

    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure ExplicitCancelReturnsCancel()
    var
        Result: Action;
    begin
        // [SCENARIO] A ModalPageHandler explicitly cancels a modal Worksheet
        // [GIVEN] The Worksheet and ListPart allow Cancel
        CloseTrace.Reset(true);

        // [WHEN] The ModalPageHandler invokes Cancel
        Result := RunModalWorksheet();

        // [THEN] RunModal returns Cancel after closing the ListPart and Worksheet
        Assert.IsTrue(Result = Action::LookupCancel, 'RunModal should return LookupCancel');
        Assert.AreEqual('Part:None|Page:LookupCancel', CloseTrace.GetTrace(), 'Close lifecycle');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure ExplicitTestPageCloseRaisesAlreadyClosedError()
    begin
        // [SCENARIO] A ModalPageHandler explicitly closes a modal Worksheet
        // [GIVEN] The Worksheet and ListPart allow the close
        CloseTrace.Reset(true);

        // [WHEN] The ModalPageHandler calls TestPage.Close
        asserterror RunModalWorksheet();

        // [THEN] RunModal reports that the page was already closed
        Assert.ExpectedError('The RunModal procedure could not close the page 90604 as it has already been closed.');
        Assert.AreEqual('Part:None|Page:LookupCancel', CloseTrace.GetTrace(), 'Close lifecycle');
    end;

    [Test]
    [HandlerFunctions('LeaveOpenHandler')]
    procedure HandlerErrorLeavesPageOpenAndCloseIsRefused()
    begin
        // [SCENARIO] A ModalPageHandler raises an error and the modal Worksheet refuses the platform close
        // [GIVEN] The Worksheet and ListPart refuse the close
        CloseTrace.Reset(false);

        // [WHEN] The ModalPageHandler raises an error without closing the TestPage
        asserterror RunModalWorksheet();

        // [THEN] RunModal raises the handler error after asking the ListPart to close
        Assert.ExpectedError('Handler failure');
        Assert.AreEqual('Part:None', CloseTrace.GetTrace(), 'Close lifecycle');
    end;

    local procedure RunModalWorksheet(): Action
    var
        ModalWorksheet: Page "LT WB Modal Worksheet";
    begin
        ModalWorksheet.LookupMode(true);
        exit(ModalWorksheet.RunModal());
    end;

    [ModalPageHandler]
    procedure LeaveOpenHandler(var ModalWorksheet: TestPage "LT WB Modal Worksheet")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure PageErrorHandler(var ModalWorksheet: TestPage "LT WB Modal Worksheet")
    begin
        ModalWorksheet.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure CancelThenErrorHandler(var ModalWorksheet: TestPage "LT WB Modal Worksheet")
    begin
        ModalWorksheet.Cancel().Invoke();
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure CancelHandler(var ModalWorksheet: TestPage "LT WB Modal Worksheet")
    begin
        ModalWorksheet.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure CloseHandler(var ModalWorksheet: TestPage "LT WB Modal Worksheet")
    begin
        ModalWorksheet.Close();
    end;

    // Non-lookup cells
    [Test]
    [HandlerFunctions('H_Worksheet_HandlerError')]
    procedure VarNoLookup_Worksheet_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_HandlerError')]
    procedure VarNoLookup_Worksheet_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_ActionError')]
    procedure VarNoLookup_Worksheet_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_ActionError')]
    procedure VarNoLookup_Worksheet_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_HandlerError')]
    procedure VarNoLookup_Card_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_HandlerError')]
    procedure VarNoLookup_Card_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_ActionError')]
    procedure VarNoLookup_Card_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_ActionError')]
    procedure VarNoLookup_Card_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_HandlerError')]
    procedure VarNoLookup_List_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_HandlerError')]
    procedure VarNoLookup_List_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_ActionError')]
    procedure VarNoLookup_List_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_ActionError')]
    procedure VarNoLookup_List_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_HandlerError')]
    procedure VarLookupFalse_Worksheet_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_HandlerError')]
    procedure VarLookupFalse_Worksheet_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_ActionError')]
    procedure VarLookupFalse_Worksheet_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_ActionError')]
    procedure VarLookupFalse_Worksheet_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_HandlerError')]
    procedure VarLookupFalse_Card_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_HandlerError')]
    procedure VarLookupFalse_Card_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_ActionError')]
    procedure VarLookupFalse_Card_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_ActionError')]
    procedure VarLookupFalse_Card_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_HandlerError')]
    procedure VarLookupFalse_List_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_HandlerError')]
    procedure VarLookupFalse_List_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_ActionError')]
    procedure VarLookupFalse_List_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_ActionError')]
    procedure VarLookupFalse_List_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_HandlerError')]
    procedure StaticId_Worksheet_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_HandlerError')]
    procedure StaticId_Worksheet_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_ActionError')]
    procedure StaticId_Worksheet_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_ActionError')]
    procedure StaticId_Worksheet_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Worksheet();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_HandlerError')]
    procedure StaticId_Card_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_HandlerError')]
    procedure StaticId_Card_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_ActionError')]
    procedure StaticId_Card_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_Card_ActionError')]
    procedure StaticId_Card_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Card();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_HandlerError')]
    procedure StaticId_List_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_HandlerError')]
    procedure StaticId_List_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_ActionError')]
    procedure StaticId_List_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('H_List_ActionError')]
    procedure StaticId_List_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_List();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Finish();
    end;

    local procedure Run_VarNoLookup_Worksheet(): Action
    var
        Modal: Page "LT WB Modal Worksheet";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_Card(): Action
    var
        Modal: Page "LT WB Modal Card";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_List(): Action
    var
        Modal: Page "LT WB Modal List";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupFalse_Worksheet(): Action
    var
        Modal: Page "LT WB Modal Worksheet";
    begin
        Modal.LookupMode(false);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupFalse_Card(): Action
    var
        Modal: Page "LT WB Modal Card";
    begin
        Modal.LookupMode(false);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupFalse_List(): Action
    var
        Modal: Page "LT WB Modal List";
    begin
        Modal.LookupMode(false);
        exit(Modal.RunModal());
    end;

    local procedure Run_StaticId_Worksheet(): Action
    begin
        exit(Page.RunModal(Page::"LT WB Modal Worksheet"));
    end;

    local procedure Run_StaticId_Card(): Action
    begin
        exit(Page.RunModal(Page::"LT WB Modal Card"));
    end;

    local procedure Run_StaticId_List(): Action
    begin
        exit(Page.RunModal(Page::"LT WB Modal List"));
    end;

    [ModalPageHandler]
    procedure H_Worksheet_HandlerError(var Modal: TestPage "LT WB Modal Worksheet")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_ActionError(var Modal: TestPage "LT WB Modal Worksheet")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_HandlerError(var Modal: TestPage "LT WB Modal Card")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_ActionError(var Modal: TestPage "LT WB Modal Card")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_List_HandlerError(var Modal: TestPage "LT WB Modal List")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_List_ActionError(var Modal: TestPage "LT WB Modal List")
    begin
        Modal.RaisePageError.Invoke();
    end;

    var
        Assert: Codeunit Assert;
        CloseTrace: Codeunit "LT WB Close Trace";
}
