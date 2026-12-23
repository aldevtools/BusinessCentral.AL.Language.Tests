// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: none (own objects in tests/al-language-xapp-a/MxModalCloseTwoExt.al and MxModalCloseTwoExtOther.al)
// local object: SingleInstance codeunit "MX Cfg" holds the plan of a cell and the trace of the close triggers; no shared fixture does both.
// BC versions: 27, 28, 29
// Probe: al-runner issue 6924. A modal page has close triggers in two page extensions, one in the page's app (XApp A) and one in this app.
//   Its ModalPageHandler raises Error('HERR') and the platform closes the page. One fact per test.
// Pages: "MX C0" Card; "MX C2" Card with the parts "MX PA" (ListPart, first) and "MX PB" (CardPart, second); "MX L0" List.
// Plan of a cell, Cfg.Start('slot=steps;...'): what the trigger named by the slot does. Steps: W inserts a row named like the slot,
//   K Commit, M Message, F returns false, E Error('E:<slot>'). '=M' in the plan also makes Start send the Message "prime" first.
// Expected text: err = error code and text of RunModal; t = trace; rows = codes in "MX Row" afterwards; g = the page's global G.
// Trace: hd = the handler ran; m[..] = the MessageHandler got that text; <page>.<source>(<value>) = one trigger or subscriber.
//   Page: H the host page, A the ListPart, B the CardPart.
//   Source: q OnQueryClosePage of the page, qx of the extension in the page's app, qy of the extension in this app, qe and qf the two
//   OnQueryClosePageEvent subscribers; c, cx, cy, ce, cf the same for OnClosePage. The value of q, qx, qy is the CloseAction;
//   the value of qe, qf is AllowClose (1 true, 0 false).
// Not measured: a handler that raises from a page action; a page with no source row; a third part; a subscriber that refuses or raises.

codeunit 55406 "MX Close Two Ext Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "MX Cfg";

    // CLAIM: Card, page variable: after the handler error all query-close triggers and subscribers run, then all close triggers and subscribers.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_CloseAllowed_AllCloseTriggersRun()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('');
        asserterror P.RunModal();
        Cfg.Caught();
        // g=0, here and in the other page variable cells: OnQueryClosePage and OnClosePage add to the global G, but G reads 0 after a
        // RunModal that ended in an error. See PageVarClearedTests.al: a failed RunModal clears the Page variable.
        Cfg.Finish('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) H.c H.cx H.cy H.ce H.cf|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card: OnQueryClosePage of the extension in the page's app returns false; every query-close trigger still runs, no close trigger runs, FormCloseNotAllowed.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_PageAppExtRefuses_CloseNotAllowed()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.qx=F');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1)|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card: OnQueryClosePage of the extension in the other app returns false; no close trigger runs, FormCloseNotAllowed.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_OtherAppExtRefuses_CloseNotAllowed()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.qy=F');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1)|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card: one extension returns false and the next one raises; the error arrives as an unhandled Message and no subscriber runs.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_PageAppExtRefusesOtherAppExtErrors_UnhandledMessage()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.qx=F;H.qy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=MissingUIHandler:Unhandled UI: Message E:H.qy|t=hd H.q(OK) H.qx(OK) H.qy(OK)|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card: the OnQueryClosePage of the extension in the page's app raises; the other app's extension and the subscribers are not asked.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_BothExtQueryCloseError_OtherAppExtNotAsked()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.qx=E;H.qy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=MissingUIHandler:Unhandled UI: Message E:H.qx|t=hd H.q(OK) H.qx(OK)|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card: a row written and committed in OnQueryClosePage stays although the trigger then raises.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_OtherAppExtQueryCloseCommitsThenErrors_RowStays()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.qy=WKE');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=MissingUIHandler:Unhandled UI: Message E:H.qy|t=hd H.q(OK) H.qx(OK) H.qy(OK)|rows=H.QY,PRE,|g=0', P.GetG());
    end;

    // CLAIM: Card: OnClosePage of the extension in the page's app raises; the other app's OnClosePage and the close subscribers do not run.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_BothExtOnCloseError_FirstErrorStopsRest()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.cx=E;H.cy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card: a row written and committed in OnClosePage stays although the trigger then raises; the close subscribers do not run.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure CardRunModal_HandlerError_OtherAppExtOnCloseCommitsThenErrors_RowStays()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.cy=WKE');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cy|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) H.c H.cx H.cy|rows=H.CY,PRE,|g=0', P.GetG());
    end;

    // CLAIM: Card with a MessageHandler: a Message and then an Error in OnQueryClosePage both reach the handler; RunModal ends with that error.
    [Test]
    [HandlerFunctions('Hdl,MH')]
    procedure CardRunModal_HandlerError_PageAppExtQueryCloseMessageThenError_HandlerGetsBoth()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.qx=ME');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=Dialog:E:H.qx|t=m[prime] hd H.q(OK) H.qx(OK) m[M:H.qx] m[E:H.qx]|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card with a MessageHandler: a Message in OnClosePage reaches the handler, the Error after it ends RunModal as a wrapped close error.
    [Test]
    [HandlerFunctions('Hdl,MH')]
    procedure CardRunModal_HandlerError_PageAppExtOnCloseMessageThenError_CloseErrorWrapped()
    var
        P: Page "MX C0";
    begin
        Cfg.Start('H.cx=ME');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=m[prime] hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx]|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card, static Page.RunModal with its result assigned: the triggers get LookupCancel and all of them run.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure StaticCardRunModal_HandlerError_CloseAllowed_AskedWithLookupCancel()
    var
        P: Page "MX C0";
        Act: Action;
    begin
        Cfg.Start('');
        asserterror Act := Page.RunModal(Page::"MX C0");
        Cfg.Caught();
        // The static Page.RunModal has no page variable to read G from: -1 is passed through and checks nothing.
        Cfg.Finish('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qy(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.cy H.ce H.cf|rows=|g=-1', -1);
    end;

    // CLAIM: Card, static Page.RunModal: OnClosePage of the other app's extension raises; the close subscribers do not run.
    [Test]
    [HandlerFunctions('Hdl')]
    procedure StaticCardRunModal_HandlerError_OtherAppExtOnCloseErrors_SubscribersSkipped()
    var
        P: Page "MX C0";
        Act: Action;
    begin
        Cfg.Start('H.cy=E');
        asserterror Act := Page.RunModal(Page::"MX C0");
        Cfg.Caught();
        // The static Page.RunModal has no page variable to read G from: -1 is passed through and checks nothing.
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cy|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qy(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.cy|rows=|g=-1', -1);
    end;

    // CLAIM: Card with two parts: query close asks the CardPart, the ListPart, then the host page; close runs in the same order.
    [Test]
    [HandlerFunctions('Hdl2')]
    procedure PartsRunModal_HandlerError_CloseAllowed_PartsBeforeHost()
    var
        P: Page "MX C2";
    begin
        Cfg.Start('');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qy(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qy(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) B.c B.cx B.cy B.ce B.cf A.c A.cx A.cy A.ce A.cf H.c H.cx H.cy H.ce H.cf|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card with two parts: an extension of the CardPart returns false; the ListPart and the host page are not asked.
    [Test]
    [HandlerFunctions('Hdl2')]
    procedure PartsRunModal_HandlerError_CardPartPageAppExtRefuses_OtherPagesNotAsked()
    var
        P: Page "MX C2";
    begin
        Cfg.Start('B.qx=F');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qy(None) B.qe(1) B.qf(1)|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card with two parts: the other app's OnQueryClosePage on the CardPart raises; its subscribers, the other pages and all close triggers do not run.
    [Test]
    [HandlerFunctions('Hdl2')]
    procedure PartsRunModal_HandlerError_CardPartOtherAppExtQueryCloseErrors_NothingElseRuns()
    var
        P: Page "MX C2";
    begin
        Cfg.Start('B.qy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=MissingUIHandler:Unhandled UI: Message E:B.qy|t=hd B.q(None) B.qx(None) B.qy(None)|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card with two parts: the other app's OnClosePage on the CardPart raises; only that part's close subscribers are skipped.
    [Test]
    [HandlerFunctions('Hdl2')]
    procedure PartsRunModal_HandlerError_CardPartOtherAppExtOnCloseErrors_OtherPagesClose()
    var
        P: Page "MX C2";
    begin
        Cfg.Start('B.cy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cy|t=hd B.q(None) B.qx(None) B.qy(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qy(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) B.c B.cx B.cy A.c A.cx A.cy A.ce A.cf H.c H.cx H.cy H.ce H.cf|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card with two parts: the other app's OnClosePage on the ListPart raises; only that part's close subscribers are skipped.
    [Test]
    [HandlerFunctions('Hdl2')]
    procedure PartsRunModal_HandlerError_ListPartOtherAppExtOnCloseErrors_OtherPagesClose()
    var
        P: Page "MX C2";
    begin
        Cfg.Start('A.cy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cy|t=hd B.q(None) B.qx(None) B.qy(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qy(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) B.c B.cx B.cy B.ce B.cf A.c A.cx A.cy H.c H.cx H.cy H.ce H.cf|rows=|g=0', P.GetG());
    end;

    // CLAIM: Card with two parts: both CardPart extensions would raise in OnClosePage; the first error skips the other extension and that part's subscribers.
    [Test]
    [HandlerFunctions('Hdl2')]
    procedure PartsRunModal_HandlerError_CardPartBothExtOnCloseError_OtherPagesClose()
    var
        P: Page "MX C2";
    begin
        Cfg.Start('B.cx=E;B.cy=E');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qy(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qy(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.cy A.ce A.cf H.c H.cx H.cy H.ce H.cf|rows=|g=0', P.GetG());
    end;

    // CLAIM: List page, page variable: the triggers get OK and all of them run.
    [Test]
    [HandlerFunctions('HdlL')]
    procedure ListRunModal_HandlerError_CloseAllowed_AllCloseTriggersRun()
    var
        P: Page "MX L0";
    begin
        Cfg.Start('');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1) H.c H.cx H.cy H.ce H.cf|rows=|g=0', P.GetG());
    end;

    // CLAIM: List page: the other app's OnQueryClosePage returns false; no close trigger runs, FormCloseNotAllowed.
    [Test]
    [HandlerFunctions('HdlL')]
    procedure ListRunModal_HandlerError_OtherAppExtRefuses_CloseNotAllowed()
    var
        P: Page "MX L0";
    begin
        Cfg.Start('H.qy=F');
        asserterror P.RunModal();
        Cfg.Caught();
        Cfg.Finish('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qy(OK) H.qe(1) H.qf(1)|rows=|g=0', P.GetG());
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "MX C0")
    begin
        Cfg.Note('hd');
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl2(var TP: TestPage "MX C2")
    begin
        Cfg.Note('hd');
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure HdlL(var TP: TestPage "MX L0")
    begin
        Cfg.Note('hd');
        Error('HERR');
    end;

    [MessageHandler]
    procedure MH(Msg: Text[1024])
    begin
        Cfg.Note('m[' + Msg + ']');
    end;
}
