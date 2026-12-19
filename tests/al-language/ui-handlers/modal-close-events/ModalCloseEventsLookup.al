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

codeunit 75577 "LT MX Close Events B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // CLAIM: List host with 0 part(s), Var, handler Ok -> act=OK trace=Page.q(OK)|Page.c
    [Test]
    [HandlerFunctions('HOkLH0')]
    procedure LH0_Var_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'Page.q(OK)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Var, handler Ca -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCaLH0')]
    procedure LH0_Var_Ca()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Var, handler Lo -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLoLH0')]
    procedure LH0_Var_Lo()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Var, handler Lc -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH0')]
    procedure LH0_Var_Lc()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), VarLookup, handler Ok -> act=LookupOK trace=Page.q(LookupOK)|Page.c
    [Test]
    [HandlerFunctions('HOkLH0')]
    procedure LH0_VarLookup_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'Page.q(LookupOK)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), VarLookup, handler Ca -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCaLH0')]
    procedure LH0_VarLookup_Ca()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), VarLookup, handler Lo -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLoLH0')]
    procedure LH0_VarLookup_Lo()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), VarLookup, handler Lc -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH0')]
    procedure LH0_VarLookup_Lc()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Static, handler Ok -> act=LookupOK trace=Page.q(LookupOK)|Page.c
    [Test]
    [HandlerFunctions('HOkLH0')]
    procedure LH0_Static_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Act := Page.RunModal(Page::"LT MX LH0");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'Page.q(LookupOK)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), StaticRec, handler Ok -> act=LookupOK trace=Page.q(LookupOK)|Page.c
    [Test]
    [HandlerFunctions('HOkLH0')]
    procedure LH0_StaticRec_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Act := Page.RunModal(Page::"LT MX LH0", LRow0);
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'Page.q(LookupOK)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Field, handler Ok -> trace=Page.q(LookupOK)|Page.c field=1
    [Test]
    [HandlerFunctions('HOkLH0')]
    procedure LH0_Field_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        Hdr: TestPage "LT MX Hdr Card";
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        Hdr.OpenNew();
        Hdr.F0.Lookup();
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('field', Hdr.F0.Value);
        Observer.Expect('trace', 'Page.q(LookupOK)|Page.c');
        Observer.Expect('field', '1');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Var, handler Err -> run|code=Dialog trace=Page.q(OK)|Page.c
    [Test]
    [HandlerFunctions('HErLH0')]
    procedure LH0_Var_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Page.q(OK)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), VarLookup, handler Err -> run|code=Dialog trace=Page.q(LookupCancel)|Page.c
    [Test]
    [HandlerFunctions('HErLH0')]
    procedure LH0_VarLookup_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Page.q(LookupCancel)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), Static, handler Err -> run|code=Dialog trace=Page.q(LookupCancel)|Page.c
    [Test]
    [HandlerFunctions('HErLH0')]
    procedure LH0_Static_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH0");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Page.q(LookupCancel)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 0 part(s), StaticRec, handler Err -> run|code=Dialog trace=Page.q(LookupCancel)|Page.c
    [Test]
    [HandlerFunctions('HErLH0')]
    procedure LH0_StaticRec_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow0: Record "LT MX LRow0";
        P: Page "LT MX LH0";
        Act: Action;
    begin

        T.Reset('', '');
        LRow0.DeleteAll();
        LRow0.Init(); LRow0.Code := '1'; LRow0.Insert();
        LRow0.Init(); LRow0.Code := '2'; LRow0.Insert();
        LRow0.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH0", LRow0);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Page.q(LookupCancel)|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 1 part(s), Var, handler Err -> run|code=Dialog trace=L1.q(None)|Page.q(OK)|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH1')]
    procedure LH1_Var_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow1: Record "LT MX LRow1";
        P: Page "LT MX LH1";
        Act: Action;
    begin

        T.Reset('', '');
        LRow1.DeleteAll();
        LRow1.Init(); LRow1.Code := '1'; LRow1.Insert();
        LRow1.Init(); LRow1.Code := '2'; LRow1.Insert();
        LRow1.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L1.q(None)|Page.q(OK)|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 1 part(s), VarLookup, handler Err -> run|code=Dialog trace=L1.q(None)|Page.q(LookupCancel)|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH1')]
    procedure LH1_VarLookup_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow1: Record "LT MX LRow1";
        P: Page "LT MX LH1";
        Act: Action;
    begin

        T.Reset('', '');
        LRow1.DeleteAll();
        LRow1.Init(); LRow1.Code := '1'; LRow1.Insert();
        LRow1.Init(); LRow1.Code := '2'; LRow1.Insert();
        LRow1.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L1.q(None)|Page.q(LookupCancel)|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 1 part(s), Static, handler Err -> run|code=Dialog trace=L1.q(None)|Page.q(LookupCancel)|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH1')]
    procedure LH1_Static_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow1: Record "LT MX LRow1";
        P: Page "LT MX LH1";
        Act: Action;
    begin

        T.Reset('', '');
        LRow1.DeleteAll();
        LRow1.Init(); LRow1.Code := '1'; LRow1.Insert();
        LRow1.Init(); LRow1.Code := '2'; LRow1.Insert();
        LRow1.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L1.q(None)|Page.q(LookupCancel)|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 1 part(s), StaticRec, handler Err -> run|code=Dialog trace=L1.q(None)|Page.q(LookupCancel)|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH1')]
    procedure LH1_StaticRec_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow1: Record "LT MX LRow1";
        P: Page "LT MX LH1";
        Act: Action;
    begin

        T.Reset('', '');
        LRow1.DeleteAll();
        LRow1.Init(); LRow1.Code := '1'; LRow1.Insert();
        LRow1.Init(); LRow1.Code := '2'; LRow1.Insert();
        LRow1.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH1", LRow1);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L1.q(None)|Page.q(LookupCancel)|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Ok -> act=OK trace=L2.q(None)|L1.q(None)|Page.q(OK)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Var_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(OK)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Ca -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCaLH2')]
    procedure LH2_Var_Ca()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Lo -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLoLH2')]
    procedure LH2_Var_Lo()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Lc -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_Var_Lc()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Ok -> act=LookupOK trace=L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_VarLookup_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Ca -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCaLH2')]
    procedure LH2_VarLookup_Ca()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Lo -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLoLH2')]
    procedure LH2_VarLookup_Lo()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Lc -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_VarLookup_Lc()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Static, handler Ok -> act=LookupOK trace=L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Static_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := Page.RunModal(Page::"LT MX LH2");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), StaticRec, handler Ok -> act=LookupOK trace=L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_StaticRec_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := Page.RunModal(Page::"LT MX LH2", LRow2);
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Field, handler Ok -> trace=L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c field=1
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Field_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        Hdr: TestPage "LT MX Hdr Card";
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Hdr.OpenNew();
        Hdr.F2.Lookup();
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('field', Hdr.F2.Value);
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.c|L1.c|Page.c');
        Observer.Expect('field', '1');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Ok, refuse Page -> act=None trace=L2.q(None)|L1.q(None)|Page.q(OK)|L2.q(None)|L1.q(None)|Page.q(OK)
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Var_Ok_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(OK)|L2.q(None)|L1.q(None)|Page.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Ok, refuse L1 -> act=None trace=L2.q(None)|L1.q(None)|L2.q(None)|L1.q(None)
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Var_Ok_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|L2.q(None)|L1.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Ok, refuse L2 -> act=None trace=L2.q(None)|L2.q(None)
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Var_Ok_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'L2.q(None)|L2.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Lc, refuse Page -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_Var_Lc_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Lc, refuse L1 -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_Var_Lc_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Lc, refuse L2 -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_Var_Lc_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Ok, refuse Page -> act=None trace=L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_VarLookup_Ok_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Ok, refuse L1 -> act=None trace=L2.q(None)|L1.q(None)|L2.q(None)|L1.q(None)
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_VarLookup_Ok_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|L2.q(None)|L1.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Ok, refuse L2 -> act=None trace=L2.q(None)|L2.q(None)
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_VarLookup_Ok_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', 'L2.q(None)|L2.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Lc, refuse Page -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_VarLookup_Lc_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Lc, refuse L1 -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_VarLookup_Lc_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Lc, refuse L2 -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH2')]
    procedure LH2_VarLookup_Lc_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Field, handler Ok, refuse Page -> trace=L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.q(None)|L1.q(None)|Page.q(LookupCancel) field=
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Field_Ok_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        Hdr: TestPage "LT MX Hdr Card";
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Hdr.OpenNew();
        Hdr.F2.Lookup();
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('field', Hdr.F2.Value);
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupOK)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)');
        Observer.Expect('field', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Field, handler Ok, refuse L1 -> trace=L2.q(None)|L1.q(None)|L2.q(None)|L1.q(None) field=
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Field_Ok_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        Hdr: TestPage "LT MX Hdr Card";
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Hdr.OpenNew();
        Hdr.F2.Lookup();
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('field', Hdr.F2.Value);
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|L2.q(None)|L1.q(None)');
        Observer.Expect('field', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Field, handler Ok, refuse L2 -> trace=L2.q(None)|L2.q(None) field=
    [Test]
    [HandlerFunctions('HOkLH2')]
    procedure LH2_Field_Ok_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        Hdr: TestPage "LT MX Hdr Card";
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        Hdr.OpenNew();
        Hdr.F2.Lookup();
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('field', Hdr.F2.Value);
        Observer.Expect('trace', 'L2.q(None)|L2.q(None)');
        Observer.Expect('field', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Err -> run|code=Dialog trace=L2.q(None)|L1.q(None)|Page.q(OK)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_Var_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(OK)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Err, refuse Page -> run|code=FormCloseNotAllowed trace=L2.q(None)|L1.q(None)|Page.q(OK)
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_Var_Err_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Err, refuse L1 -> run|code=FormCloseNotAllowed trace=L2.q(None)|L1.q(None)
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_Var_Err_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Var, handler Err, refuse L2 -> run|code=FormCloseNotAllowed trace=L2.q(None)
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_Var_Err_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L2.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Err -> run|code=Dialog trace=L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_VarLookup_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Err, refuse Page -> run|code=FormCloseNotAllowed trace=L2.q(None)|L1.q(None)|Page.q(LookupCancel)
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_VarLookup_Err_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupCancel)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Err, refuse L1 -> run|code=FormCloseNotAllowed trace=L2.q(None)|L1.q(None)
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_VarLookup_Err_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), VarLookup, handler Err, refuse L2 -> run|code=FormCloseNotAllowed trace=L2.q(None)
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_VarLookup_Err_RL2()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('L2', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L2.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), Static, handler Err -> run|code=Dialog trace=L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_Static_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH2");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 2 part(s), StaticRec, handler Err -> run|code=Dialog trace=L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH2')]
    procedure LH2_StaticRec_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow2: Record "LT MX LRow2";
        P: Page "LT MX LH2";
        Act: Action;
    begin

        T.Reset('', '');
        LRow2.DeleteAll();
        LRow2.Init(); LRow2.Code := '1'; LRow2.Insert();
        LRow2.Init(); LRow2.Code := '2'; LRow2.Insert();
        LRow2.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH2", LRow2);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Ok -> act=OK trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(OK)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH3')]
    procedure LH3_Var_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(OK)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Ca -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCaLH3')]
    procedure LH3_Var_Ca()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Lo -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLoLH3')]
    procedure LH3_Var_Lo()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Lc -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH3')]
    procedure LH3_Var_Lc()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Ok -> act=LookupOK trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH3')]
    procedure LH3_VarLookup_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Ca -> act=Cancel trace=
    [Test]
    [HandlerFunctions('HCaLH3')]
    procedure LH3_VarLookup_Ca()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'Cancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Lo -> act=LookupOK trace=
    [Test]
    [HandlerFunctions('HLoLH3')]
    procedure LH3_VarLookup_Lo()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Lc -> act=LookupCancel trace=
    [Test]
    [HandlerFunctions('HLcLH3')]
    procedure LH3_VarLookup_Lc()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        Act := P.RunModal();
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupCancel');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Static, handler Ok -> act=LookupOK trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH3')]
    procedure LH3_Static_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Act := Page.RunModal(Page::"LT MX LH3");
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), StaticRec, handler Ok -> act=LookupOK trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HOkLH3')]
    procedure LH3_StaticRec_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Act := Page.RunModal(Page::"LT MX LH3", LRow3);
        Observer.Observe('act', Format(Act, 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'LookupOK');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Field, handler Ok -> trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c field=1
    [Test]
    [HandlerFunctions('HOkLH3')]
    procedure LH3_Field_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        Hdr: TestPage "LT MX Hdr Card";
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        Hdr.OpenNew();
        Hdr.F3.Lookup();
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('field', Hdr.F3.Value);
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupOK)|L3.c|L2.c|L1.c|Page.c');
        Observer.Expect('field', '1');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Err -> run|code=Dialog trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(OK)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_Var_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(OK)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Err, refuse Page -> run|code=FormCloseNotAllowed trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(OK)
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_Var_Err_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(OK)');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Err, refuse L1 -> run|code=FormCloseNotAllowed trace=L3.q(None)|L2.q(None)|L1.q(None)
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_Var_Err_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Var, handler Err, refuse L3 -> run|code=FormCloseNotAllowed trace=L3.q(None)
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_Var_Err_RL3()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('L3', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L3.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Err -> run|code=Dialog trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_VarLookup_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Err, refuse Page -> run|code=FormCloseNotAllowed trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_VarLookup_Err_RPage()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('Page', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Err, refuse L1 -> run|code=FormCloseNotAllowed trace=L3.q(None)|L2.q(None)|L1.q(None)
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_VarLookup_Err_RL1()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('L1', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), VarLookup, handler Err, refuse L3 -> run|code=FormCloseNotAllowed trace=L3.q(None)
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_VarLookup_Err_RL3()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('L3', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'L3.q(None)');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), Static, handler Err -> run|code=Dialog trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_Static_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH3");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    // CLAIM: List host with 3 part(s), StaticRec, handler Err -> run|code=Dialog trace=L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L3.c|L2.c|L1.c|Page.c
    [Test]
    [HandlerFunctions('HErLH3')]
    procedure LH3_StaticRec_Err()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MX Trace B";
        LRow3: Record "LT MX LRow3";
        P: Page "LT MX LH3";
        Act: Action;
    begin

        T.Reset('', '');
        LRow3.DeleteAll();
        LRow3.Init(); LRow3.Code := '1'; LRow3.Insert();
        LRow3.Init(); LRow3.Code := '2'; LRow3.Insert();
        LRow3.Code := '1';
        asserterror Act := Page.RunModal(Page::"LT MX LH3", LRow3);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'L3.q(None)|L2.q(None)|L1.q(None)|Page.q(LookupCancel)|L3.c|L2.c|L1.c|Page.c');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HOkLH0(var Modal: TestPage "LT MX LH0")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCaLH0(var Modal: Page "LT MX LH0"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HLoLH0(var Modal: Page "LT MX LH0"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure HLcLH0(var Modal: Page "LT MX LH0"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure HErLH0(var Modal: TestPage "LT MX LH0")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErLH1(var Modal: TestPage "LT MX LH1")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOkLH2(var Modal: TestPage "LT MX LH2")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCaLH2(var Modal: Page "LT MX LH2"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HLoLH2(var Modal: Page "LT MX LH2"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure HLcLH2(var Modal: Page "LT MX LH2"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure HErLH2(var Modal: TestPage "LT MX LH2")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HOkLH3(var Modal: TestPage "LT MX LH3")
    begin
        Modal.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HCaLH3(var Modal: Page "LT MX LH3"; var Response: Action)
    begin
        Response := Action::Cancel;
    end;

    [ModalPageHandler]
    procedure HLoLH3(var Modal: Page "LT MX LH3"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure HLcLH3(var Modal: Page "LT MX LH3"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure HErLH3(var Modal: TestPage "LT MX LH3")
    begin
        Error('Handler failure');
    end;

}
