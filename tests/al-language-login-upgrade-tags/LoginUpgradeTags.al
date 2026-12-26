// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-upgrading-extensions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tests/al-language-login-upgrade-fixture (login subscriber, Upgrade Tag codeunit 9999 of
//   the System Application, SingleInstance holder).
// Probe: al-runner issues 10428 and 10624 (lost NP Retail passes, group D). What a test sees after the login subscribers of a dependency
//   app set Upgrade Tags (HasUpgradeTag for the company, the own company, the database and another company), and what a SingleInstance
//   codeunit holds after the login filled a Boolean, a Text, a SecretText and an HttpClient (and what it holds in the fields the login left
//   alone), and what the tests of the session keep of it. The Upgrade Tags table is internal to the System Application: the cells read it
//   through the Upgrade Tag codeunit only.
// Cells: login ran once (LUT Login calls); a tag set by every login (install session and later ones) and a tag set only by a login that
//   is not installing (NavApp.IsInstalling false; the test session, or an earlier web service session: not told apart): HasUpgradeTag in the first tests, in a later test, in a later test codeunit; tags set
//   through SetAllUpgradeTags (per company and per database); a tag never set; a test that sets a tag itself (the handler shape: has it? no,
//   set it, has it) and the next test, which still has it (a passing test's tag stays; the observing form of the helper fails every test,
//   which rolls the tag back, so the value of that cell is the one the asserting run measured, on all three versions); the holder: values the login set, fields it left alone, what a test sets and the next test sees.
// A test's tag is rolled back when its codeunit ends (the later codeunit sees none, in any session). Not measured: SetUpgradeTag of a tag the login set (the duplicate insert is buffered, see tests/al-language/app-lifecycle/upgrade/general/CmUpgradeTag.al); another company.
// BC versions: 27.5, 28.5, 29.0 (measured locally; the corpus CI run is the evidence)

codeunit 98160 "LUT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Login_RanOnceBeforeTheFirstTest()
    var
        Log: Codeunit "LUT Log";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('login calls', Format(Log.Calls()));
        Observer.Expect('login calls', '1');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_LoginSetTag_SeenInTheLogin()
    var
        Log: Codeunit "LUT Log";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('login: has after set', Format(Log.LoginSawSetAfter()));
        Observer.Observe('login: has absent', Format(Log.LoginSawAbsent()));
        Observer.Observe('login: NavApp.IsInstalling', Format(Log.LoginWasInstalling()));
        Observer.Expect('login: has after set', 'Yes');
        Observer.Expect('login: has absent', 'No');
        Observer.Expect('login: NavApp.IsInstalling', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_LoginSetTag_HasInTheTest()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('has', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet())));
        Observer.Observe('has own company', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet(), CopyStr(CompanyName(), 1, 30))));
        Observer.Observe('has database', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet(), '')));
        Observer.Observe('has other company', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet(), 'LUT NO SUCH CO')));
        Observer.Expect('has', 'Yes');
        Observer.Expect('has own company', 'Yes');
        Observer.Expect('has database', 'No');
        Observer.Expect('has other company', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_NotInstallingLoginSetTag_HasInTheFirstTest()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Observer: Codeunit "Probe Observer";
    begin
        // Tags that only a login of a session that is not installing sets.
        Observer.Observe('company tag: has', Format(UpgradeTag.HasUpgradeTag(Tags.TagLate())));
        Observer.Observe('company tag: has own company', Format(UpgradeTag.HasUpgradeTag(Tags.TagLate(), CopyStr(CompanyName(), 1, 30))));
        Observer.Observe('database tag: has database', Format(UpgradeTag.HasUpgradeTag(Tags.TagDbLate(), '')));
        Observer.Expect('company tag: has', 'Yes');
        Observer.Expect('company tag: has own company', 'Yes');
        Observer.Expect('database tag: has database', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_LoginNeverSetTag_HasInTheTest()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('has', Format(UpgradeTag.HasUpgradeTag(Tags.TagAbsent())));
        Observer.Observe('has own company', Format(UpgradeTag.HasUpgradeTag(Tags.TagAbsent(), CopyStr(CompanyName(), 1, 30))));
        Observer.Expect('has', 'No');
        Observer.Expect('has own company', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_LoginSetAll_PerCompanyAndPerDatabaseTags()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('company tag: has', Format(UpgradeTag.HasUpgradeTag(Tags.TagReg())));
        Observer.Observe('company tag: has own company', Format(UpgradeTag.HasUpgradeTag(Tags.TagReg(), CopyStr(CompanyName(), 1, 30))));
        Observer.Observe('company tag: has database', Format(UpgradeTag.HasUpgradeTag(Tags.TagReg(), '')));
        Observer.Observe('database tag: has', Format(UpgradeTag.HasUpgradeTag(Tags.TagDb())));
        Observer.Observe('database tag: has own company', Format(UpgradeTag.HasUpgradeTag(Tags.TagDb(), CopyStr(CompanyName(), 1, 30))));
        Observer.Observe('database tag: has database', Format(UpgradeTag.HasUpgradeTag(Tags.TagDb(), '')));
        Observer.Expect('company tag: has', 'Yes');
        Observer.Expect('company tag: has own company', 'Yes');
        Observer.Expect('company tag: has database', 'No');
        Observer.Expect('database tag: has', 'No');
        Observer.Expect('database tag: has own company', 'No');
        Observer.Expect('database tag: has database', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_TestSetsATag_NpHandlerShape()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Observer: Codeunit "Probe Observer";
    begin
        // The shape of a test that runs an upgrade handler once: has the tag? no: run the handler (sets the tag), then the tag is there.
        Observer.Observe('before', Format(UpgradeTag.HasUpgradeTag('LUT-UT-TEST-A')));
        if not UpgradeTag.HasUpgradeTag('LUT-UT-TEST-A') then
            UpgradeTag.SetUpgradeTag('LUT-UT-TEST-A');
        Observer.Observe('after', Format(UpgradeTag.HasUpgradeTag('LUT-UT-TEST-A')));
        Observer.Observe('login tag still there', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet())));
        Observer.Expect('before', 'No');
        Observer.Expect('after', 'Yes');
        Observer.Expect('login tag still there', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UpgradeTag_TestSetTag_KeptForTheNextTestOfTheCodeunit()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('test tag of the test before', Format(UpgradeTag.HasUpgradeTag('LUT-UT-TEST-A')));
        Observer.Observe('login tag', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet())));
        Observer.Expect('test tag of the test before', 'Yes');
        Observer.Expect('login tag', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_LoginFilled_ScalarsSecretAndClient()
    var
        Holder: Codeunit "LUT Holder";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('flag', Format(Holder.GetFlag()));
        Observer.Observe('name', Holder.GetName());
        Observer.Observe('secret empty', Format(Holder.SecretIsEmpty()));
        Observer.Observe('client ready', Format(Holder.GetClientReady()));
        Observer.Observe('client has the login header', Format(Holder.ClientHasLoginHeader()));
        Observer.Observe('client header value', Holder.ClientHeaderValue());
        Observer.Expect('flag', 'Yes');
        Observer.Expect('name', 'from login');
        Observer.Expect('secret empty', 'No');
        Observer.Expect('client ready', 'Yes');
        Observer.Expect('client has the login header', 'Yes');
        Observer.Expect('client header value', 'one');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_LoginDidNotTouch_SecondSecretAndClient()
    var
        Holder: Codeunit "LUT Holder";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('second secret empty', Format(Holder.Secret2IsEmpty()));
        Observer.Observe('second client has the login header', Format(Holder.Client2HasHeader('X-LUT-Login')));
        Observer.Observe('second client has the test header', Format(Holder.Client2HasHeader('X-LUT-Test')));
        Observer.Expect('second secret empty', 'Yes');
        Observer.Expect('second client has the login header', 'No');
        Observer.Expect('second client has the test header', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_TestSets_SecretAndClient_ThenFlips()
    var
        Holder: Codeunit "LUT Holder";
        Observer: Codeunit "Probe Observer";
    begin
        Holder.TestSets();
        Holder.TestFlips();
        Observer.Observe('second secret empty', Format(Holder.Secret2IsEmpty()));
        Observer.Observe('second client has the test header', Format(Holder.Client2HasHeader('X-LUT-Test')));
        Observer.Observe('flag', Format(Holder.GetFlag()));
        Observer.Observe('name', Holder.GetName());
        Observer.Expect('second secret empty', 'No');
        Observer.Expect('second client has the test header', 'Yes');
        Observer.Expect('flag', 'No');
        Observer.Expect('name', 'from test');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_NextTest_SeesWhatTheTestBeforeSet()
    var
        Holder: Codeunit "LUT Holder";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('second secret empty', Format(Holder.Secret2IsEmpty()));
        Observer.Observe('second client has the test header', Format(Holder.Client2HasHeader('X-LUT-Test')));
        Observer.Observe('flag', Format(Holder.GetFlag()));
        Observer.Observe('name', Holder.GetName());
        Observer.Observe('login secret empty', Format(Holder.SecretIsEmpty()));
        Observer.Observe('login header', Format(Holder.ClientHasLoginHeader()));
        Observer.Expect('second secret empty', 'No');
        Observer.Expect('second client has the test header', 'Yes');
        Observer.Expect('flag', 'No');
        Observer.Expect('name', 'from test');
        Observer.Expect('login secret empty', 'No');
        Observer.Expect('login header', 'Yes');
        Observer.Verify();
    end;
}

codeunit 98161 "LUT Tests Later"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LaterCodeunit_SeesLoginTagsAndHolder()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Tags: Codeunit "LUT Tags";
        Holder: Codeunit "LUT Holder";
        Log: Codeunit "LUT Log";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('login tag', Format(UpgradeTag.HasUpgradeTag(Tags.TagSet())));
        Observer.Observe('not installing login tag', Format(UpgradeTag.HasUpgradeTag(Tags.TagLate())));
        Observer.Observe('not installing login database tag', Format(UpgradeTag.HasUpgradeTag(Tags.TagDbLate(), '')));
        Observer.Observe('database tag', Format(UpgradeTag.HasUpgradeTag(Tags.TagDb(), '')));
        Observer.Observe('test tag of the other codeunit', Format(UpgradeTag.HasUpgradeTag('LUT-UT-TEST-A')));
        Observer.Observe('login calls', Format(Log.Calls()));
        Observer.Observe('holder secret empty', Format(Holder.SecretIsEmpty()));
        Observer.Observe('holder client has the login header', Format(Holder.ClientHasLoginHeader()));
        Observer.Expect('login tag', 'Yes');
        Observer.Expect('not installing login tag', 'Yes');
        Observer.Expect('not installing login database tag', 'Yes');
        Observer.Expect('database tag', 'Yes');
        Observer.Expect('test tag of the other codeunit', 'No');
        Observer.Expect('login calls', '1');
        Observer.Expect('holder secret empty', 'No');
        Observer.Expect('holder client has the login header', 'Yes');
        Observer.Verify();
    end;
}
