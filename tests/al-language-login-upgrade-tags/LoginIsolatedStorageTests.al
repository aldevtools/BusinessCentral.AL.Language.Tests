// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tests/al-language-login-upgrade-fixture (LoginIsolatedStorage.al: two OnAfterLogin
//   subscribers, codeunit "LUT Iso Api").
// Probe: al-runner issue 12677. What isolated storage a dependency app's login leaves for the tests. The login sets keys, deletes keys,
//   calls SetEncrypted, sets one key from two subscribers, sets one through a helper codeunit, sets one after a record Insert, and sets
//   one key in each of the scopes Company, User, CompanyAndUser.
// Observed: Get, Contains, Delete's return value and Set over it in the first tests; after asserterror; after a test changed, deleted or
//   re-created a key (next test, next codeunit) with RequiredTestIsolation Codeunit, Function and Disabled; in a page background task; in
//   a background session, whose own login sets over and deletes keys a test had committed; in a codeunit with TestPermissions
//   NonRestrictive (locally another session).
// "LUT Iso Seen" tells a codeunit whether an earlier one ran in its session: a value that depends on that is asserted against it.
// Measured on BC 28.5 (standalone apps, local observe), 2026-12-31. The corpus CI run is the evidence for 27.5 and 29.0.
//   There the background session and the NonRestrictive codeunit had the ids 98168 (third test) and 98169, with no other codeunit between.
// The test runner of the 27 series ignores RequiredTestIsolation, so every codeunit runs with Codeunit isolation. BC 27.5 answers
//   (corpus CI, 2027-01-01): a Function codeunit keeps the test's values for the next test; a Disabled codeunit's values are rolled back
//   before the next codeunit (also for a page background task); StartSession refuses ("Sessions can only be started in tests that are
//   run by a TestRunner that has TestIsolation set to Disabled."). Those tests run from the 28 series.
// BC 27.5 also answers No to "this session logged in last" in the first test (corpus CI, 2027-01-01). In a local run of the same objects on
//   27.5, Api sessions logged in while the test session was running, so that observation runs from the 28 series.
// Not in the corpus: keys stored by install code and then changed, deleted or left alone by the login. They need an install codeunit,
//   which the corpus gate check-install-triggers.py does not allow without an owner decision. Measured locally on BC 28.5 with the same
//   objects: the login's Set over the install key is read, the key it deleted is gone, the key it left keeps the install value.
// Not measured: a key only one login ever wrote (every session logs in again); Delete and Set over a key in the scopes other than
//   Module; a session of another user or company.
// BC versions: 27 - 29

page 98160 "LUT Iso Host"
{
    PageType = Card;

    // The base keys as a session reads them after the logins, with the order in which its two subscribers ran.
    procedure Base(Order: Text): Text
    begin
        exit('mNew=Yes:vNew mOver=Yes:login mDel=No:- mEnc=Yes:vEnc mEncOk=Yes:Yes mTwo=Yes:two order=' + Order +
            ' mHelp=Yes:vHelp mIns=Yes:vIns sCo=Yes:vCo sUs=Yes:vUs sCU=Yes:vCU ');
    end;

    // The three keys of one isolation level as the login leaves them.
    procedure FromLogin(Iso: Text): Text
    begin
        exit('chg-' + Iso + '=Yes:login del-' + Iso + '=Yes:login gone-' + Iso + '=No:- ');
    end;

    // The same three keys as "LUT Iso Api".Mutate leaves them.
    procedure FromTest(Iso: Text): Text
    begin
        exit('chg-' + Iso + '=Yes:test del-' + Iso + '=No:- gone-' + Iso + '=Yes:test ');
    end;
}

codeunit 98162 "LUT Iso First"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_LoginKeys_ReadInTheFirstTest()
    var
        Api: Codeunit "LUT Iso Api";
        Seen: Codeunit "LUT Iso Seen";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('keys', Api.Dump());
        Observer.Expect('keys', Host.Base('AB'));
#if BC28PLUS
        // A background session logs in too and rewrites 'sid'.
        if not Seen.Marked('BG') then begin
            Observer.Observe('this session logged in last', Format(Api.SidIsMine()));
            Observer.Expect('this session logged in last', 'Yes');
        end;
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginKeys_StayAfterAssertError()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        asserterror Error('LUT rollback');
        Observer.Observe('keys', Api.Dump());
        Observer.Expect('keys', Host.Base('AB'));
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginKeys_DeleteAndSetOver()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('delete new', Format(Api.DeleteKey('mNew')));
        Observer.Observe('delete deleted by login', Format(Api.DeleteKey('mDel')));
        Observer.Observe('delete set over by login', Format(Api.DeleteKey('mOver')));
        Api.HelperSet('mDel', 'test');
        Api.HelperSet('mOver', 'test');
        Observer.Observe('keys', Api.Dump());
        Observer.Expect('delete new', 'Yes');
        Observer.Expect('delete deleted by login', 'No');
        Observer.Expect('delete set over by login', 'Yes');
        Observer.Expect('keys',
            'mNew=No:- mOver=Yes:test mDel=Yes:test mEnc=Yes:vEnc mEncOk=Yes:Yes mTwo=Yes:two order=AB ' +
            'mHelp=Yes:vHelp mIns=Yes:vIns sCo=Yes:vCo sUs=Yes:vUs sCU=Yes:vCU ');
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginKeys_TestChangesThem()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('before', Api.DumpIso('C'));
        Observer.Observe('delete', Api.Mutate('C'));
        Observer.Expect('before', Host.FromLogin('C'));
        Observer.Expect('delete', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_LoginKeys_TestChangesStayInTheCodeunit()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('next test', Api.DumpIso('C'));
        Observer.Expect('next test', Host.FromTest('C'));
        Observer.Verify();
    end;
}

codeunit 98164 "LUT Iso Read Codeunit"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_NextCodeunit_ReadsTheLoginValues()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        // The codeunit before this one (98162) deleted and set over keys of both dumps.
        Observer.Observe('keys', Api.Dump());
        Observer.Observe('next codeunit', Api.DumpIso('C'));
        Observer.Expect('keys', Host.Base('AB'));
        Observer.Expect('next codeunit', Host.FromLogin('C'));
        Observer.Verify();
    end;
}

codeunit 98165 "LUT Iso Change Function"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_T1_ChangeTheKeys()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('before', Api.DumpIso('F'));
        Observer.Observe('delete', Api.Mutate('F'));
        Observer.Expect('before', Host.FromLogin('F'));
        Observer.Expect('delete', 'Yes');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure Isolated_T2_NextTest()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('next test', Api.DumpIso('F'));
        Observer.Expect('next test', Host.FromLogin('F'));
        Observer.Verify();
    end;
#endif
}

codeunit 98166 "LUT Iso Read Function"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_NextCodeunit_ReadsTheLoginValues()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('next codeunit', Api.DumpIso('F'));
        Observer.Expect('next codeunit', Host.FromLogin('F'));
        Observer.Verify();
    end;
}

codeunit 98167 "LUT Iso Change Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_T1_ChangeTheKeys()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('before', Api.DumpIso('D'));
        Observer.Observe('delete', Api.Mutate('D'));
        Observer.Expect('before', Host.FromLogin('D'));
        Observer.Expect('delete', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_T2_NextTest()
    var
        Api: Codeunit "LUT Iso Api";
        Seen: Codeunit "LUT Iso Seen";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Seen.Mark('D');
        Observer.Observe('next test', Api.DumpIso('D'));
        Observer.Expect('next test', Host.FromTest('D'));
        Observer.Verify();
    end;
}

#if BC28PLUS
codeunit 98168 "LUT Iso Read Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = Disabled;

    // The test's values while the session stays; a new session's login has written its own again.
    local procedure Current(): Text
    var
        Seen: Codeunit "LUT Iso Seen";
        Host: Page "LUT Iso Host";
    begin
        if Seen.Marked('D') then
            exit(Host.FromTest('D'));
        exit(Host.FromLogin('D'));
    end;

    [Test]
    procedure Isolated_T1_NextCodeunit()
    var
        Api: Codeunit "LUT Iso Api";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('next codeunit', Api.DumpIso('D'));
        Observer.Expect('next codeunit', Current());
        Observer.Verify();
    end;

    [Test]
    procedure Isolated_T2_PageBackgroundTask_DoesNotLogIn()
    var
        Observer: Codeunit "Probe Observer";
        Expected: Page "LUT Iso Host";
        Host: TestPage "LUT Iso Host";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        Host.OpenView();
        Results := Host.RunPageBackgroundTask(Codeunit::"LUT Iso Worker", Parameters, false);
        Observer.Observe('task: keys', Results.Get('dump'));
        Observer.Observe('task: changed keys', Results.Get('iso'));
        Observer.Observe('task: logged in last', Results.Get('mine'));
        Observer.Expect('task: keys', Expected.Base('-'));
        Observer.Expect('task: changed keys', Current());
        Observer.Expect('task: logged in last', 'No');
        Observer.Verify();
    end;
}
#endif

// The ids of this codeunit and the next are above those of LoginIsolatedStorageCellsTests.al (98180..98184): the login of the background
// session commits its own SessionId to the keys that 98180 reads.
#if BC28PLUS
codeunit 98185 "LUT Iso Session"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    TestPermissions = Disabled;

    [Test]
    procedure Isolated_T3_BackgroundSession_LogsInAgain()
    var
        Row: Record "LUT Iso Row";
        Api: Codeunit "LUT Iso Api";
        Seen: Codeunit "LUT Iso Seen";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
        SessionNo: Integer;
        Tries: Integer;
    begin
        if Row.Get('BG') then
            Row.Delete();
        // Committed: the other session's login meets a key to set over, one it deleted before and one to delete.
        Api.Mutate('D');
        Observer.Observe('committed by the test', Api.DumpIso('D'));
        Observer.Expect('committed by the test', Host.FromTest('D'));
        Commit();
        Seen.Mark('BG');
        Observer.Observe('started', Format(StartSession(SessionNo, Codeunit::"LUT Iso Api")));
        while (Tries < 600) and not Row.Get('BG') do begin
            Sleep(100);
            Tries += 1;
            SelectLatestVersion();
        end;
        Observer.Observe('session: keys', Row.Dump);
        Observer.Observe('session: changed keys', Row.Iso);
        Observer.Observe('session: logged in last', Format(Row.Mine));
        Observer.Observe('after: changed keys', Api.DumpIso('D'));
        Observer.Observe('after: this session logged in last', Format(Api.SidIsMine()));
        Observer.Expect('started', 'Yes');
        Observer.Expect('session: keys', Host.Base('AB'));
        Observer.Expect('session: changed keys', Host.FromLogin('D'));
        Observer.Expect('session: logged in last', 'Yes');
        Observer.Expect('after: changed keys', Host.FromLogin('D'));
        Observer.Expect('after: this session logged in last', 'No');
        Observer.Verify();
    end;
}
#endif

codeunit 98186 "LUT Iso Other Route"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    [Test]
    procedure Isolated_LoginKeys_NonRestrictiveCodeunit()
    var
        Api: Codeunit "LUT Iso Api";
        Seen: Codeunit "LUT Iso Seen";
        Observer: Codeunit "Probe Observer";
        Host: Page "LUT Iso Host";
    begin
        Observer.Observe('keys', Api.Dump());
        Observer.Observe('changed keys', Api.DumpIso('D'));
        Observer.Expect('keys', Host.Base('AB'));
#if BC28PLUS
        if Seen.Marked('D') and not Seen.Marked('BG') then
            Observer.Expect('changed keys', Host.FromTest('D'))
        else
            Observer.Expect('changed keys', Host.FromLogin('D'));
#else
        // Codeunit isolation rolled the values of 98167 back.
        Observer.Expect('changed keys', Host.FromLogin('D'));
#endif
        Observer.Verify();
    end;
}
