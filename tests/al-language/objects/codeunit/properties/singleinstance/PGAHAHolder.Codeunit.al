// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-singleinstance-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al (IncludeSender)
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 64730, part pages 64731 64734, host pages 64732 64735, holder codeunit 64733,
//   test codeunit 64736; for F01-F16 the SingleInstance codeunit 99633 "PGA HE Subs" and pages 99633 to 99636 (end of this file)
// Probe (values from the CI runs on BC 27.5, 28.5 and 29.0, the same on all three). Area: a page held across test methods. A SingleInstance codeunit keeps the sender of an event that page "PGA HA
//   Held" raises in OnAfterGetCurrRecord (a Page variable). A later test of the same codeunit opens another page ("PGA HA Other") whose
//   FactBox runs, in OnAfterGetCurrRecord, a procedure of the SingleInstance codeunit that calls a procedure of the held page, which calls
//   a procedure of the held page's own part (CurrPage.Fb.Page.Refresh()). The tests run in declaration order in one session, in pairs:
//   the first test of a pair opens the held page and ends it one way, the second opens the other page.
//   F01-F16 run the same way: each pair must run in order, because the second test reads the log the first one saved in the
//   SingleInstance codeunit "PGA HE Subs" (the first test asserts nothing by design); run alone, the second test fails.
//   Ways the held page ended: TestPage.Close(), still open at the end of the test, OK of the TestPage, Page.Run with a PageHandler that
//   does nothing, Page.RunModal with a ModalPageHandler that invokes OK.
//   Already pinned: datatypes/testpage/data-type/HeldSenderPartAccess.al (the held page closed by TestPage.Close(), reached from a FactBox event while
//   another TestPage of the same page opens). Not pinned: the other ways to end the held page, and a different page opening.
// Observed: whether the other page opens (or the error text and code), and the log (fb-refresh(<row the held part shows>), touch,
//   held-agcr, other-agcr).
// local object: the SingleInstance holder of a Page variable and the pages are what the test checks
// BC versions: 27, 28, 29

table 64730 "PGA HA Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 64731 "PGA HA Fb"
{
    PageType = CardPart;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    procedure Refresh()
    var
        Holder: Codeunit "PGA HA Holder";
    begin
        Holder.Add('fb-refresh(' + Rec."No." + ')');
        CurrPage.Update(false);
    end;
}

page 64732 "PGA HA Held"
{
    PageType = Card;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Fb; "PGA HA Fb")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Holder: Codeunit "PGA HA Holder";
    begin
        Holder.Add('held-agcr(' + Rec."No." + ')');
        OnHeldGotRecord();
    end;

    procedure UpdateFb()
    begin
        CurrPage.Fb.Page.Refresh();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHeldGotRecord()
    begin
    end;
}

codeunit 64733 "PGA HA Holder"
{
    SingleInstance = true;

    var
        Held: Page "PGA HA Held";
        HasHeld: Boolean;
        Entries: Text;

    [EventSubscriber(ObjectType::Page, Page::"PGA HA Held", 'OnHeldGotRecord', '', false, false)]
    local procedure KeepHeld(sender: Page "PGA HA Held")
    begin
        Held := sender;
        HasHeld := true;
    end;

    procedure TouchHeld()
    begin
        Add('touch(' + Format(HasHeld) + ')');
        if HasHeld then
            Held.UpdateFb();
    end;

    procedure Forget()
    begin
        Clear(Held);
        HasHeld := false;
        Entries := '';
    end;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := '[' + Entries + ']';
        Entries := '';
    end;
}

page 64734 "PGA HA Other Fb"
{
    PageType = CardPart;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Holder: Codeunit "PGA HA Holder";
    begin
        Holder.Add('other-agcr(' + Rec."No." + ')');
        Holder.TouchHeld();
    end;
}

page 64735 "PGA HA Other"
{
    PageType = Card;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(OtherFb; "PGA HA Other Fb")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

codeunit 64736 "PGA HA Held Across Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "PGA HA Holder";

    local procedure Initialize(Forget: Boolean)
    var
        Doc: Record "PGA HA Doc";
    begin
        Observer.Discard();
        if Forget then
            Holder.Forget();
        Doc.DeleteAll();
        Doc.Init();
        Doc."No." := 'H1';
        Doc.Insert();
        Doc.Init();
        Doc."No." := 'H2';
        Doc.Insert();
    end;

    [TryFunction]
    local procedure TryOpenOther(var P: TestPage "PGA HA Other")
    begin
        P.OpenView();
        P.GoToKey('H2');
    end;

    local procedure OpenOther()
    var
        P: TestPage "PGA HA Other";
    begin
        Holder.Take();
        if TryOpenOther(P) then
            Observer.Observe('other-open', 'ok')
        else
            Observer.ObserveError('other-open');
        Observer.Observe('log', Holder.Take());
    end;

    [Test]
    procedure A1_HeldClosedByTestPageClose()
    var
        P: TestPage "PGA HA Held";
    begin
        Initialize(true);
        P.OpenView();
        P.GoToKey('H1');
        P.Close();
        Observer.Observe('log', Holder.Take());
        Observer.Expect('log', '[held-agcr(H1) held-agcr(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure A2_OtherPageReachesHeldClosedByTestPageClose()
    begin
        Initialize(false);
        OpenOther();
        Observer.Expect('other-open', 'ok');
        Observer.Expect('log', '[other-agcr(H1) touch(Yes) fb-refresh(H1) other-agcr(H2) touch(Yes) fb-refresh(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure B1_HeldOpenAtTestEnd()
    var
        P: TestPage "PGA HA Held";
    begin
        Initialize(true);
        P.OpenView();
        P.GoToKey('H1');
        Observer.Observe('log', Holder.Take());
        Observer.Expect('log', '[held-agcr(H1) held-agcr(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure B2_OtherPageReachesHeldOpenAtTestEnd()
    begin
        Initialize(false);
        OpenOther();
        Observer.Expect('other-open', 'ok');
        Observer.Expect('log', '[other-agcr(H1) touch(Yes) fb-refresh(H1) other-agcr(H2) touch(Yes) fb-refresh(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure C1_HeldClosedByOK()
    var
        P: TestPage "PGA HA Held";
    begin
        Initialize(true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.OK().Invoke();
        Observer.Observe('log', Holder.Take());
        Observer.Expect('log', '[held-agcr(H1) held-agcr(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure C2_OtherPageReachesHeldClosedByOK()
    begin
        Initialize(false);
        OpenOther();
        Observer.Expect('other-open', 'ok');
        Observer.Expect('log', '[other-agcr(H1) touch(Yes) fb-refresh(H1) other-agcr(H2) touch(Yes) fb-refresh(H1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HeldPageHandler')]
    procedure D1_HeldRunByPageRunWithPageHandler()
    var
        Doc: Record "PGA HA Doc";
    begin
        Initialize(true);
        Doc.Get('H1');
        Page.Run(Page::"PGA HA Held", Doc);
        Observer.Observe('log', Holder.Take());
        Observer.Expect('log', '[held-agcr(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure D2_OtherPageReachesHeldRunByPageRun()
    begin
        Initialize(false);
        OpenOther();
        Observer.Expect('other-open', 'ok');
        Observer.Expect('log', '[other-agcr(H1) touch(Yes) fb-refresh(H1) other-agcr(H2) touch(Yes) fb-refresh(H1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HeldModalHandler')]
    procedure E1_HeldRunModalClosedByOKInHandler()
    var
        Doc: Record "PGA HA Doc";
    begin
        Initialize(true);
        Doc.Get('H1');
        Observer.Observe('action', Format(Page.RunModal(Page::"PGA HA Held", Doc)));
        Observer.Observe('log', Holder.Take());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', '[held-agcr(H1)]');
        Observer.Verify();
    end;

    [Test]
    procedure E2_OtherPageReachesHeldRunModal()
    begin
        Initialize(false);
        OpenOther();
        Observer.Expect('other-open', 'ok');
        Observer.Expect('log', '[other-agcr(H1) touch(Yes) fb-refresh(H1) other-agcr(H2) touch(Yes) fb-refresh(H1)]');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HeldPageHandler(var P: TestPage "PGA HA Held")
    begin
    end;

    [ModalPageHandler]
    procedure HeldModalHandler(var P: TestPage "PGA HA Held")
    begin
        P.OK().Invoke();
    end;

    // ---------------------------------------------------------------------------------------------------------------------------------
    // F01-F16 (al-runner issue 6924): the held host has OnQueryClosePage (trigger and OnQueryClosePageEvent subscriber) and is closed at
    //   the END of the test (TestPage left open), and a flag gate as a partner suite uses it. Objects "PGA HE *" (99633-99636) at the end
    //   of this file. The first test of a pair opens the host and leaves it open (or closes it: the control rows), the second test reads
    //   the log the end of the first one left behind (a.end), the gate flag, then opens "PGA HE Other Host" with the same factbox part
    //   and logs whether its factbox event reaches the held host's CurrPage.Fact.Page procedure (b.second), then calls that procedure
    //   from the test body (b.direct). Values measured on BC 27.5, 28.5 and 29.0 (the same on all three). Among them:
    //   when the host closes (end of test or TestPage.Close), the factbox part's OnClosePage runs right after OnQueryClosePage
    //   and its subscriber, before the host's own OnClosePage (f2.close;q1.close;sub.close).
    // Not measured: an OnQueryClosePage trigger that asks a Confirm without a ConfirmHandler at the end of a test (it would fail the
    //   first test after its body, which no assertion can pin), a factbox part hidden by a Visible expression (HeldSenderPartAccess.al
    //   measures hidden and visible for the explicit close), Page.Run / RunModal hosts, a held host reached from a test codeunit other
    //   than the one that opened it, a held host that is a page extension procedure, a second host page whose own subscribers turn
    //   the flag on.

    // The shape of al-runner issue 6924: a host with OnQueryClosePage opened with OpenView, left open, the flag gate on.
    [Test]
    procedure F01_QcHostOpenView_LeftOpenAtTestEnd_Gated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE QC Host";
    begin
        Initialize(true);
        Subs.Setup(1, true, true);
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save();
        // no Close(): the page closes when the test ends
    end;

    // CLAIM: QC host opened with OpenView and left open (gated): at the test end BC asks OnQueryClosePage (OK) and closes host and part; the next test's other host opens and its gated factbox does not reach the held host.
    [Test]
    procedure F02_QcHostOpenView_LeftOpenAtTestEnd_Gated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'q1.open;sub.open;f2.open;q1.getrec(H1);sub.hold;q1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);q1.upd;f2.refresh(H1,n=1);ret=1;T:end;');
        Observer.Expect('a.end', 'q1.qc(OK);sub.qclose;f2.close;q1.close;sub.close;');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);T:opened;');
        Observer.Expect('b.direct', '2');
        Observer.Verify();
    end;

    // As F01 with OpenEdit.
    [Test]
    procedure F03_QcHostOpenEdit_LeftOpenAtTestEnd_Gated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE QC Host";
    begin
        Initialize(true);
        Subs.Setup(1, true, true);
        Host.OpenEdit();
        Subs.Add('T:end');
        Subs.Save();
        // no Close(): the page closes when the test ends
    end;

    // CLAIM: As F02 with OpenEdit: the same close at the test end and the same second host log.
    [Test]
    procedure F04_QcHostOpenEdit_LeftOpenAtTestEnd_Gated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'q1.open;sub.open;f2.open;q1.getrec(H1);sub.hold;q1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);q1.upd;f2.refresh(H1,n=1);ret=1;T:end;');
        Observer.Expect('a.end', 'q1.qc(OK);sub.qclose;f2.close;q1.close;sub.close;');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);T:opened;');
        Observer.Expect('b.direct', '2');
        Observer.Verify();
    end;

    // As F01 without the gate: the factbox subscriber always calls the held host.
    [Test]
    procedure F05_QcHostOpenView_LeftOpenAtTestEnd_Ungated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE QC Host";
    begin
        Initialize(true);
        Subs.Setup(1, false, true);
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save();
        // no Close(): the page closes when the test ends
    end;

    // CLAIM: QC host left open, ungated: closed at the test end as in F02; the next test's factbox still reaches the closed held host and its part (refresh n=2), no error.
    [Test]
    procedure F06_QcHostOpenView_LeftOpenAtTestEnd_Ungated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'q1.open;sub.open;f2.open;q1.getrec(H1);sub.hold;q1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);q1.upd;f2.refresh(H1,n=1);ret=1;T:end;');
        Observer.Expect('a.end', 'q1.qc(OK);sub.qclose;f2.close;q1.close;sub.close;');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);q1.upd;f2.refresh(H1,n=2);ret=2;T:opened;');
        Observer.Expect('b.direct', '3');
        Observer.Verify();
    end;

    // As F01 with a host that has no OnQueryClosePage trigger.
    [Test]
    procedure F07_PlainHostOpenView_LeftOpenAtTestEnd_Gated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE Plain Host";
    begin
        Initialize(true);
        Subs.Setup(2, true, true);
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save();
        // no Close(): the page closes when the test ends
    end;

    // CLAIM: Host without OnQueryClosePage left open (gated): closed at the test end without an OnQueryClosePage call; the next test's other host opens without reaching it.
    [Test]
    procedure F08_PlainHostOpenView_LeftOpenAtTestEnd_Gated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'p1.open;sub.open;f2.open;p1.getrec(H1);sub.hold;p1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);p1.upd;f2.refresh(H1,n=1);ret=1;T:end;');
        Observer.Expect('a.end', 'sub.qclose;f2.close;p1.close;sub.close;');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);T:opened;');
        Observer.Expect('b.direct', '2');
        Observer.Verify();
    end;

    // As F07 without the gate.
    [Test]
    procedure F09_PlainHostOpenView_LeftOpenAtTestEnd_Ungated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE Plain Host";
    begin
        Initialize(true);
        Subs.Setup(2, false, true);
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save();
        // no Close(): the page closes when the test ends
    end;

    // CLAIM: Host without OnQueryClosePage left open, ungated: the next test's factbox still reaches the closed held host and its part (refresh n=2), no error.
    [Test]
    procedure F10_PlainHostOpenView_LeftOpenAtTestEnd_Ungated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'p1.open;sub.open;f2.open;p1.getrec(H1);sub.hold;p1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);p1.upd;f2.refresh(H1,n=1);ret=1;T:end;');
        Observer.Expect('a.end', 'sub.qclose;f2.close;p1.close;sub.close;');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);p1.upd;f2.refresh(H1,n=2);ret=2;T:opened;');
        Observer.Expect('b.direct', '3');
        Observer.Verify();
    end;

    // As F01 with OnQueryClosePage answering false (the close is vetoed).
    [Test]
    procedure F11_QcHostVetoes_LeftOpenAtTestEnd_Gated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE QC Host";
    begin
        Initialize(true);
        Subs.Setup(1, true, false);
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save();
        // no Close(): the page closes when the test ends
    end;

    // CLAIM: QC host whose OnQueryClosePage vetoes, left open (gated): at the test end OnQueryClosePage is asked and no close event follows; the next test's other host opens without reaching it.
    [Test]
    procedure F12_QcHostVetoes_LeftOpenAtTestEnd_Gated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'q1.open;sub.open;f2.open;q1.getrec(H1);sub.hold;q1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);q1.upd;f2.refresh(H1,n=1);ret=1;T:end;');
        Observer.Expect('a.end', 'q1.qc(OK);sub.qclose;');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);T:opened;');
        Observer.Expect('b.direct', '2');
        Observer.Verify();
    end;

    // Control: as F01 with TestPage.Close() in the test body.
    [Test]
    procedure F13_QcHostOpenView_ExplicitClose_Gated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE QC Host";
    begin
        Initialize(true);
        Subs.Setup(1, true, true);
        Host.OpenView();
        Subs.Add('T:close');
        Host.Close();
        Subs.Add('T:end');
        Subs.Save();
    end;

    // CLAIM: Control, gated: TestPage.Close() in the test body runs OnQueryClosePage and the close events there, nothing runs at the test end; the next test's other host opens without reaching it.
    [Test]
    procedure F14_QcHostOpenView_ExplicitClose_Gated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'q1.open;sub.open;f2.open;q1.getrec(H1);sub.hold;q1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);q1.upd;f2.refresh(H1,n=1);ret=1;T:close;q1.qc(OK);sub.qclose;f2.close;q1.close;sub.close;T:end;');
        Observer.Expect('a.end', '');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);T:opened;');
        Observer.Expect('b.direct', '2');
        Observer.Verify();
    end;

    // Control: as F05 with TestPage.Close() in the test body.
    [Test]
    procedure F15_QcHostOpenView_ExplicitClose_Ungated()
    var
        Subs: Codeunit "PGA HE Subs";
        Host: TestPage "PGA HE QC Host";
    begin
        Initialize(true);
        Subs.Setup(1, false, true);
        Host.OpenView();
        Subs.Add('T:close');
        Host.Close();
        Subs.Add('T:end');
        Subs.Save();
    end;

    // CLAIM: Control, ungated: after TestPage.Close() in the test body the next test's factbox still reaches the closed held host and its part (refresh n=2), no error.
    [Test]
    procedure F16_QcHostOpenView_ExplicitClose_Ungated_NextTestSecondHost()
    begin
        Initialize(false);
        HeSecondHost();
        Observer.Expect('a.open', 'q1.open;sub.open;f2.open;q1.getrec(H1);sub.hold;q1.curr(H1);sub.curr;f2.curr(H1);sub.fact(enabled=Yes);q1.upd;f2.refresh(H1,n=1);ret=1;T:close;q1.qc(OK);sub.qclose;f2.close;q1.close;sub.close;T:end;');
        Observer.Expect('a.end', '');
        Observer.Expect('b.enabled', 'No');
        Observer.Expect('b.second', 'o3.open;f4.open;o3.curr(H1);f4.curr(H1);sub.fact(enabled=No);q1.upd;f2.refresh(H1,n=2);ret=2;T:opened;');
        Observer.Expect('b.direct', '3');
        Observer.Verify();
    end;

    local procedure HeSecondHost()
    var
        Subs: Codeunit "PGA HE Subs";
        Other: TestPage "PGA HE Other Host";
        Returned: Integer;
    begin
        Observer.Observe('a.open', Subs.TakeSaved());
        Observer.Observe('a.end', Subs.Take());
        Observer.Observe('b.enabled', Format(Subs.IsEnabled()));
        Other.OpenView();
        Subs.Add('T:opened');
        Observer.Observe('b.second', Subs.Take());
        if Subs.TryUpd(Returned) then
            Observer.Observe('b.direct', Format(Returned))
        else
            Observer.ObserveError('b.direct');
        Subs.Take();
        Other.Close();
        Subs.Take();
    end;
}

// ---------------------------------------------------------------------------------------------------------------------------------
// Objects of tests F01-F16 above (al-runner issue 6924, a partner suite's Data Check factbox shape).
//   - "PGA HE QC Host" and "PGA HE Plain Host" are card pages with the factbox part "PGA HE Fact"; the QC host declares OnQueryClosePage
//     (its answer comes from Subs.GetQcAnswer()), the plain host does not. Both log OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord,
//     OnClosePage and raise OnHostGotRecord (IncludeSender) in OnAfterGetRecord.
//   - "PGA HE Subs" (SingleInstance) holds the host from `sender` of OnHostGotRecord, sets Enabled true in the host's OnOpenPageEvent and
//     OnAfterGetCurrRecordEvent subscribers and false in its OnQueryClosePageEvent subscriber, logs
//     OnClosePageEvent, and in the factbox's OnFactRecord subscriber leaves when gated and not Enabled, else calls the held host's
//     UpdFact(), which does CurrPage.Fact.Page.RefreshPageData(), in a TryFunction (ret=<n> or err=<code>|<text>).
//   - "PGA HE Other Host" is a second card page with the same factbox part and no subscribers of its own.
//   Log tokens: q<N>/p<N>/o<N> host instances, f<N> factbox instances (numbered when their code first runs), sub.* the subscribers,
//   T:* the test's own steps.
// local object: the page triggers, the OnQueryClosePage trigger, the page events and the SingleInstance holder are what the probe checks

codeunit 99633 "PGA HE Subs"
{
    SingleInstance = true;

    var
        HeldQc: Page "PGA HE QC Host";
        HeldPlain: Page "PGA HE Plain Host";
        HeldKind: Integer;
        Gated: Boolean;
        QcAnswer: Boolean;
        Enabled: Boolean;
        Counter: Integer;
        Log: Text;
        Saved: Text;

    procedure Setup(NewHeldKind: Integer; NewGated: Boolean; NewQcAnswer: Boolean)
    begin
        Clear(HeldQc);
        Clear(HeldPlain);
        HeldKind := NewHeldKind;
        Gated := NewGated;
        QcAnswer := NewQcAnswer;
        Enabled := false;
        Counter := 0;
        Log := '';
        Saved := '';
    end;

    procedure GetQcAnswer(): Boolean
    begin
        exit(QcAnswer);
    end;

    procedure IsEnabled(): Boolean
    begin
        exit(Enabled);
    end;

    procedure NextNo(): Integer
    begin
        Counter += 1;
        exit(Counter);
    end;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Log;
        Log := '';
        exit(R);
    end;

    procedure Save()
    begin
        Saved := Log;
        Log := '';
    end;

    procedure TakeSaved(): Text
    var
        R: Text;
    begin
        R := Saved;
        Saved := '';
        exit(R);
    end;

    [TryFunction]
    procedure TryUpd(var Returned: Integer)
    begin
        case HeldKind of
            1:
                Returned := HeldQc.UpdFact();
            2:
                Returned := HeldPlain.UpdFact();
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE QC Host", OnHostGotRecord, '', false, false)]
    local procedure QcOnHostGotRecord(sender: Page "PGA HE QC Host")
    begin
        Add('sub.hold');
        HeldQc := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE Plain Host", OnHostGotRecord, '', false, false)]
    local procedure PlainOnHostGotRecord(sender: Page "PGA HE Plain Host")
    begin
        Add('sub.hold');
        HeldPlain := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE QC Host", OnOpenPageEvent, '', false, false)]
    local procedure QCOnOpenPageEvent()
    begin
        Add('sub.open');
        Enabled := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE QC Host", OnAfterGetCurrRecordEvent, '', false, false)]
    local procedure QCOnAfterGetCurrRecordEvent()
    begin
        Add('sub.curr');
        Enabled := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE QC Host", OnQueryClosePageEvent, '', false, false)]
    local procedure QCOnQueryClosePageEvent()
    begin
        Add('sub.qclose');
        Enabled := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE QC Host", OnClosePageEvent, '', false, false)]
    local procedure QCOnClosePageEvent()
    begin
        Add('sub.close');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE Plain Host", OnOpenPageEvent, '', false, false)]
    local procedure PlainOnOpenPageEvent()
    begin
        Add('sub.open');
        Enabled := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE Plain Host", OnAfterGetCurrRecordEvent, '', false, false)]
    local procedure PlainOnAfterGetCurrRecordEvent()
    begin
        Add('sub.curr');
        Enabled := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE Plain Host", OnQueryClosePageEvent, '', false, false)]
    local procedure PlainOnQueryClosePageEvent()
    begin
        Add('sub.qclose');
        Enabled := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE Plain Host", OnClosePageEvent, '', false, false)]
    local procedure PlainOnClosePageEvent()
    begin
        Add('sub.close');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA HE Fact", OnFactRecord, '', false, false)]
    local procedure FactOnFactRecord(var sender: Page "PGA HE Fact"; DocNo: Code[10])
    var
        Returned: Integer;
    begin
        Add('sub.fact(enabled=' + Format(Enabled) + ')');
        if Gated and not Enabled then
            exit;
        if TryUpd(Returned) then
            Add('ret=' + Format(Returned))
        else
            Add('err=' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;
}

page 99633 "PGA HE Fact"
{
    PageType = CardPart;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    var
        Subs: Codeunit "PGA HE Subs";
        MyNo: Integer;
        Refreshes: Integer;

    trigger OnOpenPage()
    begin
        Subs.Add(Me() + '.open');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Subs.Add(Me() + '.curr(' + Rec."No." + ')');
        OnFactRecord(Rec."No.");
    end;

    trigger OnClosePage()
    begin
        Subs.Add(Me() + '.close');
    end;

    procedure RefreshPageData(): Integer
    begin
        Refreshes += 1;
        Subs.Add(Me() + '.refresh(' + Rec."No." + ',n=' + Format(Refreshes) + ')');
        exit(Refreshes);
    end;

    local procedure Me(): Text
    begin
        if MyNo = 0 then
            MyNo := Subs.NextNo();
        exit('f' + Format(MyNo));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnFactRecord(DocNo: Code[10])
    begin
    end;
}

page 99634 "PGA HE QC Host"
{
    PageType = Card;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Fact; "PGA HE Fact")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Subs: Codeunit "PGA HE Subs";
        MyNo: Integer;

    trigger OnOpenPage()
    begin
        Subs.Add(Me() + '.open');
    end;

    trigger OnAfterGetRecord()
    begin
        Subs.Add(Me() + '.getrec(' + Rec."No." + ')');
        OnHostGotRecord();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Subs.Add(Me() + '.curr(' + Rec."No." + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Add(Me() + '.qc(' + Format(CloseAction) + ')');
        exit(Subs.GetQcAnswer());
    end;

    trigger OnClosePage()
    begin
        Subs.Add(Me() + '.close');
    end;

    procedure UpdFact(): Integer
    begin
        Subs.Add(Me() + '.upd');
        exit(CurrPage.Fact.Page.RefreshPageData());
    end;

    local procedure Me(): Text
    begin
        if MyNo = 0 then
            MyNo := Subs.NextNo();
        exit('q' + Format(MyNo));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 99635 "PGA HE Plain Host"
{
    PageType = Card;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Fact; "PGA HE Fact")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Subs: Codeunit "PGA HE Subs";
        MyNo: Integer;

    trigger OnOpenPage()
    begin
        Subs.Add(Me() + '.open');
    end;

    trigger OnAfterGetRecord()
    begin
        Subs.Add(Me() + '.getrec(' + Rec."No." + ')');
        OnHostGotRecord();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Subs.Add(Me() + '.curr(' + Rec."No." + ')');
    end;

    trigger OnClosePage()
    begin
        Subs.Add(Me() + '.close');
    end;

    procedure UpdFact(): Integer
    begin
        Subs.Add(Me() + '.upd');
        exit(CurrPage.Fact.Page.RefreshPageData());
    end;

    local procedure Me(): Text
    begin
        if MyNo = 0 then
            MyNo := Subs.NextNo();
        exit('p' + Format(MyNo));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 99636 "PGA HE Other Host"
{
    PageType = Card;
    SourceTable = "PGA HA Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Fact; "PGA HE Fact")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Subs: Codeunit "PGA HE Subs";
        MyNo: Integer;

    trigger OnOpenPage()
    begin
        Subs.Add(Me() + '.open');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Subs.Add(Me() + '.curr(' + Rec."No." + ')');
    end;

    local procedure Me(): Text
    begin
        if MyNo = 0 then
            MyNo := Subs.NextNo();
        exit('o' + Format(MyNo));
    end;
}
