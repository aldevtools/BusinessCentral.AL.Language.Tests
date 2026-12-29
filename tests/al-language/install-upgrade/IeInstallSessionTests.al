// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A "LT IE Log", "LT IE Login Rows", "LT IE XA State", "LT IE Writer", "LT IE XA Subs"
//   (tests/al-language-xapp-a/IeXaInstallSessions.al); XApp D "LT IE XD Subs" (IeXdSubs.al); XApp B "LT IE XB Install" (IeXbInstall.al);
//   XApp T "LT IE XT Install", "LT IE XT Subs" (IeXtInstall.al); XApp E "LT IE XE Subs" (IeXeSubs.al).
// Probe: al-runner issue 9470 (runner PR 9620, "Install session events"). The install session of every cross-app fixture, not only
//   the main app's (IsInstallSessionTests.al pins the main app's): CI publishes A, D, B, C, N, T, E, XApp P, Q, R, U, V, M, F, the support app (S), then the main app (Z). The twin and TX apps publish before A: they have no letter.
//   A stage is the set of these apps NavApp.GetModuleInfo finds when a row is written; each stage is one app's install session.
//   Cell 1: an app with NO install code (E, and N, which also has no dependency and no subscriber). Cell 2: an app with ONLY
//   per-database install code (T). Cell 3: a later app with per-company install code (B) and subscribers of apps installed earlier,
//   with (A) and without (D) a dependency path to it. Review cell "transitive": D in the main app's session, reached only through C;
//   E and T have no dependency path to the main app. Review cell (a): a SingleInstance codeunit of A at each call of A's subscribers.
//   Review cell (b): rows A's OnAfterInitialization and OnAfterLogin subscribers write into a per-company table during install, read
//   in each declared company. Companies are tagged session company (the test's) and other company; no names.
//   Al-runner issue 10774 cells: what every call of every install session sees in "Signup Context Values" (System Application table 150,
//   the table Base Application's login subscriber "Checklist Events" reads) and in "User Login" (table 9008), and the same read in the test
//   session. The two tables are written by System Application's company-open and login subscribers for a Web, Windows, Desktop, Tablet
//   or Phone client only; the install sessions run with a SOAP client.
// Measured on BC 29.0 (BC on Linux, local observe of the CI leg), 2026-11-29, and on 27.5, 28.5 and 29.0 (local observe of the CI legs,
//   standalone single-app probe first), 2026-12-13, with the same result on all three:
//   - Every app's install is one session of its own (16 sessions, never the test session, context Install), including apps with no
//     install code. In each company (session company first, then the other company) it raises OnAfterInitialization,
//     OnCompanyOpen, OnAfterLogin, OnCompanyOpenCompleted, then runs the per-company install code. The per-database install code runs
//     last, with a blank company and no event before it; that holds for T too, which has only per-database code.
//   - NavApp.GetModuleInfo finds the app that is being installed in its own install session.
//   - The installing app's own subscribers run in its install session (A, D, T, E). The subscribers of every app installed earlier
//     run too, with or without a dependency path (D in B's session, D through C and E and T in the main app's session).
//     In each event A's subscriber ran before D's, D's before E's and E's before T's.
//   - A's SingleInstance codeunit is a new instance at the first call in each company of an install session (same session), and in
//     each later app's install session (D, B, C, N, T, E, XApp P, Q, R, M, F, the support app): it carries nothing from the company before or from an earlier
//     app's install.
//   - The rows A's OnAfterInitialization and OnAfterLogin subscribers wrote in each install session are in both companies.
//   - The order of the subscribers of different apps in one event is A, D, E, T. It is neither ascending codeunit id (T's subscriber
//     codeunit has a lower id than E's) nor install order (T is installed before E). IeOrderRuleTests.al measures the rule: app id as text,
//     ascending, dependencies first.
//   - "Signup Context Values" holds no row at any call of any install session (after every earlier app's company-open subscribers ran),
//     in either company and with a blank company; nothing an install session does writes it. "User Login" holds no row of the current
//     user in the install sessions (a blank company cannot read it). The test session, a Web client, has no row in "Signup Context
//     Values" either, and a row of the current user in "User Login".
// Not measured here (see the al-runner issue 9470 comment): an OnCompanyOpen subscriber that errors in an install session (it would
//   fail the publish of a CI fixture), a subscriber codeunit id below 151 (extension ids cannot be that low), apps installed by a
//   company data recipe.
// BC versions: 27 - 29
codeunit 50275 "LT IE Install Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Tag(Company: Text): Text
    begin
        if Company = '' then
            exit('blank');
        if Company = CompanyName() then
            exit('session company');
        exit('other company');
    end;

    local procedure Code(Kind: Text): Text
    begin
        case Kind of
            'OnAfterInitialization':
                exit('AI');
            'OnCompanyOpen':
                exit('CO');
            'OnAfterLogin':
                exit('AL');
            'OnCompanyOpenCompleted':
                exit('CC');
            'install per company':
                exit('IC');
            'install per database':
                exit('ID');
        end;
        exit(Kind);
    end;

    // The calls in the install session of one stage, in one company (session company, other company, blank), in write order:
    // <app>.<call> with AI OnAfterInitialization, CO OnCompanyOpen, AL OnAfterLogin, CC OnCompanyOpenCompleted, IC install per company,
    // ID install per database.
    local procedure Sequence(Stage: Text; CompanyTag: Text): Text
    var
        Log: Record "LT IE Log";
        Result: Text;
    begin
        Log.SetCurrentKey(Id);
        Log.SetRange(Stage, Stage);
        if Log.FindSet() then
            repeat
                if Tag(Log.Company) = CompanyTag then
                    Result += Log.App + '.' + Code(Log.Kind) + ' ';
            until Log.Next() = 0;
        exit(Result.TrimEnd());
    end;

    // The company tags of a stage in the order of their first row: does the session company come first?
    local procedure CompanyOrder(Stage: Text): Text
    var
        Log: Record "LT IE Log";
        Seen: List of [Text];
        Result: Text;
    begin
        Log.SetCurrentKey(Id);
        Log.SetRange(Stage, Stage);
        if Log.FindSet() then
            repeat
                if not Seen.Contains(Tag(Log.Company)) then begin
                    Seen.Add(Tag(Log.Company));
                    Result += Tag(Log.Company) + ';';
                end;
            until Log.Next() = 0;
        exit(Result);
    end;

    local procedure ObserveStage(var Observer: Codeunit "Probe Observer"; Stage: Text)
    begin
        Observer.Observe('company order', CompanyOrder(Stage));
        Observer.Observe('session company', Sequence(Stage, 'session company'));
        Observer.Observe('other company', Sequence(Stage, 'other company'));
        Observer.Observe('blank company', Sequence(Stage, 'blank'));
    end;

    // Neighbor of cell 1: XApp A's own install session (A has per-company and per-database install code); A's own subscribers.
    [Test]
    procedure InstallSession_XAppAOwn_EventsInEachCompany_OwnSubsRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'A');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI A.CO A.AL A.CC');
        Observer.Expect('other company', 'A.AI A.CO A.AL A.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 3: XApp D's own install session (D has install code); D's own subscribers and those of A (installed earlier).
    [Test]
    procedure InstallSession_XAppD_EventsInEachCompany_EarlierSubsRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'AD');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI A.CO D.CO A.AL D.AL A.CC');
        Observer.Expect('other company', 'A.AI A.CO D.CO A.AL D.AL A.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Cell 3: XApp B's install session (B has per-company install code, IeXbInstall.al); subscribers of A (a dependency of B) and of D
    // (no dependency path to B), against B's install code.
    [Test]
    procedure InstallSession_XAppB_EventsBeforePerCompanyCode_DbPartLast()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADB');
        Observer.Expect('company order', 'session company;other company;blank;');
        Observer.Expect('session company', 'A.AI A.CO D.CO A.AL D.AL A.CC B.IC');
        Observer.Expect('other company', 'A.AI A.CO D.CO A.AL D.AL A.CC B.IC');
        Observer.Expect('blank company', 'B.ID');
        Observer.Verify();
    end;

    // Neighbor of cell 3: XApp C's install session (C depends on A, B, D).
    [Test]
    procedure InstallSession_XAppC_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBC');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI A.CO D.CO A.AL D.AL A.CC');
        Observer.Expect('other company', 'A.AI A.CO D.CO A.AL D.AL A.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 1: XApp N's install session (no install code, no subscriber of its own, no dependency at all).
    [Test]
    procedure InstallSession_NoInstallCodeNoDeps_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCN');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI A.CO D.CO A.AL D.AL A.CC');
        Observer.Expect('other company', 'A.AI A.CO D.CO A.AL D.AL A.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Cell 2: XApp T's install session (T has ONLY per-database install code, IeXtInstall.al); T's own Company Triggers subscribers.
    [Test]
    procedure InstallSession_PerDatabaseOnly_EventsInEachCompanyFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNT');
        Observer.Expect('company order', 'session company;other company;blank;');
        Observer.Expect('session company', 'A.AI A.CO D.CO T.CO A.AL D.AL A.CC T.CC');
        Observer.Expect('other company', 'A.AI A.CO D.CO T.CO A.AL D.AL A.CC T.CC');
        Observer.Expect('blank company', 'T.ID');
        Observer.Verify();
    end;

    // Cell 1: XApp E's install session (E has NO install code, IeXeSubs.al); E's own subscribers.
    [Test]
    procedure InstallSession_NoInstallCode_EventsRun_OwnSubsRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTE');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 3: the install sessions of XApp M and XApp F (both depend on A only, installed after E, before the main app).
    [Test]
    procedure InstallSession_XAppM_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEPQRUVM');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    [Test]
    procedure InstallSession_XAppF_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEPQRUVMF');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 3: the install session of XApp P (no dependency, installed after E).
    [Test]
    procedure InstallSession_XAppP_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEP');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 3: the install session of XApp Q (depends on A, installed after P).
    [Test]
    procedure InstallSession_XAppQ_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEPQ');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 3: the install session of XApp R (depends on A, installed after Q).
    [Test]
    procedure InstallSession_XAppR_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEPQR');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Neighbor of cell 3: the install session of the support app (installed after F, before the main app).
    [Test]
    procedure InstallSession_SupportApp_EventsInEachCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEPQRUVMFS');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Review cell "transitive": the main app's install session. D is reached only through C (transitive dependency); E and T have no
    // dependency path to the main app.
    [Test]
    procedure InstallSession_MainApp_TransitiveAndUnrelatedSubsRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveStage(Observer, 'ADBCNTEPQRUVMFSZ');
        Observer.Expect('company order', 'session company;other company;');
        Observer.Expect('session company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('other company', 'A.AI E.AI A.CO D.CO E.CO T.CO A.AL D.AL E.AL A.CC E.CC T.CC');
        Observer.Expect('blank company', '');
        Observer.Verify();
    end;

    // Cells 1-3: one install session per app, never the test session; the stages in install order.
    [Test]
    procedure InstallSessions_OnePerApp_NeverTheTestSession()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT IE Log";
        Stages: List of [Text];
        Sessions: List of [Integer];
        StageSessions: Dictionary of [Text, Integer];
        Stage: Text;
        Text: Text;
        Mixed: Boolean;
        Contexts: Text;
        TestSession: Record "Active Session";
        WrittenByTestSession: Boolean;
    begin
        // A session id is unique only while its server runs: the install sessions can have run before a restart and hold the
        // number of the test session. A row of the test session was written after that session logged in.
        TestSession.Get(ServiceInstanceId(), SessionId());
        Log.SetCurrentKey(Id);
        if Log.FindSet() then
            repeat
                if not Stages.Contains(Log.Stage) then begin
                    Stages.Add(Log.Stage);
                    StageSessions.Add(Log.Stage, Log."Session Id");
                end else
                    if StageSessions.Get(Log.Stage) <> Log."Session Id" then
                        Mixed := true;
                if not Sessions.Contains(Log."Session Id") then
                    Sessions.Add(Log."Session Id");
                if (Log."Session Id" = SessionId()) and (Log.SystemCreatedAt >= TestSession."Login Datetime") then
                    WrittenByTestSession := true;
                if StrPos(Contexts, Log.Context + ';') = 0 then
                    Contexts += Log.Context + ';';
            until Log.Next() = 0;
        foreach Stage in Stages do
            Text += Stage + ';';
        Observer.Observe('stages in order', Text);
        Observer.Observe('distinct sessions', Format(Sessions.Count()));
        Observer.Observe('a stage spans two sessions', Format(Mixed));
        Observer.Observe('test session among them', Format(WrittenByTestSession));
        Observer.Observe('contexts', Contexts);
        Observer.Expect('stages in order', 'A;AD;ADB;ADBC;ADBCN;ADBCNT;ADBCNTE;ADBCNTEP;ADBCNTEPQ;ADBCNTEPQR;ADBCNTEPQRU;ADBCNTEPQRUV;ADBCNTEPQRUVM;ADBCNTEPQRUVMF;ADBCNTEPQRUVMFS;ADBCNTEPQRUVMFSZ;');
        Observer.Expect('distinct sessions', '20');
        Observer.Expect('a stage spans two sessions', 'Yes');
        Observer.Expect('test session among them', 'No');
        Observer.Expect('contexts', 'Install;');
        Observer.Verify();
    end;

    // Cell (a) of the 9620 review: SingleInstance state of XApp A at each call of A's subscribers, per stage and company (s session company,
    // o other company): <new | instance from this session=Yes/No>/<calls noted before>.
    local procedure ObserveSingleInstance(var Observer: Codeunit "Probe Observer"; Stage: Text)
    var
        Log: Record "LT IE Log";
        Text: Text;
    begin
        Log.SetCurrentKey(Id);
        Log.SetRange(Stage, Stage);
        Log.SetRange(App, 'A');
        if Log.FindSet() then
            repeat
                Text += CopyStr(Tag(Log.Company), 1, 1) + ':' + Log."SI Facts".Replace('instance from this session=', '').Replace('|calls before=', '/') + ' ';
            until Log.Next() = 0;
        Observer.Observe(Stage, Text.TrimEnd());
    end;

    [Test]
    procedure InstallSession_SingleInstance_FreshPerCompany_EarlyApps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Cell (a): A's own session and the sessions of D, B, C.
        ObserveSingleInstance(Observer, 'A');
        ObserveSingleInstance(Observer, 'AD');
        ObserveSingleInstance(Observer, 'ADB');
        ObserveSingleInstance(Observer, 'ADBC');
        Observer.Expect('A', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('AD', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADB', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBC', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Verify();
    end;

    [Test]
    procedure InstallSession_SingleInstance_FreshPerCompany_LaterApps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Cell (a): the sessions of N, T, E, XApp M and F. The main app's own session is pinned by BfInstallTests.al (P8).
        ObserveSingleInstance(Observer, 'ADBCN');
        ObserveSingleInstance(Observer, 'ADBCNT');
        ObserveSingleInstance(Observer, 'ADBCNTE');
        ObserveSingleInstance(Observer, 'ADBCNTEPQRUVM');
        ObserveSingleInstance(Observer, 'ADBCNTEPQRUVMF');
        ObserveSingleInstance(Observer, 'ADBCNTEP');
        ObserveSingleInstance(Observer, 'ADBCNTEPQ');
        ObserveSingleInstance(Observer, 'ADBCNTEPQR');
        ObserveSingleInstance(Observer, 'ADBCNTEPQRUVMFS');
        Observer.Expect('ADBCN', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNT', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTE', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTEPQRUVM', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTEPQRUVMF', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTEP', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTEPQ', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTEPQR', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Expect('ADBCNTEPQRUVMFS', 's:new/0 s:Yes/1 s:Yes/2 s:Yes/3 o:new/0 o:Yes/1 o:Yes/2 o:Yes/3');
        Observer.Verify();
    end;

    // Cell (b) of the 9620 review: rows XApp A's OnAfterInitialization and OnAfterLogin subscribers wrote into a DataPerCompany = true table during the install
    // sessions, read in each company.
    [Test]
    procedure InstallSession_LoginSubscriberRows_InEachCompany()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        Row: Record "LT IE Login Rows";
        AI: Text;
        AL: Text;
    begin
        if Company.FindSet() then
            repeat
                AI := '';
                AL := '';
                Row.ChangeCompany(Company.Name);
                Row.Reset();
                Row.SetCurrentKey(Id);
                if Row.FindSet() then
                    repeat
                        if Row.Kind = 'OnAfterInitialization' then
                            AI += Row.Stage + ';'
                        else
                            AL += Row.Stage + ';';
                    until Row.Next() = 0;
                Observer.Observe(Tag(Company.Name) + ': OnAfterInitialization rows, stages', AI);
                Observer.Observe(Tag(Company.Name) + ': OnAfterLogin rows, stages', AL);
            until Company.Next() = 0;
        Observer.Expect('session company: OnAfterInitialization rows, stages', 'A;AD;ADB;ADBC;ADBCN;ADBCNT;ADBCNTE;ADBCNTEP;ADBCNTEPQ;ADBCNTEPQR;ADBCNTEPQRU;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUVM;ADBCNTEPQRUVMF;ADBCNTEPQRUVMFS;ADBCNTEPQRUVMFSZ;');
        Observer.Expect('session company: OnAfterLogin rows, stages', 'A;AD;ADB;ADBC;ADBCN;ADBCNT;ADBCNTE;ADBCNTEP;ADBCNTEPQ;ADBCNTEPQR;ADBCNTEPQRU;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUVM;ADBCNTEPQRUVMF;ADBCNTEPQRUVMFS;ADBCNTEPQRUVMFSZ;');
        Observer.Expect('other company: OnAfterInitialization rows, stages', 'A;AD;ADB;ADBC;ADBCN;ADBCNT;ADBCNTE;ADBCNTEP;ADBCNTEPQ;ADBCNTEPQR;ADBCNTEPQRU;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUVM;ADBCNTEPQRUVMF;ADBCNTEPQRUVMFS;ADBCNTEPQRUVMFSZ;');
        Observer.Expect('other company: OnAfterLogin rows, stages', 'A;AD;ADB;ADBC;ADBCN;ADBCNT;ADBCNTE;ADBCNTEP;ADBCNTEPQ;ADBCNTEPQR;ADBCNTEPQRU;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUV;ADBCNTEPQRUVM;ADBCNTEPQRUVMF;ADBCNTEPQRUVMFS;ADBCNTEPQRUVMFSZ;');
        Observer.Verify();
    end;

    // What the writing subscribers and install code see in "Signup Context Values" and "User Login" at each call of every install session:
    // the distinct values per company, in order of first appearance. The reader of "Signup Context Values" at login is the OnAfterLogin
    // subscriber of Base Application's "Checklist Events" (codeunit 1997), which exits unless the client is Web, Windows or Desktop.
    [Test]
    procedure InstallSession_LoginTables_SeenByEveryCallOfEveryStage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT IE Log";
        Values: Dictionary of [Text, Text];
        CompanyTag: Text;
        Calls: Integer;
    begin
        Log.SetCurrentKey(Id);
        Log.SetFilter("Login Tables", '<>%1', '');
        if Log.FindSet() then
            repeat
                Calls += 1;
                CompanyTag := Tag(Log.Company);
                if not Values.ContainsKey(CompanyTag) then
                    Values.Add(CompanyTag, '');
                if StrPos(Values.Get(CompanyTag), Log."Login Tables" + ';') = 0 then
                    Values.Set(CompanyTag, Values.Get(CompanyTag) + Log."Login Tables" + ';');
            until Log.Next() = 0;
        Observer.Observe('calls read', Format(Calls > 0));
        foreach CompanyTag in Values.Keys() do
            Observer.Observe(CompanyTag, Values.Get(CompanyTag));
        Observer.Expect('calls read', 'Yes');
        Observer.Expect('session company', 'signup=0|user login=0;');
        Observer.Expect('other company', 'signup=0|user login=0;');
        Observer.Expect('blank', 'signup=0|user login=no read;');
        Observer.Verify();
    end;

    // The test session reads the same two tables. The install sessions run with a SOAP client, the test session with a Web client.
    [Test]
    procedure TestSession_LoginTables_Control()
    var
        Observer: Codeunit "Probe Observer";
        Writer: Codeunit "LT IE Writer";
    begin
        Observer.Observe('test session', Writer.LoginTables());
        Observer.Expect('test session', 'signup=0|user login=1');
        Observer.Verify();
    end;
}
