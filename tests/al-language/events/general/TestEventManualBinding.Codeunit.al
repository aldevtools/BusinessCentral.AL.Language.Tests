// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Event Publisher (60014), ALT Event Subscriber (60015), ALT Manual Event Sub (60033)
// BC versions: 27.5+
//
// Contract tests for EventSubscriberInstance = Manual: a manual subscriber codeunit
// receives events ONLY while an instance is bound via BindSubscription, the event is
// dispatched to the BOUND INSTANCE (its instance state is visible to the binder), and
// UnbindSubscription stops delivery. The assertions of Contracts 1-11 were verified against
// a real BC 28.3 service tier before submission.
// Contract 12 was measured before submission on Windows containers with BC 27.5 and 29.2,
// not on the CI image.
//
// Contracts 8-9 pin the STATEMENT form of BindSubscription (result discarded, not
// consumed as a Boolean) — see AL Runner issue #2393 — and the declaration-order
// leak-across-tests shape that issue was filed against.

codeunit 60240 "Test Event Manual Binding"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        LeakedManualSub: Codeunit "ALT Manual Event Sub";

    // ── Contract 1: Unbound Manual Subscriber Never Fires ──────────────────────────────

    [Test]
    procedure ManualSubscriber_NotBound_DoesNotFire()
    var
        Publisher: Codeunit "ALT Event Publisher";
        ManualSub: Codeunit "ALT Manual Event Sub";
        Handled: Boolean;
    begin
        Initialize();
        Handled := Publisher.TriggerBeforeAndReturnHandled(1);
        Assert.IsFalse(Handled, 'Unbound manual subscriber must not receive the event: Handled must stay false');
        Assert.AreEqual(0, ManualSub.GetFireCount(), 'Unbound manual subscriber instance must never have fired');
    end;

    // ── Contract 2: Bound Instance Receives The Event, With Instance State ─────────────

    [Test]
    procedure ManualSubscriber_Bound_FiresOnBoundInstance()
    var
        Publisher: Codeunit "ALT Event Publisher";
        ManualSub: Codeunit "ALT Manual Event Sub";
        Handled: Boolean;
    begin
        Initialize();
        Assert.IsTrue(BindSubscription(ManualSub), 'BindSubscription on an unbound manual subscriber must return true');
        Handled := Publisher.TriggerBeforeAndReturnHandled(2);
        Assert.IsTrue(Handled, 'Bound manual subscriber must receive the event and set Handled');
        Assert.AreEqual(1, ManualSub.GetFireCount(), 'The bound instance itself must have received exactly one fire');
        Assert.AreEqual(2, ManualSub.GetLastEntryNo(), 'The bound instance must have seen the published EntryNo');
        UnbindSubscription(ManualSub);
    end;

    // ── Contract 3: Unbind Stops Delivery, Instance State Freezes ──────────────────────

    [Test]
    procedure ManualSubscriber_Unbind_StopsFiring()
    var
        Publisher: Codeunit "ALT Event Publisher";
        ManualSub: Codeunit "ALT Manual Event Sub";
        Handled: Boolean;
    begin
        Initialize();
        BindSubscription(ManualSub);
        Publisher.TriggerBeforeAndReturnHandled(3);
        Assert.IsTrue(UnbindSubscription(ManualSub), 'UnbindSubscription on a bound instance must return true');
        Handled := Publisher.TriggerBeforeAndReturnHandled(4);
        Assert.IsFalse(Handled, 'After unbind the manual subscriber must no longer receive events');
        Assert.AreEqual(1, ManualSub.GetFireCount(), 'Fire count must stay at 1 after unbind');
        Assert.AreEqual(3, ManualSub.GetLastEntryNo(), 'Last seen EntryNo must still be the pre-unbind value');
    end;

    // ── Contract 4: Binding The Same Instance Twice Returns False ──────────────────────

    [Test]
    procedure BindSubscription_AlreadyBoundInstance_ReturnsFalse()
    var
        ManualSub: Codeunit "ALT Manual Event Sub";
        SecondBind: Boolean;
    begin
        Initialize();
        BindSubscription(ManualSub);
        SecondBind := BindSubscription(ManualSub);
        Assert.AreEqual(false, SecondBind, 'Second BindSubscription on the same already-bound instance must return false, not raise an error');
        UnbindSubscription(ManualSub);
    end;

    // ── Contract 5: BindSubscription On A Static Subscriber Returns False ──────────────

    [Test]
    procedure BindSubscription_StaticSubscriber_ReturnsFalse()
    var
        StaticSub: Codeunit "ALT Event Subscriber";
        BindResult: Boolean;
    begin
        Initialize();
        BindResult := BindSubscription(StaticSub);
        Assert.AreEqual(false, BindResult, 'BindSubscription on a codeunit without EventSubscriberInstance = Manual must return false, not raise an error');
    end;

    // ── Contract 6: UnbindSubscription On A Never-Bound Manual Instance Returns True ───

    [Test]
    procedure UnbindSubscription_NeverBoundManualInstance_ReturnsTrue()
    var
        ManualSub: Codeunit "ALT Manual Event Sub";
        UnbindResult: Boolean;
    begin
        Initialize();
        UnbindResult := UnbindSubscription(ManualSub);
        Assert.AreEqual(true, UnbindResult, 'UnbindSubscription on a never-bound MANUAL instance returns true (container-verified BC behavior)');
    end;

    // ── Contract 7: Each Bound Instance Of The Same Codeunit Fires Once ────────────────

    [Test]
    procedure ManualSubscriber_TwoBoundInstances_EachFiresOnce()
    var
        Publisher: Codeunit "ALT Event Publisher";
        ManualSub1: Codeunit "ALT Manual Event Sub";
        ManualSub2: Codeunit "ALT Manual Event Sub";
    begin
        Initialize();
        Assert.IsTrue(BindSubscription(ManualSub1), 'Bind of first instance must succeed');
        Assert.IsTrue(BindSubscription(ManualSub2), 'Bind of second instance must succeed');
        Publisher.TriggerBeforeAndReturnHandled(5);
        Assert.AreEqual(1, ManualSub1.GetFireCount(), 'First bound instance must fire exactly once');
        Assert.AreEqual(1, ManualSub2.GetFireCount(), 'Second bound instance must fire exactly once');
        UnbindSubscription(ManualSub1);
        UnbindSubscription(ManualSub2);
    end;

    // ── Contract 8: Statement-Form Rebind Of An Already-Bound Instance Raises ──────────
    //
    // Contract 4 covers the EXPRESSION form (assigned to / consumed as a Boolean), where
    // BindSubscription returns false on an already-bound instance instead of raising.
    // AL compiles BindSubscription differently when its result is discarded as a plain
    // STATEMENT: the failure is raised, not swallowed into a false return. This is the
    // form Microsoft's own Tests-SINGLESERVER corpus uses (Codeunit 134614
    // "Test App Permissions": `BindSubscription(AzureADGraphTestLibrary);`), and AL
    // Runner issue #2393 was opened against exactly this call shape.

    [Test]
    procedure BindSubscription_StatementForm_AlreadyBoundInstance_Raises()
    var
        ManualSub: Codeunit "ALT Manual Event Sub";
    begin
        Initialize();
        BindSubscription(ManualSub);
        asserterror BindSubscription(ManualSub);
        Assert.ExpectedError('already been bound');
        UnbindSubscription(ManualSub);
    end;

    // ── Contract 9: A Binding Left Open By One [Test] Survives Into The Next [Test] On
    //    The Same Codeunit Instance ─────────────────────────────────────────────────────
    //
    // TestIsolation = Codeunit (the default) shares one codeunit instance across every
    // [Test] in the codeunit - see TestIsolationGlobalVariableScope (60898). A GLOBAL
    // codeunit-typed variable bound via BindSubscription, where UnbindSubscription is
    // never reached before the test ends, leaves that binding in place for the next
    // [Test] in declaration order on the SAME instance - BC does not release it as part
    // of moving on to the next test.
    //
    // This is the exact shape behind AL Runner issue #2393: Microsoft's
    // TestAppPermissions codeunit binds a global "AzureADGraphTestLibrary" once per test
    // and unbinds it at the end of each test. When an EARLIER, unrelated assertion in one
    // test fails, that test's own UnbindSubscription call is skipped entirely (the failure
    // aborts the rest of the test body), and every subsequent test's BindSubscription on
    // the same still-bound global then raises "already bound" - a real, faithful BC
    // outcome cascading from the earlier test's own defect, not a binding-mechanism defect
    // in its own right. Test09a below reproduces only the "Unbind never reached" half
    // (without also asserting on an unrelated failure, to keep this suite's own pass/fail
    // signal clean); Test09b proves what the next test then observes. These two tests are
    // declaration-ordered on purpose, the same convention TestIsolationGlobalVariableScope
    // uses, and must not be reordered.

    [Test]
    procedure ManualSubscriber_Test09a_BindsAndDeliberatelyNeverUnbinds()
    begin
        Initialize();
        Assert.IsTrue(BindSubscription(LeakedManualSub), 'The first bind on a fresh instance must succeed');
        // No UnbindSubscription call here - proving the binding survives into the next
        // [Test] procedure below when Unbind is skipped, for any reason.
    end;

    [Test]
    procedure ManualSubscriber_Test09b_RebindOnSameInstanceAfterPriorTestNeverUnbound()
    begin
        asserterror BindSubscription(LeakedManualSub);
        Assert.ExpectedError('already been bound');
        UnbindSubscription(LeakedManualSub);
    end;

    // ── Contract 10: A LOCAL Variable's Binding Does NOT Outlive Its Own Procedure ──
    //
    // Contract 9 proved a GLOBAL codeunit-typed variable's binding survives into the next
    // [Test] on the same codeunit, because the codeunit instance holding that global field
    // is itself kept alive for every [Test] under TestIsolation = Codeunit. This pins the
    // other half: a LOCAL variable, declared inside the [Test] procedure itself, has
    // nothing left referencing it the instant that procedure returns. BC's own
    // NavCodeunit.Dispose(bool) removes a disposed instance's binding from
    // Session.EventBindings when it was still bound (IsSubscriptionBound), and a local
    // variable's underlying object IS disposed at that point, unlike a global one.
    //
    // Measured against real BC (this test's first version asserted the opposite — that a
    // local variable's binding survives exactly like Contract 9's global one — and BC's own
    // CI failed it on all 8 legs, 27.0 through 28.4: the leaked local-variable subscriber
    // did NOT fire in Test10b. That is not a violation of "never invert a green upstream
    // assertion" — the original Test10b had never merged, so there was nothing green to
    // invert; this is the normal write-test/let-CI-adjudicate/correct-the-expectation loop).
    //
    // The distinction that matters is variable LIFETIME, not the BindSubscription
    // mechanism itself: a codeunit variable that outlives its declaring procedure (global)
    // keeps its binding: one that doesn't (local) loses it when disposed. A future reader
    // hitting "already been bound" from a leaked binding needs to know which of these two
    // shapes they are looking at before assuming the fix is "just unbind" — for a global
    // variable, TestIsolation = Codeunit's per-codeunit boundary is the only thing that
    // will ever clear it; for a local one, ordinary procedure-scope disposal already does.
    //
    // Filed against AL Runner issue #2466, where a LOCAL-variable BindSubscription left
    // open by one [Test] procedure in Microsoft's own Tests-SINGLESERVER corpus
    // (Codeunit 139004 "Test ApplicationArea Setup") was initially read as possibly
    // faithful within-codeunit persistence like Contract 9's. It is not: real BC releases
    // that binding, so a runner that keeps it bound diverges from BC and is a genuine gap.

    [Test]
    procedure ManualSubscriber_Test10a_LocalVariableBindsAndDeliberatelyNeverUnbinds()
    var
        LocalManualSub: Codeunit "ALT Manual Event Sub";
    begin
        Initialize();
        Assert.IsTrue(
            BindSubscription(LocalManualSub),
            'The first bind of a fresh LOCAL-variable instance must succeed');
        // No UnbindSubscription call here, and LocalManualSub is a LOCAL variable that
        // goes out of scope the moment this procedure returns.
    end;

    [Test]
    procedure ManualSubscriber_Test10b_PriorTestsLocalVariableBindingDoesNotFireHere()
    var
        Publisher: Codeunit "ALT Event Publisher";
        Handled: Boolean;
    begin
        Handled := Publisher.TriggerBeforeAndReturnHandled(10);
        Assert.IsFalse(
            Handled,
            'A manual subscriber bound via a LOCAL variable in the PREVIOUS [Test] ' +
            'procedure, on this same codeunit, and never explicitly unbound, must NOT ' +
            'fire here: the local variable went out of scope when that procedure ' +
            'returned, and BC disposes the underlying instance at that point (unlike a ' +
            'GLOBAL codeunit variable, whose binding DOES survive - see Contract 9).');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    // ── Contract 11: A Binding Held By A Page's Global Codeunit ─────────────────────────
    //
    // The shape of AL Runner issue #6924: a page's OnOpenPage calls a procedure of a codeunit
    // held in a GLOBAL of the page ("EVT Bind Controller"), and that codeunit binds a manual
    // subscriber held in a GLOBAL of its own. Nothing unbinds it. Contracts 9 and 10 pin a
    // binder that is a global or a local of the test codeunit; these pin how long a binding
    // lives when the page instance (and through it the controller instance) is what holds
    // the bound subscriber.

    [Test]
    procedure ManualSubscriber_Test11a_PageGlobalBinding_LiveWhileTestPageOpen()
    var
        Publisher: Codeunit "ALT Event Publisher";
        BindPage: TestPage "EVT Bind Page";
    begin
        Initialize();
        BindPage.OpenView();
        Assert.IsTrue(
            Publisher.TriggerBeforeAndReturnHandled(1101),
            'The subscriber bound from OnOpenPage through the page''s global controller must fire while the TestPage is open');
        BindPage.Close();
    end;

    [Test]
    procedure ManualSubscriber_Test11b_PageGlobalBinding_GoneInNextTest()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1102),
            'A binding held by the global of a page that a LOCAL TestPage of the previous test opened must not fire here');
    end;

    [Test]
    procedure ManualSubscriber_Test11c_PageGlobalBinding_GoneAfterTestPageClose()
    var
        Publisher: Codeunit "ALT Event Publisher";
        BindPage: TestPage "EVT Bind Page";
    begin
        Initialize();
        BindPage.OpenView();
        BindPage.Close();
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1103),
            'After TestPage.Close() (the TestPage variable still in scope) the page''s binding must no longer fire');
    end;

    [Test]
    [HandlerFunctions('EvtBindPageModalOk')]
    procedure ManualSubscriber_Test11d_PageGlobalBinding_GoneAfterRunModalById()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        Page.RunModal(Page::"EVT Bind Page");
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1104),
            'After Page.RunModal(Page::X) returned, the binding made by that page''s OnOpenPage must no longer fire');
    end;

    [Test]
    [HandlerFunctions('EvtBindPageModalOk')]
    procedure ManualSubscriber_Test11e_PageGlobalBinding_LiveAfterRunModalOfPageVariable()
    var
        Publisher: Codeunit "ALT Event Publisher";
        BindPageVar: Page "EVT Bind Page";
    begin
        Initialize();
        BindPageVar.RunModal();
        Assert.IsTrue(
            Publisher.TriggerBeforeAndReturnHandled(1105),
            'After RunModal of a LOCAL Page variable still in scope, the binding made by its OnOpenPage must still fire');
    end;

    [Test]
    procedure ManualSubscriber_Test11f_PageGlobalBinding_PageVariableGoneInNextTest()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1106),
            'A binding held by a LOCAL Page variable of the previous test must not fire here');
    end;

    [Test]
    [HandlerFunctions('EvtBindPageHandler')]
    procedure ManualSubscriber_Test11g_PageGlobalBinding_GoneAfterPageRunById()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        Page.Run(Page::"EVT Bind Page");
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1107),
            'After Page.Run(Page::X) under a PageHandler returned, the binding made by that page''s OnOpenPage must no longer fire');
    end;

    [Test]
    procedure ManualSubscriber_Test11h_LocalControllerGlobalBinding_GoneAfterHelperReturns()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        BindThroughLocalController();
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1108),
            'A subscriber held by a GLOBAL of a controller codeunit that was a LOCAL of a returned procedure must no longer fire');
    end;

    [Test]
    procedure ManualSubscriber_Test11i_PageGlobalBinding_TestPageLeftOpenAtTestEnd()
    var
        Publisher: Codeunit "ALT Event Publisher";
        BindPage: TestPage "EVT Bind Page";
    begin
        // The local TestPage stays open when the test method returns (the page has no close trigger).
        Initialize();
        BindPage.OpenView();
        Assert.IsTrue(
            Publisher.TriggerBeforeAndReturnHandled(1109),
            'The subscriber bound from OnOpenPage must fire while the TestPage is open');
    end;

    [Test]
    procedure ManualSubscriber_Test11j_PageGlobalBinding_GoneAfterTestPageLeftOpen()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1110),
            'A binding held by the page of a LOCAL TestPage the previous test left open must not fire here');
    end;

    [Test]
    procedure ManualSubscriber_Test11k_PageGlobalBinding_GoneAfterHelperLeftTestPageOpen()
    var
        Publisher: Codeunit "ALT Event Publisher";
    begin
        Initialize();
        OpenBindPageAndLeaveItOpen();
        Assert.IsFalse(
            Publisher.TriggerBeforeAndReturnHandled(1111),
            'After a procedure returned whose LOCAL TestPage was still open, the binding made by that page must no longer fire');
    end;

    local procedure OpenBindPageAndLeaveItOpen()
    var
        BindPage: TestPage "EVT Bind Page";
    begin
        BindPage.OpenView();
    end;

    local procedure BindThroughLocalController()
    var
        Controller: Codeunit "EVT Bind Controller";
    begin
        Controller.BindManualSub();
    end;

    [ModalPageHandler]
    procedure EvtBindPageModalOk(var BindPage: TestPage "EVT Bind Page")
    begin
        BindPage.OK().Invoke();
    end;

    [PageHandler]
    procedure EvtBindPageHandler(var BindPage: TestPage "EVT Bind Page")
    begin
        BindPage.OK().Invoke();
    end;

    // ── Contract 12: The Last Error After A Boolean-Form Bind Or Unbind ──────────────────
    //
    // In the cases below (bind: a codeunit with static subscribers, a codeunit without
    // subscribers, an already bound instance; unbind: a codeunit with static subscribers),
    // a BindSubscription or UnbindSubscription whose result is read returns false where the
    // statement form raises, and leaves that error as the last error. The texts are compared
    // with the statement form, so they hold in any language.

    [Test]
    procedure BindSubscription_ReturnForm_StaticSubscriber_SetsStatementFormError()
    // CLAIM: For a codeunit with static subscribers and no EventSubscriberInstance = Manual, the Boolean form returns false and leaves the error code and text the statement form raises. BindSubscription_StaticSubscriber_ReturnsFalse reads the Boolean result only.
    var
        StaticSub: Codeunit "ALT Event Subscriber";
        StatementText: Text;
        Bound: Boolean;
    begin
        Initialize();
        asserterror BindSubscription(StaticSub);
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code of the statement form');
        StatementText := GetLastErrorText();
        ClearLastError();
        Assert.AreEqual('', GetLastErrorText(), 'control: no last error before the Boolean form');

        Bound := BindSubscription(StaticSub);

        Assert.IsFalse(Bound, 'the Boolean form returns false');
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code');
        Assert.AreEqual(StatementText, GetLastErrorText(), 'the Boolean form leaves the text of the statement form');
        Assert.IsTrue(StrPos(GetLastErrorText(), Format(Codeunit::"ALT Event Subscriber", 0, 9)) > 0, 'the text names the codeunit id');
    end;

    [Test]
    procedure BindSubscription_ReturnForm_NonManualNoSubscribers_SetsStatementFormError()
    // CLAIM: For a codeunit without subscribers and without EventSubscriberInstance = Manual, the Boolean form returns false and leaves the error code and text the statement form raises. BindSubscription_StaticSubscriber_ReturnsFalse reads the Boolean result only, of a codeunit that has subscribers.
    var
        Publisher: Codeunit "ALT Event Publisher";
        StatementText: Text;
        Bound: Boolean;
    begin
        Initialize();
        asserterror BindSubscription(Publisher);
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code of the statement form');
        StatementText := GetLastErrorText();
        ClearLastError();
        Assert.AreEqual('', GetLastErrorText(), 'control: no last error before the Boolean form');

        Bound := BindSubscription(Publisher);

        Assert.IsFalse(Bound, 'the Boolean form returns false');
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code');
        Assert.AreEqual(StatementText, GetLastErrorText(), 'the Boolean form leaves the text of the statement form');
        Assert.IsTrue(StrPos(GetLastErrorText(), Format(Codeunit::"ALT Event Publisher", 0, 9)) > 0, 'the text names the codeunit id');
    end;

    [Test]
    procedure BindSubscription_ReturnForm_AlreadyBound_SetsStatementFormError()
    // CLAIM: For an instance that is already bound, the Boolean form returns false and leaves the error code and text the statement form raises. BindSubscription_AlreadyBoundInstance_ReturnsFalse reads the result only; BindSubscription_StatementForm_AlreadyBoundInstance_Raises reads the statement form's text.
    var
        ManualSub: Codeunit "ALT Manual Event Sub";
        StatementText: Text;
        Bound: Boolean;
    begin
        Initialize();
        Assert.IsTrue(BindSubscription(ManualSub), 'first bind');
        asserterror BindSubscription(ManualSub);
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code of the statement form');
        StatementText := GetLastErrorText();
        ClearLastError();
        Assert.AreEqual('', GetLastErrorText(), 'control: no last error before the Boolean form');

        Bound := BindSubscription(ManualSub);

        Assert.IsFalse(Bound, 'the Boolean form returns false');
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code');
        Assert.AreEqual(StatementText, GetLastErrorText(), 'the Boolean form leaves the text of the statement form');
        Assert.IsTrue(StrPos(GetLastErrorText(), Format(Codeunit::"ALT Manual Event Sub", 0, 9)) > 0, 'the text names the codeunit id');
        UnbindSubscription(ManualSub);
    end;

    [Test]
    procedure BindSubscription_ReturnForm_Failure_ReplacesEarlierLastError()
    // CLAIM: A Boolean-form BindSubscription that returns false replaces the last error an earlier asserterror left. BindSubscription_StaticSubscriber_ReturnsFalse starts without an earlier error and reads the Boolean result only.
    var
        StaticSub: Codeunit "ALT Event Subscriber";
        Bound: Boolean;
    begin
        Initialize();
        asserterror Error('earlier error');
        Assert.AreEqual('earlier error', GetLastErrorText(), 'control: the earlier error is the last error');

        Bound := BindSubscription(StaticSub);

        Assert.IsFalse(Bound, 'the Boolean form returns false');
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code');
        Assert.IsTrue(StrPos(GetLastErrorText(), Format(Codeunit::"ALT Event Subscriber", 0, 9)) > 0, 'the binding error replaced the earlier text');
    end;

    [Test]
    procedure BindSubscription_ReturnForm_Success_KeepsEarlierLastError()
    // CLAIM: A Boolean-form BindSubscription that returns true leaves the last error an earlier asserterror left. ManualSubscriber_TwoBoundInstances_EachFiresOnce asserts the true result, not the last error.
    var
        ManualSub: Codeunit "ALT Manual Event Sub";
        Bound: Boolean;
    begin
        Initialize();
        asserterror Error('earlier error');

        Bound := BindSubscription(ManualSub);

        Assert.IsTrue(Bound, 'a first bind of a manual subscriber returns true');
        Assert.AreEqual('earlier error', GetLastErrorText(), 'a successful bind does not touch the last error');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'code of the earlier error');
        UnbindSubscription(ManualSub);
    end;

    [Test]
    procedure UnbindSubscription_StatementForm_StaticSubscriber_Raises()
    // CLAIM: For a codeunit with static subscribers and no EventSubscriberInstance = Manual, a statement-form UnbindSubscription raises an EventBinding error with the text BindSubscription raises for it. UnbindSubscription_NeverBoundManualInstance_ReturnsTrue covers a manual instance; UnbindSubscription_NonManualCodeunit reads the Boolean result only.
    var
        StaticSub: Codeunit "ALT Event Subscriber";
        BindText: Text;
    begin
        Initialize();
        asserterror BindSubscription(StaticSub);
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code of the statement form');
        BindText := GetLastErrorText();
        ClearLastError();

        asserterror UnbindSubscription(StaticSub);

        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code');
        Assert.AreEqual(BindText, GetLastErrorText(), 'the text of the statement-form BindSubscription error');
        Assert.IsTrue(StrPos(GetLastErrorText(), Format(Codeunit::"ALT Event Subscriber", 0, 9)) > 0, 'the text names the codeunit id');
    end;

    [Test]
    procedure UnbindSubscription_ReturnForm_StaticSubscriber_SetsStatementFormError()
    // CLAIM: For a codeunit with static subscribers and no EventSubscriberInstance = Manual, the Boolean form of UnbindSubscription returns false and leaves the error code and text the statement form raises. UnbindSubscription_NonManualCodeunit and BindSubscription_Manual_Twice_And_Static_Errors read the Boolean result of that unbind, not the last error.
    var
        StaticSub: Codeunit "ALT Event Subscriber";
        StatementText: Text;
        Unbound: Boolean;
    begin
        Initialize();
        asserterror UnbindSubscription(StaticSub);
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code of the statement form');
        StatementText := GetLastErrorText();
        ClearLastError();
        Assert.AreEqual('', GetLastErrorText(), 'control: no last error before the Boolean form');

        Unbound := UnbindSubscription(StaticSub);

        Assert.IsFalse(Unbound, 'the Boolean form returns false');
        Assert.AreEqual('EventBinding', GetLastErrorCode(), 'code');
        Assert.AreEqual(StatementText, GetLastErrorText(), 'the Boolean form leaves the text of the statement form');
        Assert.IsTrue(StrPos(GetLastErrorText(), Format(Codeunit::"ALT Event Subscriber", 0, 9)) > 0, 'the text names the codeunit id');
    end;
}

page 95920 "EVT Bind Page"
{
    // local object: the page's own global holds the binding under test (Contract 11)
    PageType = Card;
    UsageCategory = None;
    Caption = 'EVT Bind Page';

    layout
    {
        area(Content)
        {
        }
    }

    var
        Controller: Codeunit "EVT Bind Controller";

    trigger OnOpenPage()
    begin
        Controller.BindManualSub();
    end;
}

codeunit 95921 "EVT Bind Controller"
{
    // local object: its global holds the bound subscriber, the way a license controller does (Contract 11)
    var
        ManualSub: Codeunit "ALT Manual Event Sub";

    procedure BindManualSub()
    begin
        BindSubscription(ManualSub);
    end;
}
