// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT IE9 Log, LT IE9 Static Subs, LT IE9 Static Subs Skip, LT IE9 SI Counter, LT IE9 Manual Subs,
//   LT IE9 Manual SI Subs (SiInitEventObjects.al).
// Probe (al-runner issue 9910): is "System Initialization".OnAfterInitialization raised in the test session, how often (per session,
//   per test codeunit, per test), in which order against OnCompanyOpen, OnAfterLogin and OnCompanyOpenCompleted, under each
//   RequiredTestIsolation of the test codeunit, and for which subscriber kinds (static with both Skip flags false or true, a
//   SingleInstance counter, manual binding). The install session is pinned in install-upgrade/IsInstallSessionTests.al.
// Measured with a standalone app on BC 27.5, 28.5 and 29.0 (same result on all three), local CI setup; the corpus PR run confirms it.
// BC result: OnAfterInitialization is raised once in the test session, before the first test codeunit's OnRun trigger, and not
//   again for later tests or later test codeunits (count 1 everywhere, also in test codeunits with RequiredTestIsolation =
//   Function, Disabled or Codeunit). Order: OnAfterInitialization (raised from System Application's OnCompanyOpen subscriber, so
//   before this app's OnCompanyOpen subscriber), OnCompanyOpen, OnAfterLogin, OnCompanyOpenCompleted. Execution context Normal and
//   a company is open in each. "System Initialization".IsInProgress() is true inside OnAfterInitialization and OnAfterLogin, false
//   inside the Company Triggers subscribers and in the test. A static subscriber with SkipOnMissingLicense/Permission true runs once
//   too. Manual-binding subscribers (plain and SingleInstance) are never called: not at session start (unbound), and not after
//   BindSubscription in a test (the event is not raised again).
// BC versions: 27 - 29
codeunit 76770 "LT IE9 Tests A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        LogAtOnRun: Text;
        OnRunCalls: Integer;

    trigger OnRun()
    var
        Log: Codeunit "LT IE9 Log";
    begin
        OnRunCalls += 1;
        LogAtOnRun := Log.AsText();
    end;

    [Test]
    procedure A1_FirstTest_LoginLog()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
        SysInit: Codeunit "System Initialization";
    begin
        Observer.Observe('log', Log.AsText());
        Observer.Observe('log at codeunit OnRun', LogAtOnRun);
        Observer.Observe('OnRun calls', Format(OnRunCalls));
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('init skip flags count', Format(Log.SkipFlagsCount()));
        Observer.Observe('login count', Format(Log.CountOf('Login')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Observe('in progress in test', Format(SysInit.IsInProgress()));
        Observer.Expect('log', 'Init[ctx=Normal,prog=Yes,company=Yes];CompanyOpen[ctx=Normal,prog=No,company=Yes];Login[ctx=Normal,prog=Yes,company=Yes];CompanyOpenCompleted[ctx=Normal,prog=No,company=Yes];');
        Observer.Expect('log at codeunit OnRun', 'Init[ctx=Normal,prog=Yes,company=Yes];CompanyOpen[ctx=Normal,prog=No,company=Yes];Login[ctx=Normal,prog=Yes,company=Yes];CompanyOpenCompleted[ctx=Normal,prog=No,company=Yes];');
        Observer.Expect('OnRun calls', '1');
        Observer.Expect('init count', '1');
        Observer.Expect('init skip flags count', '1');
        Observer.Expect('login count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Expect('in progress in test', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure A2_SecondTest_SameCounts()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
    begin
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('login count', Format(Log.CountOf('Login')));
        Observer.Observe('company open count', Format(Log.CountOf('CompanyOpen')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Expect('init count', '1');
        Observer.Expect('login count', '1');
        Observer.Expect('company open count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ManualSubscribers_Bound_NotRaised()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Manual: Codeunit "LT IE9 Manual Subs";
        ManualSi: Codeunit "LT IE9 Manual SI Subs";
    begin
        Observer.Observe('manual calls before bind', Format(Log.CountOf('ManualInit') + Log.CountOf('ManualLogin') + Log.CountOf('ManualSiInit')));
        BindSubscription(Manual);
        BindSubscription(ManualSi);
        Observer.Observe('manual counter after bind', Format(Manual.Count()));
        Observer.Observe('manual single instance counter after bind', Format(ManualSi.Count()));
        Observer.Observe('manual calls after bind', Format(Log.CountOf('ManualInit') + Log.CountOf('ManualLogin') + Log.CountOf('ManualSiInit')));
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        UnbindSubscription(Manual);
        UnbindSubscription(ManualSi);
        Observer.Expect('manual calls before bind', '0');
        Observer.Expect('manual counter after bind', '0');
        Observer.Expect('manual single instance counter after bind', '0');
        Observer.Expect('manual calls after bind', '0');
        Observer.Expect('init count', '1');
        Observer.Verify();
    end;
}

codeunit 76771 "LT IE9 Tests B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        LogAtOnRun: Text;

    trigger OnRun()
    var
        Log: Codeunit "LT IE9 Log";
    begin
        LogAtOnRun := Log.AsText();
    end;

    [Test]
    procedure B1_SecondCodeunit_SameCounts()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
    begin
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('log at codeunit OnRun', LogAtOnRun);
        Observer.Observe('login count', Format(Log.CountOf('Login')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Expect('init count', '1');
        Observer.Expect('log at codeunit OnRun', 'Init[ctx=Normal,prog=Yes,company=Yes];CompanyOpen[ctx=Normal,prog=No,company=Yes];Login[ctx=Normal,prog=Yes,company=Yes];CompanyOpenCompleted[ctx=Normal,prog=No,company=Yes];');
        Observer.Expect('login count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Verify();
    end;
}

codeunit 76772 "LT IE9 Tests Req Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure C1_RequiredFunction_First()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
    begin
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Expect('init count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Verify();
    end;

    [Test]
    procedure C2_RequiredFunction_Second()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
    begin
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Expect('init count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Verify();
    end;
}

codeunit 76773 "LT IE9 Tests Req Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure D1_RequiredDisabled()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
    begin
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Expect('init count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Verify();
    end;
}

codeunit 76774 "LT IE9 Tests Req Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure E1_RequiredCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT IE9 Log";
        Counter: Codeunit "LT IE9 SI Counter";
    begin
        Observer.Observe('init count', Format(Log.CountOf('Init')));
        Observer.Observe('single instance counter', Format(Counter.Count()));
        Observer.Expect('init count', '1');
        Observer.Expect('single instance counter', '1');
        Observer.Verify();
    end;
}

