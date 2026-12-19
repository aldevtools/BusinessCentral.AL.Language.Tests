// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in ModalCloseEventsFixtures.al, ModalCloseEventsSubs.al, ModalCloseEventsListObjects.al
//   (names start with LT MX): trace codeunits, host pages, part pages, page extensions, event subscribers
// Probe: from al-runner issue 6924, runner pull request 10934 (modal handler error close, review round 4, HIGH 1 and HIGH 2). Steps, not the
//   product: each fact (part count 0 to 3, part trigger, OnQueryClosePageEvent and OnClosePageEvent subscribers, page extension triggers, part
//   kind, host trigger, host subscriber, host extension, host page type, close action of the handler, run form, who refuses) is varied once
//   against a base (Card host with OnQueryClosePage and OnClosePage, two ListParts with both triggers), plus the crossings that show two
//   facts do not depend on each other: subscriber and extension against every run form, subscriber against a refusal at each place, a List
//   host against the part facts, a List host with 0 to 3 parts against all forms.
// Area: the order of OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent and the page extension triggers of a host and
//   its parts when a modal handler closes the page, raises an error, or answers through a typed Response.
// What BC did (identical on 27.5, 28.5 and 29.0 in every cell):
//   - Query phase: the parts are asked last declared first, the host last. Per element: OnQueryClosePage (a part gets CloseAction None, the
//     host gets the close action of the run), then the extension trigger, then the OnQueryClosePageEvent subscribers (AllowClose arrives Yes
//     even when the trigger returned false). Close phase, same order: OnClosePage, extension OnClosePage, OnClosePageEvent subscribers.
//     A part without a trigger but with a subscriber runs its events in the same slot. Parts of both kinds (ListPart, CardPart) and 0 to 3 parts.
//   - The handler error (Error in a TestPage handler) closes the page through the same walk: the host action is OK, or LookupCancel in a
//     lookup run form (LookupMode(true), Page.RunModal as an Action in a lookup form). A refusal (trigger returns false, subscriber sets
//     AllowClose false) stops the query phase after that element's own events; the error text is 'The page cannot be closed at this time.',
//     code FormCloseNotAllowed. A refused OK close without an error runs the whole query walk twice and the action is None; in a lookup form the
//     host action of the second walk is LookupCancel (List host: 'Page.q(OK)' or 'Page.q(LookupOK)' then the same parts then 'Page.q(LookupCancel)').
//   - A typed handler (var Page; var Response: Action) does not run the page at all: no OnOpenPage, no close trigger, no event, for Cancel,
//     LookupOK and LookupCancel, in the variable and the static form, with and without parts (the trace is empty, the action is the Response).
//   - A TestPage handler that calls OK() in a lookup run form returns LookupOK; the host action in the query phase is LookupOK.
//   - A List host (with a source table) behaves like the Card host in every cell; so does a Field.Lookup of a header card (OK: the same
//     walk, LookupOK).
//   - Not measurable: a typed handler on Field.Lookup raises a CLR TargetParameterCountException on all three versions.
//   - A List host (own source table) with a TestPage handler OK() in a run form of lookup mode: the call fails with 'The built-in action = OK
//     is not found on the page' for host pages whose parts use the host's own table; not measured further.
// BC versions: 27.5, 28.5, 29.0

codeunit 75576 "LT MX Close Events A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // CLAIM: host TNN with parts LTNN; Ok VarAct -> act=OK trace=1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk0')]
    procedure HTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H0";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN; Cancel VarAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa0')]
    procedure HTNN_LTNN_Cancel_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H0";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN; Err VarPlain -> run|code=Dialog trace=1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr0')]
    procedure HTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H0";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE; Ok VarAct -> act=OK trace=1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HOk1')]
    procedure HTNN_LTNE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H1";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE; Err VarPlain -> run|code=Dialog trace=1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr1')]
    procedure HTNN_LTNE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H1";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN; Ok VarAct -> act=OK trace=1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk2')]
    procedure HTNN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H2";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN; Err VarPlain -> run|code=Dialog trace=1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr2')]
    procedure HTNN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H2";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Ok VarAct -> act=OK trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HOk3')]
    procedure HTNN_LTBE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Err VarPlain -> run|code=Dialog trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr3')]
    procedure HTNN_LTBE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Ok VarAct -> act=OK trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HOk4')]
    procedure HTNN_LTQN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Err VarPlain -> run|code=Dialog trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr4')]
    procedure HTNN_LTQN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQE; Ok VarAct -> act=OK trace=1LTQE.q(None)|1LTQE.xq(None)|1LTQE.qe(Yes)|H.q(OK)|1LTQE.c|1LTQE.xc|H.c
    [Test]
    [HandlerFunctions('HOk5')]
    procedure HTNN_LTQE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H5";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTQE.q(None)|1LTQE.xq(None)|1LTQE.qe(Yes)|H.q(OK)|1LTQE.c|1LTQE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQE; Err VarPlain -> run|code=Dialog trace=1LTQE.q(None)|1LTQE.xq(None)|1LTQE.qe(Yes)|H.q(OK)|1LTQE.c|1LTQE.xc|H.c
    [Test]
    [HandlerFunctions('HEr5')]
    procedure HTNN_LTQE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H5";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQE.q(None)|1LTQE.xq(None)|1LTQE.qe(Yes)|H.q(OK)|1LTQE.c|1LTQE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN; Ok VarAct -> act=OK trace=1LTCN.q(None)|H.q(OK)|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HOk6')]
    procedure HTNN_LTCN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H6";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTCN.q(None)|H.q(OK)|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN; Err VarPlain -> run|code=Dialog trace=1LTCN.q(None)|H.q(OK)|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HEr6')]
    procedure HTNN_LTCN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H6";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTCN.q(None)|H.q(OK)|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCE; Ok VarAct -> act=OK trace=1LTCE.q(None)|1LTCE.xq(None)|H.q(OK)|1LTCE.c|1LTCE.xc|1LTCE.ce|H.c
    [Test]
    [HandlerFunctions('HOk7')]
    procedure HTNN_LTCE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H7";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTCE.q(None)|1LTCE.xq(None)|H.q(OK)|1LTCE.c|1LTCE.xc|1LTCE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCE; Err VarPlain -> run|code=Dialog trace=1LTCE.q(None)|1LTCE.xq(None)|H.q(OK)|1LTCE.c|1LTCE.xc|1LTCE.ce|H.c
    [Test]
    [HandlerFunctions('HEr7')]
    procedure HTNN_LTCE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H7";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTCE.q(None)|1LTCE.xq(None)|H.q(OK)|1LTCE.c|1LTCE.xc|1LTCE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNN; Ok VarAct -> act=OK trace=H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HOk8')]
    procedure HTNN_LUNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H8";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNN; Err VarPlain -> run|code=Dialog trace=H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HEr8')]
    procedure HTNN_LUNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H8";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNE; Ok VarAct -> act=OK trace=1LUNE.xq(None)|H.q(OK)|1LUNE.xc|H.c
    [Test]
    [HandlerFunctions('HOk9')]
    procedure HTNN_LUNE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H9";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LUNE.xq(None)|H.q(OK)|1LUNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNE; Err VarPlain -> run|code=Dialog trace=1LUNE.xq(None)|H.q(OK)|1LUNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr9')]
    procedure HTNN_LUNE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H9";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUNE.xq(None)|H.q(OK)|1LUNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN; Ok VarAct -> act=OK trace=1LUBN.qe(Yes)|H.q(OK)|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk10')]
    procedure HTNN_LUBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H10";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LUBN.qe(Yes)|H.q(OK)|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN; Err VarPlain -> run|code=Dialog trace=1LUBN.qe(Yes)|H.q(OK)|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr10')]
    procedure HTNN_LUBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H10";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUBN.qe(Yes)|H.q(OK)|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBE; Ok VarAct -> act=OK trace=1LUBE.xq(None)|1LUBE.qe(Yes)|H.q(OK)|1LUBE.xc|1LUBE.ce|H.c
    [Test]
    [HandlerFunctions('HOk11')]
    procedure HTNN_LUBE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H11";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LUBE.xq(None)|1LUBE.qe(Yes)|H.q(OK)|1LUBE.xc|1LUBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBE; Err VarPlain -> run|code=Dialog trace=1LUBE.xq(None)|1LUBE.qe(Yes)|H.q(OK)|1LUBE.xc|1LUBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr11')]
    procedure HTNN_LUBE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H11";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUBE.xq(None)|1LUBE.qe(Yes)|H.q(OK)|1LUBE.xc|1LUBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUQN; Ok VarAct -> act=OK trace=1LUQN.qe(Yes)|H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HOk12')]
    procedure HTNN_LUQN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H12";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LUQN.qe(Yes)|H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUQN; Err VarPlain -> run|code=Dialog trace=1LUQN.qe(Yes)|H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HEr12')]
    procedure HTNN_LUQN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H12";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUQN.qe(Yes)|H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUQE; Ok VarAct -> act=OK trace=1LUQE.xq(None)|1LUQE.qe(Yes)|H.q(OK)|1LUQE.xc|H.c
    [Test]
    [HandlerFunctions('HOk13')]
    procedure HTNN_LUQE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H13";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LUQE.xq(None)|1LUQE.qe(Yes)|H.q(OK)|1LUQE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUQE; Err VarPlain -> run|code=Dialog trace=1LUQE.xq(None)|1LUQE.qe(Yes)|H.q(OK)|1LUQE.xc|H.c
    [Test]
    [HandlerFunctions('HEr13')]
    procedure HTNN_LUQE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H13";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUQE.xq(None)|1LUQE.qe(Yes)|H.q(OK)|1LUQE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUCN; Ok VarAct -> act=OK trace=H.q(OK)|1LUCN.ce|H.c
    [Test]
    [HandlerFunctions('HOk14')]
    procedure HTNN_LUCN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H14";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.q(OK)|1LUCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUCN; Err VarPlain -> run|code=Dialog trace=H.q(OK)|1LUCN.ce|H.c
    [Test]
    [HandlerFunctions('HEr14')]
    procedure HTNN_LUCN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H14";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.q(OK)|1LUCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUCE; Ok VarAct -> act=OK trace=1LUCE.xq(None)|H.q(OK)|1LUCE.xc|1LUCE.ce|H.c
    [Test]
    [HandlerFunctions('HOk15')]
    procedure HTNN_LUCE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H15";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LUCE.xq(None)|H.q(OK)|1LUCE.xc|1LUCE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUCE; Err VarPlain -> run|code=Dialog trace=1LUCE.xq(None)|H.q(OK)|1LUCE.xc|1LUCE.ce|H.c
    [Test]
    [HandlerFunctions('HEr15')]
    procedure HTNN_LUCE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H15";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUCE.xq(None)|H.q(OK)|1LUCE.xc|1LUCE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KTNN; Ok VarAct -> act=OK trace=1KTNN.q(None)|H.q(OK)|1KTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk16')]
    procedure HTNN_KTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H16";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1KTNN.q(None)|H.q(OK)|1KTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KTNN; Err VarPlain -> run|code=Dialog trace=1KTNN.q(None)|H.q(OK)|1KTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr16')]
    procedure HTNN_KTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H16";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1KTNN.q(None)|H.q(OK)|1KTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KTBN; Ok VarAct -> act=OK trace=1KTBN.q(None)|1KTBN.qe(Yes)|H.q(OK)|1KTBN.c|1KTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk18')]
    procedure HTNN_KTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H18";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1KTBN.q(None)|1KTBN.qe(Yes)|H.q(OK)|1KTBN.c|1KTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KTBN; Err VarPlain -> run|code=Dialog trace=1KTBN.q(None)|1KTBN.qe(Yes)|H.q(OK)|1KTBN.c|1KTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr18')]
    procedure HTNN_KTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H18";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1KTBN.q(None)|1KTBN.qe(Yes)|H.q(OK)|1KTBN.c|1KTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KUBN; Ok VarAct -> act=OK trace=1KUBN.qe(Yes)|H.q(OK)|1KUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk26')]
    procedure HTNN_KUBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H26";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1KUBN.qe(Yes)|H.q(OK)|1KUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KUBN; Err VarPlain -> run|code=Dialog trace=1KUBN.qe(Yes)|H.q(OK)|1KUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr26')]
    procedure HTNN_KUBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H26";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1KUBN.qe(Yes)|H.q(OK)|1KUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Cancel VarAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa32')]
    procedure HTNN_LTNN_LTNN_Cancel_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTBN; Ok VarAct -> act=OK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk33')]
    procedure HTNN_LTNN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H33";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr33')]
    procedure HTNN_LTNN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H33";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LUNN; Ok VarAct -> act=OK trace=1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk34')]
    procedure HTNN_LTNN_LUNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H34";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LUNN; Err VarPlain -> run|code=Dialog trace=1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr34')]
    procedure HTNN_LTNN_LUNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H34";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LUBN; Ok VarAct -> act=OK trace=2LUBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LUBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk35')]
    procedure HTNN_LTNN_LUBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H35";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LUBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LUBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LUBN; Err VarPlain -> run|code=Dialog trace=2LUBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LUBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr35')]
    procedure HTNN_LTNN_LUBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H35";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LUBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LUBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNE; Ok VarAct -> act=OK trace=2LTNE.q(None)|2LTNE.xq(None)|1LTNN.q(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk36')]
    procedure HTNN_LTNN_LTNE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H36";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNE.q(None)|2LTNE.xq(None)|1LTNN.q(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNE; Err VarPlain -> run|code=Dialog trace=2LTNE.q(None)|2LTNE.xq(None)|1LTNN.q(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr36')]
    procedure HTNN_LTNN_LTNE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H36";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNE.q(None)|2LTNE.xq(None)|1LTNN.q(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTNN.c|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk38')]
    procedure HTNN_LTBN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H38";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTNN.c|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTNN.c|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr38')]
    procedure HTNN_LTBN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H38";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTNN.c|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Ok VarAct -> act=OK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk39')]
    procedure HTNN_LTBN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|H.q(OK)|2LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk44')]
    procedure HTNN_LUNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H44";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|H.q(OK)|2LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|H.q(OK)|2LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr44')]
    procedure HTNN_LUNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H44";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|H.q(OK)|2LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNN,LUNN; Ok VarAct -> act=OK trace=H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HOk46')]
    procedure HTNN_LUNN_LUNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H46";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUNN,LUNN; Err VarPlain -> run|code=Dialog trace=H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HEr46')]
    procedure HTNN_LUNN_LUNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H46";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|2LTNN.c|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk50')]
    procedure HTNN_LUBN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H50";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|2LTNN.c|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|2LTNN.c|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr50')]
    procedure HTNN_LUBN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H50";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|2LTNN.c|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LUBN; Ok VarAct -> act=OK trace=2LUBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LUBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk53')]
    procedure HTNN_LUBN_LUBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H53";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LUBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LUBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LUBN; Err VarPlain -> run|code=Dialog trace=2LUBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LUBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr53')]
    procedure HTNN_LUBN_LUBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H53";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LUBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LUBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HOk56')]
    procedure HTNN_LTNE_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H56";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr56')]
    procedure HTNN_LTNE_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H56";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNE; Ok VarAct -> act=OK trace=2LTNE.q(None)|2LTNE.xq(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HOk60')]
    procedure HTNN_LTNE_LTNE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H60";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNE.q(None)|2LTNE.xq(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNE; Err VarPlain -> run|code=Dialog trace=2LTNE.q(None)|2LTNE.xq(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr60')]
    procedure HTNN_LTNE_LTNE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H60";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNE.q(None)|2LTNE.xq(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNE.c|2LTNE.xc|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE,LTBE; Ok VarAct -> act=OK trace=2LTBE.q(None)|2LTBE.xq(None)|2LTBE.qe(Yes)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|2LTBE.c|2LTBE.xc|2LTBE.ce|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HOk67')]
    procedure HTNN_LTBE_LTBE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H67";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBE.q(None)|2LTBE.xq(None)|2LTBE.qe(Yes)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|2LTBE.c|2LTBE.xc|2LTBE.ce|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE,LTBE; Err VarPlain -> run|code=Dialog trace=2LTBE.q(None)|2LTBE.xq(None)|2LTBE.qe(Yes)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|2LTBE.c|2LTBE.xc|2LTBE.ce|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr67')]
    procedure HTNN_LTBE_LTBE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H67";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBE.q(None)|2LTBE.xq(None)|2LTBE.qe(Yes)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|2LTBE.c|2LTBE.xc|2LTBE.ce|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN,LTQN; Ok VarAct -> act=OK trace=2LTQN.q(None)|2LTQN.qe(Yes)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTQN.c|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HOk68')]
    procedure HTNN_LTQN_LTQN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H68";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTQN.q(None)|2LTQN.qe(Yes)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTQN.c|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN,LTQN; Err VarPlain -> run|code=Dialog trace=2LTQN.q(None)|2LTQN.qe(Yes)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTQN.c|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr68')]
    procedure HTNN_LTQN_LTQN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H68";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTQN.q(None)|2LTQN.qe(Yes)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTQN.c|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN,LTCN; Ok VarAct -> act=OK trace=2LTCN.q(None)|1LTCN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HOk69')]
    procedure HTNN_LTCN_LTCN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H69";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTCN.q(None)|1LTCN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN,LTCN; Err VarPlain -> run|code=Dialog trace=2LTCN.q(None)|1LTCN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HEr69')]
    procedure HTNN_LTCN_LTCN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H69";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTCN.q(None)|1LTCN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTNN.c|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HOk70')]
    procedure HTNN_LTQN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H70";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTNN.c|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTNN.c|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr70')]
    procedure HTNN_LTQN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H70";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|2LTNN.c|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTQN; Ok VarAct -> act=OK trace=2LTQN.q(None)|2LTQN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTQN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk71')]
    procedure HTNN_LTNN_LTQN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H71";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTQN.q(None)|2LTQN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTQN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTQN; Err VarPlain -> run|code=Dialog trace=2LTQN.q(None)|2LTQN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTQN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr71')]
    procedure HTNN_LTNN_LTQN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H71";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTQN.q(None)|2LTQN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTQN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTCN.q(None)|H.q(OK)|2LTNN.c|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HOk72')]
    procedure HTNN_LTCN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H72";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTCN.q(None)|H.q(OK)|2LTNN.c|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTCN.q(None)|H.q(OK)|2LTNN.c|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HEr72')]
    procedure HTNN_LTCN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H72";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTCN.q(None)|H.q(OK)|2LTNN.c|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTCN; Ok VarAct -> act=OK trace=2LTCN.q(None)|1LTNN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk73')]
    procedure HTNN_LTNN_LTCN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H73";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTCN.q(None)|1LTNN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTCN; Err VarPlain -> run|code=Dialog trace=2LTCN.q(None)|1LTNN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr73')]
    procedure HTNN_LTNN_LTCN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H73";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTCN.q(None)|1LTNN.q(None)|H.q(OK)|2LTCN.c|2LTCN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,KTNN; Ok VarAct -> act=OK trace=2KTNN.q(None)|1LTNN.q(None)|H.q(OK)|2KTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk78')]
    procedure HTNN_LTNN_KTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H78";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2KTNN.q(None)|1LTNN.q(None)|H.q(OK)|2KTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,KTNN; Err VarPlain -> run|code=Dialog trace=2KTNN.q(None)|1LTNN.q(None)|H.q(OK)|2KTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr78')]
    procedure HTNN_LTNN_KTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H78";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2KTNN.q(None)|1LTNN.q(None)|H.q(OK)|2KTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KTNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1KTNN.q(None)|H.q(OK)|2LTNN.c|1KTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk79')]
    procedure HTNN_KTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H79";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1KTNN.q(None)|H.q(OK)|2LTNN.c|1KTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts KTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1KTNN.q(None)|H.q(OK)|2LTNN.c|1KTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr79')]
    procedure HTNN_KTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H79";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1KTNN.q(None)|H.q(OK)|2LTNN.c|1KTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Ok VarAct -> act=OK trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk80')]
    procedure HTNN_LTNN_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Cancel VarAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa80')]
    procedure HTNN_LTNN_LTNN_LTNN_Cancel_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTBN,LTNN; Ok VarAct -> act=OK trace=3LTNN.q(None)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTBN.c|2LTBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk84')]
    procedure HTNN_LTNN_LTBN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H84";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '3LTNN.q(None)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTBN.c|2LTBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTBN,LTNN; Err VarPlain -> run|code=Dialog trace=3LTNN.q(None)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTBN.c|2LTBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr84')]
    procedure HTNN_LTNN_LTBN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H84";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTBN.c|2LTBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN,LTBN; Ok VarAct -> act=OK trace=3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk101')]
    procedure HTNN_LTBN_LTBN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H101";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr101')]
    procedure HTNN_LTBN_LTBN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H101";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTNN,LTNN; Ok VarAct -> act=OK trace=3LTNN.q(None)|2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|3LTNN.c|2LTNN.c|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk128')]
    procedure HTNN_LUBN_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H128";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|3LTNN.c|2LTNN.c|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|3LTNN.c|2LTNN.c|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr128')]
    procedure HTNN_LUBN_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H128";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|3LTNN.c|2LTNN.c|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTBE; Ok VarAct -> act=OK trace=3LTBE.q(None)|3LTBE.xq(None)|3LTBE.qe(Yes)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTBE.c|3LTBE.xc|3LTBE.ce|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk150')]
    procedure HTNN_LTNN_LTNN_LTBE_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H150";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '3LTBE.q(None)|3LTBE.xq(None)|3LTBE.qe(Yes)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTBE.c|3LTBE.xc|3LTBE.ce|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTBE; Err VarPlain -> run|code=Dialog trace=3LTBE.q(None)|3LTBE.xq(None)|3LTBE.qe(Yes)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTBE.c|3LTBE.xc|3LTBE.ce|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr150')]
    procedure HTNN_LTNN_LTNN_LTBE_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H150";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTBE.q(None)|3LTBE.xq(None)|3LTBE.qe(Yes)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTBE.c|3LTBE.xc|3LTBE.ce|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TBN with parts LTNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.c|H.ce
    [Test]
    [HandlerFunctions('HOk158')]
    procedure HTBN_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H158";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host TBN with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.c|H.ce
    [Test]
    [HandlerFunctions('HEr158')]
    procedure HTBN_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H158";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host TBN with parts LTBN,LTBN; Ok VarAct -> act=OK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.ce
    [Test]
    [HandlerFunctions('HOk161')]
    procedure HTBN_LTBN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H161";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host TBN with parts LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.ce
    [Test]
    [HandlerFunctions('HEr161')]
    procedure HTBN_LTBN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H161";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host UNN with parts LTNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTNN.q(None)|2LTNN.c|1LTNN.c
    [Test]
    [HandlerFunctions('HOk172')]
    procedure HUNN_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H172";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|2LTNN.c|1LTNN.c');
        Observer.Verify();
    end;

    // CLAIM: host UNN with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|2LTNN.c|1LTNN.c
    [Test]
    [HandlerFunctions('HEr172')]
    procedure HUNN_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H172";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|2LTNN.c|1LTNN.c');
        Observer.Verify();
    end;

    // CLAIM: host UNN with parts LTBN,LTBN; Ok VarAct -> act=OK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce
    [Test]
    [HandlerFunctions('HOk175')]
    procedure HUNN_LTBN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H175";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce');
        Observer.Verify();
    end;

    // CLAIM: host UNN with parts LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce
    [Test]
    [HandlerFunctions('HEr175')]
    procedure HUNN_LTBN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H175";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce');
        Observer.Verify();
    end;

    // CLAIM: host UBN with parts LTNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTNN.q(None)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.ce
    [Test]
    [HandlerFunctions('HOk186')]
    procedure HUBN_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H186";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host UBN with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.ce
    [Test]
    [HandlerFunctions('HEr186')]
    procedure HUBN_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H186";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.qe(Yes)|2LTNN.c|1LTNN.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host UBN with parts LTBN,LTBN; Ok VarAct -> act=OK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.ce
    [Test]
    [HandlerFunctions('HOk189')]
    procedure HUBN_LTBN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H189";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host UBN with parts LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.ce
    [Test]
    [HandlerFunctions('HEr189')]
    procedure HUBN_LTBN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H189";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.qe(Yes)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host TNE with parts LTNN,LTNN; Ok VarAct -> act=OK trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.xq(OK)|2LTNN.c|1LTNN.c|H.c|H.xc
    [Test]
    [HandlerFunctions('HOk200')]
    procedure HTNE_LTNN_LTNN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H200";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.xq(OK)|2LTNN.c|1LTNN.c|H.c|H.xc');
        Observer.Verify();
    end;

    // CLAIM: host TNE with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.xq(OK)|2LTNN.c|1LTNN.c|H.c|H.xc
    [Test]
    [HandlerFunctions('HEr200')]
    procedure HTNE_LTNN_LTNN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H200";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|H.xq(OK)|2LTNN.c|1LTNN.c|H.c|H.xc');
        Observer.Verify();
    end;

    // CLAIM: host TNE with parts LTBN,LTBN; Ok VarAct -> act=OK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.xq(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.xc
    [Test]
    [HandlerFunctions('HOk203')]
    procedure HTNE_LTBN_LTBN_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H203";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.xq(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.xc');
        Observer.Verify();
    end;

    // CLAIM: host TNE with parts LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.xq(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.xc
    [Test]
    [HandlerFunctions('HEr203')]
    procedure HTNE_LTBN_LTBN_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H203";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|H.xq(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c|H.xc');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Ok VarAct -> act=OK trace=H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HOk212')]
    procedure HTNN_P0_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H212";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Cancel VarAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa212')]
    procedure HTNN_P0_Cancel_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H212";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Err VarPlain -> run|code=Dialog trace=H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HEr212')]
    procedure HTNN_P0_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H212";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TBN with parts ; Ok VarAct -> act=OK trace=H.q(OK)|H.qe(Yes)|H.c|H.ce
    [Test]
    [HandlerFunctions('HOk213')]
    procedure HTBN_P0_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H213";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.q(OK)|H.qe(Yes)|H.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host TBN with parts ; Err VarPlain -> run|code=Dialog trace=H.q(OK)|H.qe(Yes)|H.c|H.ce
    [Test]
    [HandlerFunctions('HEr213')]
    procedure HTBN_P0_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H213";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.q(OK)|H.qe(Yes)|H.c|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host UNN with parts ; Ok VarAct -> act=OK trace=
    [Test]
    [HandlerFunctions('HOk214')]
    procedure HUNN_P0_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H214";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host UNN with parts ; Err VarPlain -> run|code=Dialog trace=
    [Test]
    [HandlerFunctions('HEr214')]
    procedure HUNN_P0_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H214";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host UBN with parts ; Ok VarAct -> act=OK trace=H.qe(Yes)|H.ce
    [Test]
    [HandlerFunctions('HOk215')]
    procedure HUBN_P0_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H215";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.qe(Yes)|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host UBN with parts ; Err VarPlain -> run|code=Dialog trace=H.qe(Yes)|H.ce
    [Test]
    [HandlerFunctions('HEr215')]
    procedure HUBN_P0_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H215";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.qe(Yes)|H.ce');
        Observer.Verify();
    end;

    // CLAIM: host TNE with parts ; Ok VarAct -> act=OK trace=H.q(OK)|H.xq(OK)|H.c|H.xc
    [Test]
    [HandlerFunctions('HOk216')]
    procedure HTNE_P0_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H216";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.q(OK)|H.xq(OK)|H.c|H.xc');
        Observer.Verify();
    end;

    // CLAIM: host TNE with parts ; Err VarPlain -> run|code=Dialog trace=H.q(OK)|H.xq(OK)|H.c|H.xc
    [Test]
    [HandlerFunctions('HEr216')]
    procedure HTNE_P0_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H216";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.q(OK)|H.xq(OK)|H.c|H.xc');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct -> act=OK trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk217')]
    procedure HTNN_LTNN_LTNN_O_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Cancel VarAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa217')]
    procedure HTNN_LTNN_LTNN_O_Cancel_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Ok VarAct -> act=OK trace=H.o|H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HOk218')]
    procedure HTNN_P0_O_Ok_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'H.o|H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Cancel VarAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa218')]
    procedure HTNN_P0_O_Cancel_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Err VarPlain -> run|code=Dialog trace=H.o|H.q(OK)|H.c
    [Test]
    [HandlerFunctions('HEr218')]
    procedure HTNN_P0_O_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|H.q(OK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr219')]
    procedure HTNN_LTNN_LTNN_LST_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H219";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNN; Err VarPlain -> run|code=Dialog trace=2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr221')]
    procedure HTNN_LTNE_LTNN_LST_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H221";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(OK)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_VarPlain()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN; Err VarAct -> run|code=Dialog trace=1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr0')]
    procedure HTNN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H0";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTNN.q(None)|H.q(OK)|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN; Err VarAct -> run|code=Dialog trace=1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr2')]
    procedure HTNN_LTBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H2";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Err VarAct -> run|code=Dialog trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr3')]
    procedure HTNN_LTBE_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Err VarLookupStmt -> run|code=Dialog trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupCancel)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr3')]
    procedure HTNN_LTBE_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupCancel)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Err VarLookupAct -> run|code=Dialog trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupCancel)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr3')]
    procedure HTNN_LTBE_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupCancel)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Err StaticStmt -> run|code=Dialog trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr3')]
    procedure HTNN_LTBE_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H3");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE; Err StaticAct -> run|code=Dialog trace=1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupCancel)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HEr3')]
    procedure HTNN_LTBE_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H3";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H3");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupCancel)|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Err VarAct -> run|code=Dialog trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr4')]
    procedure HTNN_LTQN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Err VarLookupStmt -> run|code=Dialog trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(LookupCancel)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr4')]
    procedure HTNN_LTQN_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(LookupCancel)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Err VarLookupAct -> run|code=Dialog trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(LookupCancel)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr4')]
    procedure HTNN_LTQN_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(LookupCancel)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Err StaticStmt -> run|code=Dialog trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr4')]
    procedure HTNN_LTQN_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H4");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(OK)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTQN; Err StaticAct -> run|code=Dialog trace=1LTQN.q(None)|1LTQN.qe(Yes)|H.q(LookupCancel)|1LTQN.c|H.c
    [Test]
    [HandlerFunctions('HEr4')]
    procedure HTNN_LTQN_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H4";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H4");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTQN.q(None)|1LTQN.qe(Yes)|H.q(LookupCancel)|1LTQN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTCN; Err VarAct -> run|code=Dialog trace=1LTCN.q(None)|H.q(OK)|1LTCN.c|1LTCN.ce|H.c
    [Test]
    [HandlerFunctions('HEr6')]
    procedure HTNN_LTCN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H6";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LTCN.q(None)|H.q(OK)|1LTCN.c|1LTCN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN; Err VarAct -> run|code=Dialog trace=1LUBN.qe(Yes)|H.q(OK)|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr10')]
    procedure HTNN_LUBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H10";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '1LUBN.qe(Yes)|H.q(OK)|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarAct -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarLookupStmt -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarLookupAct -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err StaticStmt -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H32");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err StaticAct -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H32");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTBN; Err VarAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr33')]
    procedure HTNN_LTNN_LTBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H33";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LUBN; Err VarAct -> run|code=Dialog trace=2LUBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LUBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr35')]
    procedure HTNN_LTNN_LUBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H35";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LUBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|2LUBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTNN; Err VarAct -> run|code=Dialog trace=2LTNN.q(None)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTNN.c|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr38')]
    procedure HTNN_LTBN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H38";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTNN.c|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarLookupStmt -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarLookupAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err StaticStmt -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H39");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err StaticAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H39");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTNN; Err VarAct -> run|code=Dialog trace=2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|2LTNN.c|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr50')]
    procedure HTNN_LUBN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H50";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|2LTNN.c|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarLookupStmt -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarLookupAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err StaticStmt -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H51");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err StaticAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H51");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LUBN; Err VarAct -> run|code=Dialog trace=2LUBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LUBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr53')]
    procedure HTNN_LUBN_LUBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H53";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LUBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LUBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarAct -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarLookupStmt -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarLookupAct -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err StaticStmt -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H80");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err StaticAct -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|3LTNN.c|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H80");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|3LTNN.c|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTBN,LTNN; Err VarAct -> run|code=Dialog trace=3LTNN.q(None)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTBN.c|2LTBN.ce|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr84')]
    procedure HTNN_LTNN_LTBN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H84";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTNN.q(None)|H.q(OK)|3LTNN.c|2LTBN.c|2LTBN.ce|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN,LTBN; Err VarAct -> run|code=Dialog trace=3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr101')]
    procedure HTNN_LTBN_LTBN_LTBN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H101";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTNN,LTNN; Err VarAct -> run|code=Dialog trace=3LTNN.q(None)|2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|3LTNN.c|2LTNN.c|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr128')]
    procedure HTNN_LUBN_LTNN_LTNN_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H128";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LUBN.qe(Yes)|H.q(OK)|3LTNN.c|2LTNN.c|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarAct -> run|code=Dialog trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarLookupStmt -> run|code=Dialog trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarLookupAct -> run|code=Dialog trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err StaticStmt -> run|code=Dialog trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Page.RunModal(Page::"LT MX H217");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err StaticAct -> run|code=Dialog trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H217");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarLookupStmt -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr219')]
    procedure HTNN_LTNN_LTNN_LST_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H219";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err StaticAct -> run|code=Dialog trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HEr219')]
    procedure HTNN_LTNN_LTNN_LST_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H219";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H219");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupCancel)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarLookupStmt -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err StaticAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H220");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarLookupStmt -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err StaticAct -> run|code=Dialog trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H222");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupCancel)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarLookupAct -> act=LookupOK trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupOK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk217')]
    procedure HTNN_LTNN_LTNN_O_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(LookupOK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Cancel VarLookupAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa217')]
    procedure HTNN_LTNN_LTNN_O_Cancel_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Lo VarLookupAct -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLo217')]
    procedure HTNN_LTNN_LTNN_O_Lo_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Lc VarLookupAct -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLc217')]
    procedure HTNN_LTNN_LTNN_O_Lc_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Lo StaticAct -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLo217')]
    procedure HTNN_LTNN_LTNN_O_Lo_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H217");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Lc StaticAct -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLc217')]
    procedure HTNN_LTNN_LTNN_O_Lc_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H217");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Ok VarLookupAct -> act=LookupOK trace=H.o|H.q(LookupOK)|H.c
    [Test]
    [HandlerFunctions('HOk218')]
    procedure HTNN_P0_O_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'H.o|H.q(LookupOK)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Cancel VarLookupAct -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCa218')]
    procedure HTNN_P0_O_Cancel_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Err VarLookupStmt -> run|code=Dialog trace=H.o|H.q(LookupCancel)|H.c
    [Test]
    [HandlerFunctions('HEr218')]
    procedure HTNN_P0_O_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H.o|H.q(LookupCancel)|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Lo VarLookupAct -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLo218')]
    procedure HTNN_P0_O_Lo_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Lc VarLookupAct -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLc218')]
    procedure HTNN_P0_O_Lc_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Lo StaticAct -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLo218')]
    procedure HTNN_P0_O_Lo_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H218");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts ; Lc StaticAct -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLc218')]
    procedure HTNN_P0_O_Lc_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H218";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H218");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarLookupAct -> act=LookupOK trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupOK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupOK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok StaticAct -> act=LookupOK trace=2LTNN.q(None)|1LTNN.q(None)|H.q(LookupOK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H32");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(LookupOK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok StaticStmt -> trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('', '');
        Page.RunModal(Page::"LT MX H32");
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.c|1LTNN.c|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Ok VarLookupAct -> act=LookupOK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk39')]
    procedure HTNN_LTBN_LTBN_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Ok StaticAct -> act=LookupOK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk39')]
    procedure HTNN_LTBN_LTBN_Ok_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H39");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Ok StaticStmt -> trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk39')]
    procedure HTNN_LTBN_LTBN_Ok_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '');
        Page.RunModal(Page::"LT MX H39");
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Ok VarLookupAct -> act=LookupOK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk51')]
    procedure HTNN_LUBN_LTBN_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Ok StaticAct -> act=LookupOK trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk51')]
    procedure HTNN_LUBN_LTBN_Ok_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H51");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(LookupOK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Ok StaticStmt -> trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk51')]
    procedure HTNN_LUBN_LTBN_Ok_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '');
        Page.RunModal(Page::"LT MX H51");
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)|2LTBN.c|2LTBN.ce|1LUBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE,LTNN; Ok VarLookupAct -> act=LookupOK trace=2LTNN.q(None)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupOK)|2LTNN.c|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HOk62')]
    procedure HTNN_LTBE_LTNN_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H62";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupOK)|2LTNN.c|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE,LTNN; Ok StaticAct -> act=LookupOK trace=2LTNN.q(None)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupOK)|2LTNN.c|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HOk62')]
    procedure HTNN_LTBE_LTNN_Ok_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H62";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H62");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '2LTNN.q(None)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(LookupOK)|2LTNN.c|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBE,LTNN; Ok StaticStmt -> trace=2LTNN.q(None)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|2LTNN.c|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c
    [Test]
    [HandlerFunctions('HOk62')]
    procedure HTNN_LTBE_LTNN_Ok_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H62";
        Act: Action;
    begin

        T.Reset('', '');
        Page.RunModal(Page::"LT MX H62");
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2LTNN.q(None)|1LTBE.q(None)|1LTBE.xq(None)|1LTBE.qe(Yes)|H.q(OK)|2LTNN.c|1LTBE.c|1LTBE.xc|1LTBE.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN,LTBN; Ok VarLookupAct -> act=LookupOK trace=3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk101')]
    procedure HTNN_LTBN_LTBN_LTBN_Ok_VarLookupAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H101";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN,LTBN; Ok StaticAct -> act=LookupOK trace=3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk101')]
    procedure HTNN_LTBN_LTBN_LTBN_Ok_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H101";
        Act: Action;
    begin

        T.Reset('', '');
        Act := Page.RunModal(Page::"LT MX H101");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupOK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN,LTBN; Ok StaticStmt -> trace=3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c
    [Test]
    [HandlerFunctions('HOk101')]
    procedure HTNN_LTBN_LTBN_LTBN_Ok_StaticStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H101";
        Act: Action;
    begin

        T.Reset('', '');
        Page.RunModal(Page::"LT MX H101");
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '3LTBN.q(None)|3LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)|3LTBN.c|3LTBN.ce|2LTBN.c|2LTBN.ce|1LTBN.c|1LTBN.ce|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarLookupStmt ; refuse H -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarLookupStmt_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('H', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(LookupCancel)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarLookupStmt ; refuse 1LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarLookupStmt_R1LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('1LTBN', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarLookupStmt ; veto 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarLookupStmt_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNN; Err VarLookupStmt -> run|code=Dialog trace=2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(LookupCancel)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr221')]
    procedure HTNN_LTNE_LTNN_LST_Err_VarLookupStmt()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H221";
        Act: Action;
    begin

        T.Reset('', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(LookupCancel)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNN; Err StaticAct -> run|code=Dialog trace=2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(LookupCancel)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c
    [Test]
    [HandlerFunctions('HEr221')]
    procedure HTNN_LTNE_LTNN_LST_Err_StaticAct()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H221";
        Act: Action;
    begin

        T.Reset('', '');
        asserterror Act := Page.RunModal(Page::"LT MX H221");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)|H.q(LookupCancel)|2LTNN.c|1LTNE.c|1LTNE.xc|H.c');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNE,LTNN; Err VarLookupStmt ; refuse 1LTNEx -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)
    [Test]
    [HandlerFunctions('HEr221')]
    procedure HTNN_LTNE_LTNN_LST_Err_VarLookupStmt_R1LTNEx()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H221";
        Act: Action;
    begin

        T.Reset('1LTNEx', '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNE.q(None)|1LTNE.xq(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct ; refuse 1LTNN -> act=None trace=2LTNN.q(None)|1LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_VarAct_R1LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('1LTNN', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse 1LTNN -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)|1LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarPlain_R1LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('1LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct ; refuse 2LTNN -> act=None trace=2LTNN.q(None)|2LTNN.q(None)
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_VarAct_R2LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('2LTNN', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTNN.q(None)|2LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse 2LTNN -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarPlain_R2LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('2LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct ; refuse H -> act=None trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)
    [Test]
    [HandlerFunctions('HOk32')]
    procedure HTNN_LTNN_LTNN_Ok_VarAct_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('H', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr32')]
    procedure HTNN_LTNN_LTNN_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H32";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Ok VarAct ; veto 1LTBN -> act=None trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HOk39')]
    procedure HTNN_LTBN_LTBN_Ok_VarAct_V1LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '1LTBN');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; veto 1LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarPlain_V1LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '1LTBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Ok VarAct ; veto 2LTBN -> act=None trace=2LTBN.q(None)|2LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HOk39')]
    procedure HTNN_LTBN_LTBN_Ok_VarAct_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; veto 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarPlain_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; refuse 1LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarPlain_R1LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('1LTBN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; refuse 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarPlain_R2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('2LTBN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr39')]
    procedure HTNN_LTBN_LTBN_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H39";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Ok VarAct ; veto 1LUBN -> act=None trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)
    [Test]
    [HandlerFunctions('HOk51')]
    procedure HTNN_LUBN_LTBN_Ok_VarAct_V1LUBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '1LUBN');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; veto 1LUBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_VarPlain_V1LUBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '1LUBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Ok VarAct ; veto 2LTBN -> act=None trace=2LTBN.q(None)|2LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HOk51')]
    procedure HTNN_LUBN_LTBN_Ok_VarAct_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; veto 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_VarPlain_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; refuse 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_VarPlain_R2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('2LTBN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr51')]
    procedure HTNN_LUBN_LTBN_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H51";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarPlain ; refuse 1LTNN -> run|code=FormCloseNotAllowed trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarPlain_R1LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('1LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarPlain ; refuse 2LTNN -> run|code=FormCloseNotAllowed trace=3LTNN.q(None)|2LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarPlain_R2LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('2LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarPlain ; refuse 3LTNN -> run|code=FormCloseNotAllowed trace=3LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarPlain_R3LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('3LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '3LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN,LTNN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr80')]
    procedure HTNN_LTNN_LTNN_LTNN_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H80";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '3LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct ; refuse 1LTNN -> act=None trace=H.o|2LTNN.q(None)|1LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)
    [Test]
    [HandlerFunctions('HOk217')]
    procedure HTNN_LTNN_LTNN_O_Ok_VarAct_R1LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('1LTNN', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|2LTNN.q(None)|1LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse 1LTNN -> run|code=FormCloseNotAllowed trace=H.o|2LTNN.q(None)|1LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarPlain_R1LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('1LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct ; refuse 2LTNN -> act=None trace=H.o|2LTNN.q(None)|2LTNN.q(None)
    [Test]
    [HandlerFunctions('HOk217')]
    procedure HTNN_LTNN_LTNN_O_Ok_VarAct_R2LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('2LTNN', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|2LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse 2LTNN -> run|code=FormCloseNotAllowed trace=H.o|2LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarPlain_R2LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('2LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Ok VarAct ; refuse H -> act=None trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)
    [Test]
    [HandlerFunctions('HOk217')]
    procedure HTNN_LTNN_LTNN_O_Ok_VarAct_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('H', '');
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr217')]
    procedure HTNN_LTNN_LTNN_O_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H217";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H.o|2LTNN.q(None)|1LTNN.q(None)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse 1LTNN -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)|1LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr219')]
    procedure HTNN_LTNN_LTNN_LST_Err_VarPlain_R1LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H219";
        Act: Action;
    begin

        T.Reset('1LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse 2LTNN -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)
    [Test]
    [HandlerFunctions('HEr219')]
    procedure HTNN_LTNN_LTNN_LST_Err_VarPlain_R2LTNN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H219";
        Act: Action;
    begin

        T.Reset('2LTNN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTNN,LTNN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=2LTNN.q(None)|1LTNN.q(None)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr219')]
    procedure HTNN_LTNN_LTNN_LST_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H219";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTNN.q(None)|1LTNN.q(None)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; veto 1LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarPlain_V1LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('', '1LTBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; veto 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarPlain_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; refuse 1LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarPlain_R1LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('1LTBN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; refuse 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarPlain_R2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('2LTBN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LTBN,LTBN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr220')]
    procedure HTNN_LTBN_LTBN_LST_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H220";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LTBN.q(None)|1LTBN.qe(Yes)|H.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; veto 1LUBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_VarPlain_V1LUBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('', '1LUBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; veto 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_VarPlain_V2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('', '2LTBN');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; refuse 2LTBN -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_VarPlain_R2LTBN()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('2LTBN', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)');
        Observer.Verify();
    end;

    // CLAIM: host TNN with parts LUBN,LTBN; Err VarPlain ; refuse H -> run|code=FormCloseNotAllowed trace=2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)
    [Test]
    [HandlerFunctions('HEr222')]
    procedure HTNN_LUBN_LTBN_LST_Err_VarPlain_RH()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace";
        P: Page "LT MX H222";
        Act: Action;
    begin

        T.Reset('H', '');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', '2LTBN.q(None)|2LTBN.qe(Yes)|1LUBN.qe(Yes)|H.q(OK)');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HOk0(var Modal: TestPage "LT MX H0")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCa0(var Modal: Page "LT MX H0"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HEr0(var Modal: TestPage "LT MX H0")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk1(var Modal: TestPage "LT MX H1")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr1(var Modal: TestPage "LT MX H1")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk2(var Modal: TestPage "LT MX H2")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr2(var Modal: TestPage "LT MX H2")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk3(var Modal: TestPage "LT MX H3")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr3(var Modal: TestPage "LT MX H3")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk4(var Modal: TestPage "LT MX H4")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr4(var Modal: TestPage "LT MX H4")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk5(var Modal: TestPage "LT MX H5")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr5(var Modal: TestPage "LT MX H5")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk6(var Modal: TestPage "LT MX H6")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr6(var Modal: TestPage "LT MX H6")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk7(var Modal: TestPage "LT MX H7")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr7(var Modal: TestPage "LT MX H7")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk8(var Modal: TestPage "LT MX H8")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr8(var Modal: TestPage "LT MX H8")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk9(var Modal: TestPage "LT MX H9")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr9(var Modal: TestPage "LT MX H9")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk10(var Modal: TestPage "LT MX H10")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr10(var Modal: TestPage "LT MX H10")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk11(var Modal: TestPage "LT MX H11")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr11(var Modal: TestPage "LT MX H11")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk12(var Modal: TestPage "LT MX H12")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr12(var Modal: TestPage "LT MX H12")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk13(var Modal: TestPage "LT MX H13")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr13(var Modal: TestPage "LT MX H13")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk14(var Modal: TestPage "LT MX H14")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr14(var Modal: TestPage "LT MX H14")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk15(var Modal: TestPage "LT MX H15")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr15(var Modal: TestPage "LT MX H15")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk16(var Modal: TestPage "LT MX H16")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr16(var Modal: TestPage "LT MX H16")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk18(var Modal: TestPage "LT MX H18")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr18(var Modal: TestPage "LT MX H18")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk26(var Modal: TestPage "LT MX H26")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr26(var Modal: TestPage "LT MX H26")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk32(var Modal: TestPage "LT MX H32")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCa32(var Modal: Page "LT MX H32"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HEr32(var Modal: TestPage "LT MX H32")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk33(var Modal: TestPage "LT MX H33")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr33(var Modal: TestPage "LT MX H33")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk34(var Modal: TestPage "LT MX H34")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr34(var Modal: TestPage "LT MX H34")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk35(var Modal: TestPage "LT MX H35")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr35(var Modal: TestPage "LT MX H35")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk36(var Modal: TestPage "LT MX H36")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr36(var Modal: TestPage "LT MX H36")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk38(var Modal: TestPage "LT MX H38")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr38(var Modal: TestPage "LT MX H38")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk39(var Modal: TestPage "LT MX H39")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr39(var Modal: TestPage "LT MX H39")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk44(var Modal: TestPage "LT MX H44")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr44(var Modal: TestPage "LT MX H44")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk46(var Modal: TestPage "LT MX H46")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr46(var Modal: TestPage "LT MX H46")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk50(var Modal: TestPage "LT MX H50")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr50(var Modal: TestPage "LT MX H50")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk53(var Modal: TestPage "LT MX H53")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr53(var Modal: TestPage "LT MX H53")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk56(var Modal: TestPage "LT MX H56")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr56(var Modal: TestPage "LT MX H56")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk60(var Modal: TestPage "LT MX H60")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr60(var Modal: TestPage "LT MX H60")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk67(var Modal: TestPage "LT MX H67")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr67(var Modal: TestPage "LT MX H67")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk68(var Modal: TestPage "LT MX H68")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr68(var Modal: TestPage "LT MX H68")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk69(var Modal: TestPage "LT MX H69")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr69(var Modal: TestPage "LT MX H69")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk70(var Modal: TestPage "LT MX H70")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr70(var Modal: TestPage "LT MX H70")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk71(var Modal: TestPage "LT MX H71")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr71(var Modal: TestPage "LT MX H71")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk72(var Modal: TestPage "LT MX H72")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr72(var Modal: TestPage "LT MX H72")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk73(var Modal: TestPage "LT MX H73")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr73(var Modal: TestPage "LT MX H73")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk78(var Modal: TestPage "LT MX H78")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr78(var Modal: TestPage "LT MX H78")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk79(var Modal: TestPage "LT MX H79")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr79(var Modal: TestPage "LT MX H79")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk80(var Modal: TestPage "LT MX H80")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCa80(var Modal: Page "LT MX H80"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HEr80(var Modal: TestPage "LT MX H80")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk84(var Modal: TestPage "LT MX H84")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr84(var Modal: TestPage "LT MX H84")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk101(var Modal: TestPage "LT MX H101")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr101(var Modal: TestPage "LT MX H101")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk128(var Modal: TestPage "LT MX H128")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr128(var Modal: TestPage "LT MX H128")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk150(var Modal: TestPage "LT MX H150")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr150(var Modal: TestPage "LT MX H150")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk158(var Modal: TestPage "LT MX H158")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr158(var Modal: TestPage "LT MX H158")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk161(var Modal: TestPage "LT MX H161")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr161(var Modal: TestPage "LT MX H161")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk172(var Modal: TestPage "LT MX H172")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr172(var Modal: TestPage "LT MX H172")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk175(var Modal: TestPage "LT MX H175")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr175(var Modal: TestPage "LT MX H175")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk186(var Modal: TestPage "LT MX H186")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr186(var Modal: TestPage "LT MX H186")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk189(var Modal: TestPage "LT MX H189")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr189(var Modal: TestPage "LT MX H189")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk200(var Modal: TestPage "LT MX H200")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr200(var Modal: TestPage "LT MX H200")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk203(var Modal: TestPage "LT MX H203")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr203(var Modal: TestPage "LT MX H203")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk212(var Modal: TestPage "LT MX H212")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCa212(var Modal: Page "LT MX H212"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HEr212(var Modal: TestPage "LT MX H212")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk213(var Modal: TestPage "LT MX H213")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr213(var Modal: TestPage "LT MX H213")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk214(var Modal: TestPage "LT MX H214")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr214(var Modal: TestPage "LT MX H214")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk215(var Modal: TestPage "LT MX H215")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr215(var Modal: TestPage "LT MX H215")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk216(var Modal: TestPage "LT MX H216")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HEr216(var Modal: TestPage "LT MX H216")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk217(var Modal: TestPage "LT MX H217")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCa217(var Modal: Page "LT MX H217"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HEr217(var Modal: TestPage "LT MX H217")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOk218(var Modal: TestPage "LT MX H218")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCa218(var Modal: Page "LT MX H218"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HEr218(var Modal: TestPage "LT MX H218")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HEr219(var Modal: TestPage "LT MX H219")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HEr220(var Modal: TestPage "LT MX H220")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HEr221(var Modal: TestPage "LT MX H221")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HEr222(var Modal: TestPage "LT MX H222")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HEr51(var Modal: TestPage "LT MX H51")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HLo217(var Modal: Page "LT MX H217"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure HLc217(var Modal: Page "LT MX H217"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure HLo218(var Modal: Page "LT MX H218"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure HLc218(var Modal: Page "LT MX H218"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure HOk51(var Modal: TestPage "LT MX H51")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HOk62(var Modal: TestPage "LT MX H62")
    begin
        Modal.OK().Invoke();
    end;

}
