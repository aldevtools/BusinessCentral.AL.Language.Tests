// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, non-lookup cells); own objects 90610-90615 (LT WB Modal Card, LT WB Modal List, LT WB Modal Card NoRow,
//   LT WB Modal Card Stored, LT WB Modal Part NoRow, LT WB Modal Part Stored)
// Probe (non-lookup cells): al-runner issue 6924 (a partner suite). A system application page (a Card with a ListPart, run by a Page
//   variable and RunModal without LookupMode) has a ModalPageHandler that invokes an action whose code raises an error; the page stays open
//   and RunModal raises that error. The first five cells pin that close only in lookup mode (LookupMode(true), page type Worksheet, part
//   with a temporary source table and a row inserted in OnOpenPage, RunModal read through exit()). Corpus PR 2352 measured a refused close
//   outside lookup mode as FormCloseNotAllowed; these cells test three candidates for what separates the two: the lookup mode, the
//   call form, the part kind. None of them does (see Result). The two Twin2352_Worksheet_StoredRowSetRecord_HandlerError_* cells (objects
//   90616-90619, WbModalTwin2352.al) repeat the exact shape of corpus PR 2352 (stored row, SetRecord, Page variable RunModal as a statement,
//   the same page, part and handler code under own ids), so both shapes are measured on the same BC build in this codeunit. Six more
//   Twin2352_* cells split that shape 2 x 2: SetRecord of the stored row (StoredRowSetRecord) or none (StoredRowNoSetRecord, the row is
//   still stored), times the part on the page's own table or on another table (OtherTablePart: table 90620, part 90621, Worksheet 90622),
//   each with the close allowed and refused. Six more split the twin shape once more: WorksheetNoSource (page 90623, the twin
//   Worksheet without a SourceTable), EmptyTable (the twin Worksheet over an empty table), ViaProc (RunModal as a statement in a
//   local procedure, as the grid calls it), each allowed and refused.
//   The grid is generated (one script writes the 88 cells, their Run_* procedures and handlers), which is why the procedures look alike.
//   The four VarLookupTrue_Worksheet_TempRow_Exit_* cells repeat the shape of the first cells of this codeunit on purpose: they are the
//   reference row of the grid, so every row of the grid is read the same way (Probe Observer, trace and error code).
// Area (non-lookup cells): a ModalPageHandler (or the page action it invokes) raises an error and leaves the modal page with a ListPart
//   open; the platform still closes it. Cells <Form>_<PageType>_<PartKind>_<Call>_<ErrorSource>_<Close>, 88 in all:
//   - Form, how the page is run: VarNoLookup (Page variable, RunModal), VarLookupFalse (LookupMode(false) first), VarLookupTrue
//     (LookupMode(true) first, the mode of the first five cells), StaticId (Page.RunModal(Page::...));
//   - PageType: Worksheet (page 90604), Card (90610, 90612, 90613), List (90611), each with a ListPart and the same OnQueryClosePage;
//   - PartKind: TempRow (page 90603: temporary source table and a row inserted in OnOpenPage), TempNoRow (90614: temporary source table, no
//     OnOpenPage), Stored (90615: stored source table, no OnOpenPage);
//   - Call: Exit (RunModal read through exit() in a local procedure), Stmt (RunModal as a statement);
//   - ErrorSource: HandlerError (Error in the handler), ActionError (the handler invokes an action whose code raises);
//   - Close: Allowed (the page and part OnQueryClosePage return true), Refused (both return false).
//   The first group (PartKind TempRow, Call Exit) crosses Form x PageType (4 x 3); the second group crosses PartKind x Call on a Card for
//   VarNoLookup and VarLookupTrue. Each cell reads the error RunModal raised (text and code) and the close trace (the part and page
//   OnQueryClosePage calls with the CloseAction each received).
// Result: measured on 27.5, 28.5 and 29.0, identical on all three. RunModal raises the handler or action error in every
//   cell (code Dialog; TestWrapped:Dialog for the action error). The part is asked first, with CloseAction None. Close
//   allowed: the page is asked next, with OK outside lookup mode (VarNoLookup, VarLookupFalse) and LookupCancel in lookup mode
//   (VarLookupTrue, StaticId). Close refused: the part refuses, the page is not asked, and RunModal still raises the handler
//   or action error (no FormCloseNotAllowed). Page type, part kind and call form change nothing.
//   BC 29.0: the asserted cells pass on 29.0 (both legs). The existing first cell HandlerErrorLeavesPageOpenAndCloseIsAllowed fails
//   on 29.0 with "Server page is already open." when this codeunit runs first in the session (the pull request legs run only this
//   codeunit); on master it runs after the other codeunits and passes on 29.0. 27.5 and 28.5 pass in both orders.
//   Twin2352_* (same build, same three versions): with the exact objects of corpus PR 2352 the result is the one 2352 measured.
//   Close allowed: RunModal raises the handler error (Dialog), trace Part:None|Page:OK. Close refused: RunModal raises
//   FormCloseNotAllowed ("The page cannot be closed at this time."), the part is asked with None, the page is not asked. So the
//   environment is not what separates the two shapes; the objects are. The 2 x 2 split (SetRecord of the stored row yes or
//   no, part on the page table or on another table) gives the same in all four corners: refused -> FormCloseNotAllowed, allowed
//   -> the handler error. So neither SetRecord nor the table of the part decides. Six more Twin2352_* cells (same three
//   versions, identical) separate the rest. WorksheetNoSource (page 90623, the twin page without a SourceTable) and EmptyTable
//   (the twin page over an empty table): refused -> FormCloseNotAllowed, allowed -> the handler error, as the twin. So the
//   SourceTable and the stored row do not decide. ViaProc (the same twin page, RunModal as a statement in a local procedure
//   that the test calls): refused -> the handler error (Dialog), trace Part:None; allowed -> the handler error, Part:None|Page:OK.
//   The direct twins and ViaProc differ in three things at once (what asserterror wraps, where RunModal is called, where the
//   page variable is declared), so these cells do not separate them. The corpus maintainer separated the three in 120 cells on
//   27.5, 28.5 and 29.0, to be pinned in their own follow-up PR; their result: the asserterror statement decides, not the call
//   site. asserterror on the RunModal call itself (every direct twin) turns a refused close into FormCloseNotAllowed; asserterror
//   on a procedure that runs RunModal (every grid cell, and the ViaProc twin) keeps the handler error, the page not asked.
// Not measured (non-lookup cells): a page with an unsaved row or a hidden part; a part that is not a ListPart; Page.RunModal with a record;
//   a page whose OnQueryClosePage shows a dialog; a handler that closed the page before it raised; two parts (corpus PR 2352).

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
    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure VarNoLookup_Worksheet_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure VarNoLookup_Worksheet_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure VarNoLookup_Worksheet_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure VarNoLookup_Worksheet_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarNoLookup_Card_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarNoLookup_Card_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarNoLookup_Card_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarNoLookup_Card_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure VarNoLookup_List_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure VarNoLookup_List_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure VarNoLookup_List_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure VarNoLookup_List_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure VarLookupFalse_Worksheet_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure VarLookupFalse_Worksheet_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure VarLookupFalse_Worksheet_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure VarLookupFalse_Worksheet_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarLookupFalse_Card_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarLookupFalse_Card_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarLookupFalse_Card_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarLookupFalse_Card_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure VarLookupFalse_List_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure VarLookupFalse_List_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure VarLookupFalse_List_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupFalse_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure VarLookupFalse_List_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupFalse_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure StaticId_Worksheet_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure StaticId_Worksheet_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure StaticId_Worksheet_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure StaticId_Worksheet_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure StaticId_Card_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure StaticId_Card_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure StaticId_Card_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure StaticId_Card_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure StaticId_List_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure StaticId_List_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure StaticId_List_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_StaticId_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure StaticId_List_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_StaticId_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure VarLookupTrue_Worksheet_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_HandlerError')]
    procedure VarLookupTrue_Worksheet_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure VarLookupTrue_Worksheet_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Worksheet_TempRow_ActionError')]
    procedure VarLookupTrue_Worksheet_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Worksheet_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarLookupTrue_Card_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarLookupTrue_Card_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarLookupTrue_Card_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarLookupTrue_Card_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure VarLookupTrue_List_TempRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_HandlerError')]
    procedure VarLookupTrue_List_TempRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure VarLookupTrue_List_TempRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_List_TempRow_ActionError')]
    procedure VarLookupTrue_List_TempRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_List_TempRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarNoLookup_Card_TempRow_Stmt_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarNoLookup_Card_TempRow_Stmt_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarNoLookup_Card_TempRow_Stmt_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarNoLookup_Card_TempRow_Stmt_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarNoLookup_Card_TempNoRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarNoLookup_Card_TempNoRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarNoLookup_Card_TempNoRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarNoLookup_Card_TempNoRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarNoLookup_Card_TempNoRow_Stmt_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarNoLookup_Card_TempNoRow_Stmt_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarNoLookup_Card_TempNoRow_Stmt_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarNoLookup_Card_TempNoRow_Stmt_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarNoLookup_Card_Stored_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarNoLookup_Card_Stored_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarNoLookup_Card_Stored_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarNoLookup_Card_Stored_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarNoLookup_Card_Stored_Stmt_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarNoLookup_Card_Stored_Stmt_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with OK.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarNoLookup_Card_Stored_Stmt_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarNoLookup_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarNoLookup_Card_Stored_Stmt_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarNoLookup_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarLookupTrue_Card_TempRow_Stmt_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_HandlerError')]
    procedure VarLookupTrue_Card_TempRow_Stmt_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarLookupTrue_Card_TempRow_Stmt_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempRow_ActionError')]
    procedure VarLookupTrue_Card_TempRow_Stmt_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarLookupTrue_Card_TempNoRow_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarLookupTrue_Card_TempNoRow_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarLookupTrue_Card_TempNoRow_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarLookupTrue_Card_TempNoRow_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarLookupTrue_Card_TempNoRow_Stmt_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_HandlerError')]
    procedure VarLookupTrue_Card_TempNoRow_Stmt_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarLookupTrue_Card_TempNoRow_Stmt_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_TempNoRow_ActionError')]
    procedure VarLookupTrue_Card_TempNoRow_Stmt_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_TempNoRow_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarLookupTrue_Card_Stored_Exit_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarLookupTrue_Card_Stored_Exit_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarLookupTrue_Card_Stored_Exit_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarLookupTrue_Card_Stored_Exit_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_Stored_Exit();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarLookupTrue_Card_Stored_Stmt_HandlerError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the handler error (Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_HandlerError')]
    procedure VarLookupTrue_Card_Stored_Stmt_HandlerError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); the part is asked with None, then the page is asked with LookupCancel.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarLookupTrue_Card_Stored_Stmt_ActionError_Allowed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(true);
        asserterror Run_VarLookupTrue_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    // CLAIM: RunModal raises the action error (TestWrapped:Dialog); only the part is asked (None) and refuses, the page is not asked.
    [Test]
    [HandlerFunctions('H_Card_Stored_ActionError')]
    procedure VarLookupTrue_Card_Stored_Stmt_ActionError_Refused()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseTrace.Reset(false);
        asserterror Run_VarLookupTrue_Card_Stored_Stmt();
        Observer.ObserveError('run');
        Observer.Observe('trace', CloseTrace.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: the exact shape of corpus PR 2352 (stored row, SetRecord, Page variable RunModal as a statement, page and part both
    //   allow the close), measured on the same BC build as the grid.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowSetRecord_HandlerError_Allowed()
    var
        P: Page "LT WB Twin Wksht";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: the exact shape of corpus PR 2352 (stored row, SetRecord, Page variable RunModal as a statement, page and part both
    //   refuse the close), measured on the same BC build as the grid.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowSetRecord_HandlerError_Refused()
    var
        P: Page "LT WB Twin Wksht";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: 2 x 2 split of the corpus PR 2352 shape: SetRecord of the stored row, part on another table,
    //   page and part both allow the close.
    [Test]
    [HandlerFunctions('H_Twin_OtherPart_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowSetRecord_OtherTablePart_HandlerError_Allowed()
    var
        P: Page "LT WB Twin Wksht OtherPart";
        Row: Record "LT WB Twin Row";
        Other: Record "LT WB Twin Other Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Other."No." := 'O1';
        Other.Insert();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: 2 x 2 split of the corpus PR 2352 shape: SetRecord of the stored row, part on another table,
    //   page and part both refuse the close.
    [Test]
    [HandlerFunctions('H_Twin_OtherPart_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowSetRecord_OtherTablePart_HandlerError_Refused()
    var
        P: Page "LT WB Twin Wksht OtherPart";
        Row: Record "LT WB Twin Row";
        Other: Record "LT WB Twin Other Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Other."No." := 'O1';
        Other.Insert();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: 2 x 2 split of the corpus PR 2352 shape: no SetRecord (the row is stored), part on the page table,
    //   page and part both allow the close.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowNoSetRecord_HandlerError_Allowed()
    var
        P: Page "LT WB Twin Wksht";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: 2 x 2 split of the corpus PR 2352 shape: no SetRecord (the row is stored), part on the page table,
    //   page and part both refuse the close.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowNoSetRecord_HandlerError_Refused()
    var
        P: Page "LT WB Twin Wksht";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: 2 x 2 split of the corpus PR 2352 shape: no SetRecord (the row is stored), part on another table,
    //   page and part both allow the close.
    [Test]
    [HandlerFunctions('H_Twin_OtherPart_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowNoSetRecord_OtherTablePart_HandlerError_Allowed()
    var
        P: Page "LT WB Twin Wksht OtherPart";
        Row: Record "LT WB Twin Row";
        Other: Record "LT WB Twin Other Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Other."No." := 'O1';
        Other.Insert();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: 2 x 2 split of the corpus PR 2352 shape: no SetRecord (the row is stored), part on another table,
    //   page and part both refuse the close.
    [Test]
    [HandlerFunctions('H_Twin_OtherPart_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowNoSetRecord_OtherTablePart_HandlerError_Refused()
    var
        P: Page "LT WB Twin Wksht OtherPart";
        Row: Record "LT WB Twin Row";
        Other: Record "LT WB Twin Other Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Other."No." := 'O1';
        Other.Insert();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: split of the corpus PR 2352 shape: the twin Worksheet without a SourceTable (page 90623), a row stored in the part table,
    //   page and part both allow the close.
    [Test]
    [HandlerFunctions('H_Twin_NoSrc_HandlerError')]
    procedure Twin2352_WorksheetNoSource_StoredRow_HandlerError_Allowed()
    var
        P: Page "LT WB Twin Wksht NoSrc";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: split of the corpus PR 2352 shape: the twin Worksheet without a SourceTable (page 90623), a row stored in the part table,
    //   page and part both refuse the close.
    [Test]
    [HandlerFunctions('H_Twin_NoSrc_HandlerError')]
    procedure Twin2352_WorksheetNoSource_StoredRow_HandlerError_Refused()
    var
        P: Page "LT WB Twin Wksht NoSrc";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: split of the corpus PR 2352 shape: the twin Worksheet over an empty table (no row stored),
    //   page and part both allow the close.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_EmptyTable_HandlerError_Allowed()
    var
        P: Page "LT WB Twin Wksht";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: split of the corpus PR 2352 shape: the twin Worksheet over an empty table (no row stored),
    //   page and part both refuse the close.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_EmptyTable_HandlerError_Refused()
    var
        P: Page "LT WB Twin Wksht";
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    // CLAIM: split of the corpus PR 2352 shape: the twin Worksheet, row stored, no SetRecord, RunModal as a statement in a local procedure,
    //   page and part both allow the close.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowNoSetRecord_ViaProc_HandlerError_Allowed()
    var
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror RunTwinViaProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    // CLAIM: split of the corpus PR 2352 shape: the twin Worksheet, row stored, no SetRecord, RunModal as a statement in a local procedure,
    //   page and part both refuse the close.
    [Test]
    [HandlerFunctions('H_Twin_HandlerError')]
    procedure Twin2352_Worksheet_StoredRowNoSetRecord_ViaProc_HandlerError_Refused()
    var
        Row: Record "LT WB Twin Row";
        T: Codeunit "LT WB Twin Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror RunTwinViaProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    local procedure Run_VarNoLookup_Worksheet_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Worksheet";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_Card_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Card";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_List_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal List";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupFalse_Worksheet_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Worksheet";
    begin
        Modal.LookupMode(false);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupFalse_Card_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Card";
    begin
        Modal.LookupMode(false);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupFalse_List_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal List";
    begin
        Modal.LookupMode(false);
        exit(Modal.RunModal());
    end;

    local procedure Run_StaticId_Worksheet_TempRow_Exit(): Action
    begin
        exit(Page.RunModal(Page::"LT WB Modal Worksheet"));
    end;

    local procedure Run_StaticId_Card_TempRow_Exit(): Action
    begin
        exit(Page.RunModal(Page::"LT WB Modal Card"));
    end;

    local procedure Run_StaticId_List_TempRow_Exit(): Action
    begin
        exit(Page.RunModal(Page::"LT WB Modal List"));
    end;

    local procedure Run_VarLookupTrue_Worksheet_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Worksheet";
    begin
        Modal.LookupMode(true);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupTrue_Card_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Card";
    begin
        Modal.LookupMode(true);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupTrue_List_TempRow_Exit(): Action
    var
        Modal: Page "LT WB Modal List";
    begin
        Modal.LookupMode(true);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_Card_TempRow_Stmt()
    var
        Modal: Page "LT WB Modal Card";
    begin
        Modal.RunModal();
    end;

    local procedure Run_VarNoLookup_Card_TempNoRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Card NoRow";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_Card_TempNoRow_Stmt()
    var
        Modal: Page "LT WB Modal Card NoRow";
    begin
        Modal.RunModal();
    end;

    local procedure Run_VarNoLookup_Card_Stored_Exit(): Action
    var
        Modal: Page "LT WB Modal Card Stored";
    begin
        exit(Modal.RunModal());
    end;

    local procedure Run_VarNoLookup_Card_Stored_Stmt()
    var
        Modal: Page "LT WB Modal Card Stored";
    begin
        Modal.RunModal();
    end;

    local procedure Run_VarLookupTrue_Card_TempRow_Stmt()
    var
        Modal: Page "LT WB Modal Card";
    begin
        Modal.LookupMode(true);
        Modal.RunModal();
    end;

    local procedure Run_VarLookupTrue_Card_TempNoRow_Exit(): Action
    var
        Modal: Page "LT WB Modal Card NoRow";
    begin
        Modal.LookupMode(true);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupTrue_Card_TempNoRow_Stmt()
    var
        Modal: Page "LT WB Modal Card NoRow";
    begin
        Modal.LookupMode(true);
        Modal.RunModal();
    end;

    local procedure Run_VarLookupTrue_Card_Stored_Exit(): Action
    var
        Modal: Page "LT WB Modal Card Stored";
    begin
        Modal.LookupMode(true);
        exit(Modal.RunModal());
    end;

    local procedure Run_VarLookupTrue_Card_Stored_Stmt()
    var
        Modal: Page "LT WB Modal Card Stored";
    begin
        Modal.LookupMode(true);
        Modal.RunModal();
    end;

    local procedure RunTwinViaProc()
    var
        P: Page "LT WB Twin Wksht";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TempRow_HandlerError(var Modal: TestPage "LT WB Modal Worksheet")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TempRow_ActionError(var Modal: TestPage "LT WB Modal Worksheet")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_TempRow_HandlerError(var Modal: TestPage "LT WB Modal Card")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_TempRow_ActionError(var Modal: TestPage "LT WB Modal Card")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_List_TempRow_HandlerError(var Modal: TestPage "LT WB Modal List")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_List_TempRow_ActionError(var Modal: TestPage "LT WB Modal List")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_TempNoRow_HandlerError(var Modal: TestPage "LT WB Modal Card NoRow")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_TempNoRow_ActionError(var Modal: TestPage "LT WB Modal Card NoRow")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_Stored_HandlerError(var Modal: TestPage "LT WB Modal Card Stored")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_Stored_ActionError(var Modal: TestPage "LT WB Modal Card Stored")
    begin
        Modal.RaisePageError.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Twin_HandlerError(var Modal: TestPage "LT WB Twin Wksht")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Twin_OtherPart_HandlerError(var Modal: TestPage "LT WB Twin Wksht OtherPart")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Twin_NoSrc_HandlerError(var Modal: TestPage "LT WB Twin Wksht NoSrc")
    begin
        Error('Handler failure');
    end;

    var
        Assert: Codeunit Assert;
        CloseTrace: Codeunit "LT WB Close Trace";
}
