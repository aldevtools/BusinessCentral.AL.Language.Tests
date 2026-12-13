// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/LmXaLoginCaches.al (L1 setup 98420, L1 sub 98421, L1 memo
//   98422, login snapshot 98423, OnAfterLogin subscribers 98424, 98425, 98469; G3 codeunits 75889-75897) and the wrapper 98459 of
//   tests/al-language-xapp-a/LmXaMemoShapes.al; tables 75880-75883 and codeunits 75884-75888 of this app (below). The same reader runs
//   in the Tests-TestLibraries job: tests/al-language-testlibraries/test-framework/login-caches/LmLoginCacheTlTests.al.
// Probe (al-runner issue 8945): load-once caches that login subscribers of a dependency app fill, and what a test reads later.
//   L1. A partner memo reached through a wrapper's integration events, setup table empty: the ask sets Checked and Activated (false);
//       the first write event sets Loaded, loads the empty setup into a temporary record, Clear()s a second temporary record and filters
//       it on an empty Company Name, then calls Get(TableId) on the empty setup copy. Read: the Booleans, the temporary records' current
//       key, filters and row counts; then the test adds a setup row and writes a table it names.
//   G3. The L1 memo with guards before the latch, in two copies of the same code (see LmXaLoginCaches.al): Memo A loads on the
//       login's first write event; Memo B first exits through the Handled, Disabled and temporary guards (direct calls of its public
//       entry by a login subscriber that writes nothing), then loads on a later write event. Read: both end states and whether they are
//       equal, which event loaded Memo B, the guard steps, and the operands of the ask's company-name and read-permission guards.
//   E1. Environment Information Impl. filled by two login subscribers of one app (IsSandbox, then IsSaaS): the test's reads against
//       the values the subscribers got.
//   M1. Application Area Cache filled at login: the test's read against the login's; then the test adds a user row to Application
//       Area Setup (rolled back) and reads again.
//   M2. Conf./Personalization Mgt. filled at login: the test's read against the login's; then the test changes the user's User
//       Personalization row (rolled back) and reads again.
//   M3. Change Log Management loaded inactive by the login's first writes. No login subscriber writes the change log setup (a
//       Microsoft table; its writes leave Change Log Entry rows, writer rule 12). The test first activates the setup with triggers
//       (Insert(true)/Modify(true), the way a partner app's enabler does), adds a Change Log Setup (Table) row for a table and inserts
//       into it; then, without triggers and without InitChangeLog, the same; then calls InitChangeLog and does the same for a second
//       table. Each block is rolled back; the setup row is compared before and after.
//   M4. API Webhook Notification Mgt.: whether a test's database insert asks Graph Mgt - General Tools for the API subscription
//       setting again (counted by a bound subscriber of OnGetAPISubscriptionsEnabled), with a bound subscriber that answers the value
//       and one that does not; Reset() as the control.
// Measured on a local BC 29.0 with Tests-TestLibraries installed (the shape of the Tests-TestLibraries job), in both kinds of session
//   (the first table asked is "User Login" 9008, or the first partner write 98455), hub and websocket runners. Same values in both kinds.
//   The plain job (no Backup Management) is measured by the CI matrix.
// BC result:
//   L1: Checked Yes, Activated No, Loaded Yes; the setup copy holds 0 rows, no filter and key 0 after the failed Get (also when the
//       load came from 9008: the failed Get leaves the key at its initial value, not the asked id); the second temporary record holds
//       0 rows, keeps the filter "Company Name: ''" and an empty key. A setup row the test adds is not seen: the test's write is not
//       noted (the load ran once). Same in the second codeunit.
//   G3: Memo A loads on the modify of "User Login" 9008 or on the insert of 98455 (the two kinds of session), Memo B on the insert of
//       98455 after each guard exit left Loaded false. Both end states are the same: Checked Yes, Activated No, Loaded Yes, Disabled No,
//       the setup copy empty with no filter and key 0, the second temporary record empty with the filter "Company Name: ''". The ask
//       never saw an empty company name or a missing read permission (those exits are not taken in a test session).
//   E1: both subscribers keep a value; the test's IsSandbox() and IsSaaS() equal the values they got.
//   M1: the test reads the login's areas. After the test adds a user row the read gives the new areas (the insert event clears the
//       cache). After the rollback the cache still holds the rolled-back areas (a read differs from the login's) until the next
//       Application Area Setup event clears it.
//   M2: the test reads the login's profile; after the test changes its User Personalization row the read still gives the login's
//       profile (the fetched profile is kept for the session).
//   M3: activating the setup with triggers logs nothing for a table set up for insertion (0 entries), and so does activating it
//       without triggers (0 entries): the inactive setup loaded at login is kept. After InitChangeLog the insert into a second table
//       set up the same way writes 2 entries. The setup row after the rollbacks equals the one before.
//   M4: the test's inserts do not ask for the subscription setting (the login's database events loaded the cache), with an answering
//       subscriber and with a counting one; after Reset() the next insert asks once and the one after does not.
// BC versions: 27 - 29



// Turns on the insert event of "LT LM API Probe" only, so its inserts reach API Webhook Notification Mgt. in every job.
codeunit 75884 "LT LM API Setup Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT LM API Probe" then
            OnDatabaseInsert := true;
    end;
}

codeunit 75887 "LT LM Login Cache Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure L1Memo_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveL1(Observer, '');
        Observer.Expect('L1 checked', 'Yes');
        Observer.Expect('L1 activated', 'No');
        Observer.Expect('L1 loaded', 'Yes');
        Observer.Expect('L1 setup rows', '0');
        Observer.Expect('L1 setup filters', '');
        Observer.Expect('L1 setup key', '0');
        Observer.Expect('L1 setup key is the load table', 'No');
        Observer.Expect('L1 setup note', '');
        Observer.Expect('L1 sub rows', '0');
        Observer.Expect('L1 sub rows in view', '0');
        Observer.Expect('L1 sub filters', 'Company Name: ''''');
        Observer.Expect('L1 sub key', '|');
        Observer.Expect('L1 written', '');
        Observer.Verify();
    end;

    [Test]
    procedure G3Memo_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveG3(Observer, '');
        Observer.Expect('G3 A state', 'checked Yes, activated No, loaded Yes, disabled No; setup rows 0, filters [], key 0, note []; sub rows 0, in view 0, filters [Company Name: ''''], key [|]');
        Observer.Expect('G3 B state', 'checked Yes, activated No, loaded Yes, disabled No; setup rows 0, filters [], key 0, note []; sub rows 0, in view 0, filters [Company Name: ''''], key [|]');
        Observer.Expect('G3 B state equals A state', 'Yes');
        Observer.Expect('G3 B loaded by', 'I');
        Observer.Expect('G3 B guard steps', 'start B No;handled No;disabled No;temporary No;');
        Observer.Expect('G3 asks seen', 'Yes');
        Observer.Expect('G3 ask saw an empty company name', 'No');
        Observer.Expect('G3 ask saw no read permission', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure EnvInfo_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveEnv(Observer, '');
        Observer.Expect('E1 sandbox kept by the first subscriber', 'Yes');
        Observer.Expect('E1 saas kept by the second subscriber', 'Yes');
        Observer.Expect('E1 IsSandbox equals the login value', 'Yes');
        Observer.Expect('E1 IsSaaS equals the login value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure AppAreas_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveAreas(Observer, '');
        Reader.AreasChange(Observer);
        Observer.Expect('M1 areas equal the login value', 'Yes');
        Observer.Expect('M1 change rolled back', 'LT LM rollback');
        Observer.Expect('M1 read after the change differs from the login value', 'Yes');
        Observer.Expect('M1 read after the change', '#Basic');
        Observer.Expect('M1 read after the rollback equals the login value', 'No');
        Observer.Expect('M1 read after the clear equals the login value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Profile_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveProfile(Observer, '');
        Reader.ProfileChange(Observer);
        Observer.Expect('M2 profile equals the login value', 'Yes');
        Observer.Expect('M2 found equals the login value', 'Yes');
        Observer.Expect('M2 another profile exists', 'Yes');
        Observer.Expect('M2 change rolled back', 'LT LM rollback');
        Observer.Expect('M2 read after the change equals the login value', 'Yes');
        Observer.Expect('M2 read after the change is the other profile', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeLog_AfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveChangeLog(Observer);
        Observer.Expect('M3 change with triggers rolled back', 'LT LM rollback');
        Observer.Expect('M3 change rolled back', 'LT LM rollback');
        Observer.Expect('M3 setup after the rollbacks equals the setup before', 'Yes');
        Observer.Expect('M3 entries with triggers without InitChangeLog', '0');
        Observer.Expect('M3 entries without InitChangeLog', '0');
        Observer.Expect('M3 entries after InitChangeLog', '2');
        Observer.Verify();
    end;

    [Test]
    procedure ApiCache_CountingSubscriber()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveApi(Observer, '', false);
        Observer.Expect('M4 asks on the first insert', '0');
        Observer.Expect('M4 asks on the second insert', '0');
        Observer.Expect('M4 asks on the insert after Reset', '1');
        Observer.Expect('M4 asks on the next insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ApiCache_AnsweringSubscriber()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveApi(Observer, '', true);
        Observer.Expect('M4 asks on the first insert', '0');
        Observer.Expect('M4 asks on the second insert', '0');
        Observer.Expect('M4 asks on the insert after Reset', '1');
        Observer.Expect('M4 asks on the next insert', '0');
        Observer.Verify();
    end;

    // Runs last in this codeunit: the test adds a setup row and writes the table it names.
    [Test]
    procedure L1Memo_TestAddsSetupRow()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.L1AddSetupAndWrite(Observer);
        Observer.Expect('after setup row: L1 checked', 'Yes');
        Observer.Expect('after setup row: L1 activated', 'No');
        Observer.Expect('after setup row: L1 loaded', 'Yes');
        Observer.Expect('after setup row: L1 setup rows', '0');
        Observer.Expect('after setup row: L1 setup filters', '');
        Observer.Expect('after setup row: L1 setup key', '0');
        Observer.Expect('after setup row: L1 setup key is the load table', 'No');
        Observer.Expect('after setup row: L1 setup note', '');
        Observer.Expect('after setup row: L1 sub rows', '0');
        Observer.Expect('after setup row: L1 sub rows in view', '0');
        Observer.Expect('after setup row: L1 sub filters', 'Company Name: ''''');
        Observer.Expect('after setup row: L1 sub key', '|');
        Observer.Expect('after setup row: L1 written', '');
        Observer.Verify();
    end;
}

// The first test of a second codeunit in the same session.
codeunit 75888 "LT LM Login Cache Tests B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AllCaches_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reader: Codeunit "LT LM Cache Reader";
    begin
        Reader.ObserveL1(Observer, 'B: ');
        Reader.ObserveEnv(Observer, 'B: ');
        Reader.ObserveAreas(Observer, 'B: ');
        Reader.ObserveProfile(Observer, 'B: ');
        Reader.ObserveG3(Observer, 'B: ');
        Observer.Expect('B: L1 checked', 'Yes');
        Observer.Expect('B: L1 activated', 'No');
        Observer.Expect('B: L1 loaded', 'Yes');
        Observer.Expect('B: L1 setup rows', '0');
        Observer.Expect('B: L1 setup filters', '');
        Observer.Expect('B: L1 setup key', '0');
        Observer.Expect('B: L1 setup key is the load table', 'No');
        Observer.Expect('B: L1 setup note', '');
        Observer.Expect('B: L1 sub rows', '0');
        Observer.Expect('B: L1 sub rows in view', '0');
        Observer.Expect('B: L1 sub filters', 'Company Name: ''''');
        Observer.Expect('B: L1 sub key', '|');
        Observer.Expect('B: L1 written', '');
        Observer.Expect('B: E1 sandbox kept by the first subscriber', 'Yes');
        Observer.Expect('B: E1 saas kept by the second subscriber', 'Yes');
        Observer.Expect('B: E1 IsSandbox equals the login value', 'Yes');
        Observer.Expect('B: E1 IsSaaS equals the login value', 'Yes');
        Observer.Expect('B: M1 areas equal the login value', 'Yes');
        Observer.Expect('B: M2 profile equals the login value', 'Yes');
        Observer.Expect('B: M2 found equals the login value', 'Yes');
        Observer.Expect('B: G3 A state', 'checked Yes, activated No, loaded Yes, disabled No; setup rows 0, filters [], key 0, note []; sub rows 0, in view 0, filters [Company Name: ''''], key [|]');
        Observer.Expect('B: G3 B state', 'checked Yes, activated No, loaded Yes, disabled No; setup rows 0, filters [], key 0, note []; sub rows 0, in view 0, filters [Company Name: ''''], key [|]');
        Observer.Expect('B: G3 B state equals A state', 'Yes');
        Observer.Expect('B: G3 B loaded by', 'I');
        Observer.Expect('B: G3 B guard steps', 'start B No;handled No;disabled No;temporary No;');
        Observer.Expect('B: G3 asks seen', 'Yes');
        Observer.Expect('B: G3 ask saw an empty company name', 'No');
        Observer.Expect('B: G3 ask saw no read permission', 'No');
        Observer.Verify();
    end;
}
