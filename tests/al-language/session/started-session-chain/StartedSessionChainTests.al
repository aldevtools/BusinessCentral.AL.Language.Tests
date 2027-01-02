// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT SCH tables and codeunits of this folder.
// Probe: al-runner pull request 12131. How does BC end a chain of sessions that each start the next one? Each test sets up one
//   chain, starts its first session and waits until the chain stops writing rows. "started" is what the test's own StartSession
//   answers, "open" the sessions that reached the point where they start the next one, "answered" and "refused" the StartSession
//   calls of those sessions that returned and that returned false, "ran" the sessions whose codeunit ran.
// BC result (measured on BC 28.5 and 29.0):
//   1. A chain holds at most 13 sessions after the session that started the first one. The StartSession call of the 13th answers
//      false, with "Excessive recursive session creation detected" (see the error facts). The 13 sessions run their codeunit.
//   2. The same through OnCompanyOpen, OnAfterLogin, OnCompanyOpenCompleted, a mix of them, and through OnRun alone.
//   3. It counts depth, not sessions: 20 sessions started by one session all start, and a second chain starts from zero.
//   4. It also counts when each starter has already ended.
//   5. The statement form at that call raises. In OnCompanyOpen the failure goes up the chain and the test's own StartSession
//      answers false; in OnCompanyOpenCompleted and OnAfterLogin the session still runs its codeunit.
//   6. In the error text "original session ID" is the test's session and "current session ID" the session being refused.
//   7. The test's own StartSession in statement form, when that chain fails: a TryFunction returns false with DB:Ok and the
//      error wrapped once per company open that failed; under asserterror the error code and text are empty.
// The company-open subscribers do nothing unless a test of this codeunit set up a chain.
// BC 28 and later only: StartSession needs TestIsolation = Disabled, which BC 27 has no runner for.
#if BC28PLUS
codeunit 96079 "LT SCH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        // how a test makes its own StartSession call: empty (the answer is read), TRY or ASSERT (statement form)
        TestCall: Code[10];
        // the test observes its own SessionId variable, which holds -5 before its call
        ReadId: Boolean;

    [Test]
    procedure StartSession_ChainOfTwelve_AllAnswerTrue()
    begin
        Chain('', 12, 'OPEN', '', 0, 37, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '12');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOfThirteen_LastAnswersFalse()
    begin
        Chain('', 13, 'OPEN', '', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOfSeventeen_EndsAtThirteen()
    begin
        Chain('', 17, 'OPEN', '', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOfFifty_EndsAtThirteen()
    begin
        Chain('', 50, 'OPEN', '', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOnAfterLogin_Twelve()
    begin
        Chain('', 12, 'LOGIN', '', 0, 37, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '12');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOnAfterLogin_Fourteen()
    begin
        Chain('', 14, 'LOGIN', '', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOnCompleted_Twelve()
    begin
        Chain('', 12, 'DONE', '', 0, 37, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '12');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOnCompleted_Fourteen()
    begin
        Chain('', 14, 'DONE', '', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainMixedEvents_Fourteen()
    begin
        Chain('', 14, 'ALT', '', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_TwoChains_EachCountsFromZero()
    begin
        Chain('first ', 12, 'OPEN', '', 0, 37, false);
        Chain('second ', 17, 'OPEN', '', 0, 39, true);
        Chain('third ', 12, 'OPEN', '', 0, 37, false);
        Observer.Expect('first started', 'Yes |');
        Observer.Expect('first open', '12');
        Observer.Expect('first answered', '12');
        Observer.Expect('first ran', '13');
        Observer.Expect('first refused', '0');
        Observer.Expect('second started', 'Yes |');
        Observer.Expect('second open', '13');
        Observer.Expect('second answered', '13');
        Observer.Expect('second ran', '13');
        Observer.Expect('second refused', '1');
        Observer.Expect('second refusedAt', '13');
        Observer.Expect('second error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('second ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Expect('third started', 'Yes |');
        Observer.Expect('third open', '12');
        Observer.Expect('third answered', '12');
        Observer.Expect('third ran', '13');
        Observer.Expect('third refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_TwoPerLevelDepthFive_AllStart()
    begin
        Chain('', 5, 'OPEN', 'TREE', 2, 92, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '31');
        Observer.Expect('answered', '30');
        Observer.Expect('ran', '31');
        Observer.Expect('refused', '0');
        Observer.Expect('perDepth', '1/2/4/8/16/');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_TwentyFromOneSession_AllStart()
    begin
        Chain('', 2, 'OPEN', 'TREE', 20, 62, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '21');
        Observer.Expect('answered', '20');
        Observer.Expect('ran', '21');
        Observer.Expect('refused', '0');
        Observer.Expect('perDepth', '1/20/0/0/0/');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOfOnRun_Thirteen()
    begin
        Chain('', 13, 'OPEN', 'RUN', 0, 25, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '0');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_ChainOfOnRun_Thirty()
    begin
        Chain('', 30, 'OPEN', 'RUN', 0, 26, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '0');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_StarterEnded_StillCounts()
    begin
        Chain('', 17, 'OPEN', 'RUNWAIT', 0, 26, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '0');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Expect('starterEnded', '12');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_FromOnRunAtTheEnd_AnswersFalse()
    begin
        Chain('', 12, 'OPEN', 'AFTER', 0, 38, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '12');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Expect('fromOnRun', 'No 19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('fromOnRun ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_StatementOnOpen_Twelve()
    begin
        Chain('', 12, 'OPEN', 'STMT', 0, 37, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '12');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_StatementOnOpen_Thirteen()
    begin
        Chain('', 13, 'OPEN', 'STMT', 0, 13, true);
        Observer.Expect('started', 'No |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_StatementOnCompleted_Runs()
    begin
        Chain('', 13, 'DONE', 'STMT', 0, 38, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_StatementOnAfterLogin_Runs()
    begin
        Chain('', 13, 'LOGIN', 'STMT', 0, 38, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_StatementInTryFunction_Error()
    begin
        Chain('', 13, 'OPEN', 'TRY', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionTwelve_Recurses900()
    begin
        Chain('', 12, 'OPEN', 'DEEP', 0, 38, false);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '12');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Expect('recursion', '900');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_OwnStatementInTryFunction_WrappedError()
    begin
        TestCall := 'TRY';
        Chain('', 13, 'OPEN', 'STMT', 0, 13, true);
        Observer.Expect('started', 'No DB:Ok');
        Observer.Expect('wrapped', 'Yes 13 Yes, original is the test: Yes, current is a new one: Yes');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_OwnStatementAssertError_EmptyError()
    begin
        TestCall := 'ASSERT';
        Chain('', 13, 'OPEN', 'STMT', 0, 13, true);
        Observer.Expect('started', '|');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Verify();
    end;

    // The SessionId variable (measured on a standalone app, BC 28.5 and 29.0, with 0 and with -5 before the call): a call of
    // the test whose session did not open leaves that session's id, a call refused at the limit leaves the value.
    [Test]
    procedure StartSession_SessionIdOwnFunctionNotOpened_IsTheFirstSession()
    begin
        ReadId := true;
        Chain('', 13, 'OPEN', 'STMT', 0, 13, true);
        Observer.Expect('started', 'No |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Expect('id', 'old No, first session Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdOwnStatementInTryFunction_IsTheFirstSession()
    begin
        TestCall := 'TRY';
        ReadId := true;
        Chain('', 13, 'OPEN', 'STMT', 0, 13, true);
        Observer.Expect('started', 'No DB:Ok');
        Observer.Expect('wrapped', 'Yes 13 Yes, original is the test: Yes, current is a new one: Yes');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Expect('id', 'old No, first session Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdOwnStatementAssertError_IsTheFirstSession()
    begin
        TestCall := 'ASSERT';
        ReadId := true;
        Chain('', 13, 'OPEN', 'STMT', 0, 13, true);
        Observer.Expect('started', '|');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Expect('id', 'old No, first session Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdOwnFunctionPlainError_IsTheFirstSession()
    begin
        ReadId := true;
        Chain('', 1, 'OPEN', 'ERR', 0, 1, true);
        Observer.Expect('started', 'No |');
        Observer.Expect('open', '1');
        Observer.Expect('answered', '0');
        Observer.Expect('ran', '0');
        Observer.Expect('refused', '0');
        Observer.Expect('id', 'old No, first session Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdInSubscriberPlainError_IsTheNextSession()
    begin
        Chain('', 2, 'OPEN', 'ERR', 0, 5, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '2');
        Observer.Expect('answered', '1');
        Observer.Expect('ran', '1');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '1');
        Observer.Expect('error', '|');
        Observer.Expect('ids', 'original is the test: No, current is a new one: No');
        Observer.Expect('sid', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdAtTheLimitFunction_KeepsItsValue()
    begin
        Chain('', 13, 'OPEN', 'SIDF', 0, 40, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Expect('sid', '-5');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdAtTheLimitInTryFunction_KeepsItsValue()
    begin
        Chain('', 13, 'OPEN', 'SIDT', 0, 40, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '13');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '1');
        Observer.Expect('refusedAt', '13');
        Observer.Expect('error', '19@1439|Excessive recursive session creation detected, original session ID: , current session ID: .\r\n\r\nThis can occur, for example, if a session creates a new session inside the ''OnBeforeCompanyOpen'' trigger.');
        Observer.Expect('ids', 'original is the test: Yes, current is a new one: Yes');
        Observer.Expect('sid', '-5');
        Observer.Verify();
    end;

    [Test]
    procedure StartSession_SessionIdAtTheLimitAssertError_KeepsItsValue()
    begin
        Chain('', 13, 'OPEN', 'SIDA', 0, 39, true);
        Observer.Expect('started', 'Yes |');
        Observer.Expect('open', '13');
        Observer.Expect('answered', '12');
        Observer.Expect('ran', '13');
        Observer.Expect('refused', '0');
        Observer.Expect('sid', '-5');
        Observer.Verify();
    end;

    local procedure Chain(Part: Text; N: Integer; Ev: Code[10]; Mode: Code[10]; Kids: Integer; LastRows: Integer; MoreCouldFollow: Boolean)
    var
        Setup: Record "LT SCH Setup";
        R: Record "LT SCH Row";
        State: Codeunit "LT SCH State";
        Id: Integer;
        Ok: Boolean;
        Err: Text;
        ErrorText: Text;
    begin
        Setup.DeleteAll();
        R.DeleteAll();
        Setup.Ev := Ev;
        Setup.Mode := Mode;
        Setup.N := N;
        Setup.Kids := Kids;
        Setup.NextDepth := 1;
        Setup.TestSession := SessionId();
        Setup.TestCompany := CopyStr(CompanyName(), 1, MaxStrLen(Setup.TestCompany));
        Setup.Deadline := CurrentDateTime() + 90000;
        Setup.Insert();
        Commit();
        ClearLastError();
        Id := -5;
        case TestCall of
            'TRY':
                Ok := TryStartOwn(Id);
            'ASSERT':
                asserterror StartSession(Id, Codeunit::"LT SCH Ran");
            else
                Ok := StartSession(Id, Codeunit::"LT SCH Ran");
        end;
        Err := State.ErrText();
        ErrorText := GetLastErrorText();
        // wait for the last row the chain writes, then, when it could write more, a short time without one
        repeat
            Sleep(100);
            Commit();
            SelectLatestVersion();
        until (R.Count() >= LastRows) or (CurrentDateTime() > Setup.Deadline + 5000);
        if MoreCouldFollow then begin
            Sleep(QuietTimeMs());
            Commit();
            SelectLatestVersion();
        end;
        case TestCall of
            'TRY':
                begin
                    Observer.Observe(Part + 'started', Format(Ok) + ' ' + GetLastErrorCode());
                    Observer.Observe(Part + 'wrapped', Wrapped(ErrorText) + ', ' +
                        Ids(State.IdAfter(ErrorText, 'original session ID: '), State.IdAfter(ErrorText, 'current session ID: ')));
                end;
            'ASSERT':
                Observer.Observe(Part + 'started', Err);
            else
                Observer.Observe(Part + 'started', Format(Ok) + ' ' + Err);
        end;
        Observer.Observe(Part + 'open', Format(RowsOf('OPEN')));
        Observer.Observe(Part + 'answered', Format(RowsOf('RET')));
        Observer.Observe(Part + 'ran', Format(RowsOf('RUN')));
        R.SetRange(Kind, 'RET');
        R.SetRange(Ok, false);
        Observer.Observe(Part + 'refused', Format(R.Count()));
        if R.FindFirst() then begin
            Observer.Observe(Part + 'refusedAt', Format(R.Pos));
            Observer.Observe(Part + 'error', R.Txt);
            Observer.Observe(Part + 'ids', Ids(R.OriginalId, R.CurrentId));
        end;
        R.Reset();
        if ReadId then begin
            R.SetRange(Kind, 'OPEN');
            R.SetRange(Pos, 1);
            if R.FindFirst() then;
            Observer.Observe(Part + 'id', 'old ' + Format(Id = -5) + ', first session ' + Format(Id = R.Sid));
            R.Reset();
        end;
        R.SetRange(Kind, 'SID');
        if R.FindFirst() then
            Observer.Observe(Part + 'sid', R.Txt);
        R.Reset();
        if Mode = 'TREE' then
            Observer.Observe(Part + 'perDepth', PerDepth());
        if Mode = 'RUNWAIT' then begin
            R.SetRange(Kind, 'RUN');
            R.SetRange(Txt, 'false');
            Observer.Observe(Part + 'starterEnded', Format(R.Count()));
            R.Reset();
        end;
        R.SetRange(Kind, 'AFTER');
        if R.FindFirst() then begin
            Observer.Observe(Part + 'fromOnRun', Format(R.Ok) + ' ' + R.Txt);
            Observer.Observe(Part + 'fromOnRun ids', Ids(R.OriginalId, R.CurrentId));
        end;
        R.SetRange(Kind, 'DEEP');
        if R.FindFirst() then
            Observer.Observe(Part + 'recursion', R.Txt);
        Setup.DeleteAll();
        R.Reset();
        R.DeleteAll();
        Commit();
        TestCall := '';
        ReadId := false;
    end;

    // The longest time between two rows of a chain measured on BC 28.5 is 114 ms.
    local procedure QuietTimeMs(): Integer
    begin
        exit(2000);
    end;

    // "original" is the test's session. "current" is the session being refused: no session of the chain, above the last one.
    local procedure Ids(OriginalId: Integer; CurrentId: Integer): Text
    var
        R: Record "LT SCH Row";
        Last: Integer;
    begin
        if R.FindSet() then
            repeat
                if R.Sid > Last then
                    Last := R.Sid;
            until R.Next() = 0;
        exit('original is the test: ' + Format(OriginalId = SessionId()) + ', current is a new one: ' + Format(CurrentId > Last));
    end;

    // How often the text says that opening this company failed, each time around the next error.
    local procedure Wrapped(ErrorText: Text): Text
    var
        Level: Text;
        Count: Integer;
        First: Boolean;
    begin
        Level := 'While opening company ''' + CompanyName() + ''', the following error occurred: ''';
        First := StrPos(ErrorText, Level) = 1;
        while StrPos(ErrorText, Level) > 0 do begin
            Count += 1;
            ErrorText := CopyStr(ErrorText, StrPos(ErrorText, Level) + StrLen(Level));
        end;
        exit(Format(First) + ' ' + Format(Count) + ' ' + Format(StrPos(ErrorText, 'Excessive recursive session creation detected, ') = 1));
    end;

    [TryFunction]
    local procedure TryStartOwn(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SCH Ran");
    end;

    local procedure RowsOf(RowKind: Code[10]): Integer
    var
        R: Record "LT SCH Row";
    begin
        R.SetRange(Kind, RowKind);
        exit(R.Count());
    end;

    local procedure PerDepth() Result: Text
    var
        R: Record "LT SCH Row";
        I: Integer;
    begin
        for I := 1 to 5 do begin
            R.SetRange(Kind, 'OPEN');
            R.SetRange(Pos, I);
            Result += Format(R.Count()) + '/';
        end;
    end;
}
#endif
