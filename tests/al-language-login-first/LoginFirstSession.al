// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   (OnAfterLogin of codeunit "System Initialization"; GetDatabaseTableTriggerSetup of codeunit "Global Triggers")
// Scope: in-scope
// Fixtures used: tests/al-language-login-first-fixture (holders "LFS Holder 9008", "LFS Holder 9150", "LFS Holder Never").
// Probe: al-runner issue 10624. Which tables BC asks about before a dependency app's login subscriber runs, and whether a
//   holder that this dependency fills once keeps the value of an ask or of its login.
// Cells: b1 the list of tables asked before the login; b2, b3, b4 a holder that the ask fills only for table 9008, only for
//   table 9150, or only for a table nothing writes; b5 the same holders in a second session opened within 60 seconds of the
//   first session's login.
// The rule: BC asks about each table that the login writes before this subscriber runs. The first login of a database writes
//   "User Personalization" (2000000073) and the System Application's "User Login" (9008). With the Base Application installed its
//   own login subscribers write next: "My Customer" to "My Account" (9150 to 9153), the job queue (472) and the checklist
//   (1990 to 1997). This does not depend on what the dependency app itself names as its dependencies. b1 and b3 therefore have
//   one value with the Base Application and one without it; the tests read which of the two the database has.
// The CI job test-login-first publishes this app and its fixture alone, on a database no one logged in to, and removes every
//   Microsoft app that the two apps do not depend on: without `application` in an app.json the Base Application is not
//   there. On BC 28 and later the codeunit with TestPermissions = Disabled runs first, in the TestRunnerHub session; the other
//   one runs after it in a web service session. On BC 27 one web service session runs all.
// Measured by this CI job on BC 27.5, 28.5 and 29.0: the values without the Base Application, the same in both kinds of
//   session. Measured on BC 27.5 and 28.5 outside CI (standalone apps, same test runners): the values with it.
// Also measured there on BC 28.5, with the Base Application: in a web service session opened more than 60 seconds after the
//   first login, only 9008 is asked before the login (9008 holder "ask", the others "login").
// Not measured: a database with more Microsoft apps than the System Application, the Business Foundation, the Base
//   Application, System Application Test Library and Permissions Mock (some have login subscribers of their own); the values with the Base Application on BC 29.0; a holder read
//   after a test changed it; holder types other than Dictionary and temporary Record; an ask subscriber in the holder itself
//   (both in "ML F" of al-language-login-a); an API or background session.
// BC versions: 27 - 29

codeunit 98230 "LFS T First Session"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure T01_TablesAskedBeforeTheLogin()
    var
        Log: Codeunit "LFS Log";
    begin
        Check('logins', Format(Log.LoginCount()), '1');
        if BaseApplicationIsInstalled() then
            Check('asked before the login, with the Base Application', Log.Before(), '2000000073,9008,9150,9152,9151,9153,472,2000000175,2000000184,2000000185,1990,3712,1997,1991,1992,1996')
        else
            Check('asked before the login, without the Base Application', Log.Before(), '2000000073,9008');
    end;

    [Test]
    procedure T02_HolderTheAskForUserLoginFills()
    var
        Holder: Codeunit "LFS Holder 9008";
    begin
        Check('holder filled by the ask for 9008', Holder.Dump(), 'dict=1/ask temp=1/ask');
    end;

    [Test]
    procedure T03_HolderTheAskForTable9150Fills()
    var
        Holder: Codeunit "LFS Holder 9150";
    begin
        if BaseApplicationIsInstalled() then
            Check('holder filled by the ask for 9150, with the Base Application', Holder.Dump(), 'dict=1/ask temp=1/ask')
        else
            Check('holder filled by the ask for 9150, without the Base Application', Holder.Dump(), 'dict=1/login temp=1/login');
    end;

    [Test]
    procedure T04_HolderForATableNothingWrites()
    var
        Holder: Codeunit "LFS Holder Never";
    begin
        Check('holder filled by the ask for an unwritten table', Holder.Dump(), 'dict=1/login temp=1/login');
    end;

    local procedure BaseApplicationIsInstalled(): Boolean
    var
        BaseApplication: ModuleInfo;
    begin
        exit(NavApp.GetModuleInfo('437dbf0e-84ff-417a-965d-ed2bb9650972', BaseApplication));
    end;

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1: expected <%2>, got <%3>.', Cell, Expected, Actual);
    end;
}

#if BC28PLUS
// BC 27 has no TestRunnerHub: every codeunit runs in one web service session, so there is no second session to read.
codeunit 98231 "LFS T Next Session"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_NothingAskedBeforeTheLogin()
    var
        Log: Codeunit "LFS Log";
    begin
        Check('logins', Format(Log.LoginCount()), '1');
        Check('asked before the login', Log.Before(), '');
    end;

    [Test]
    procedure T02_HoldersKeepTheLogin()
    var
        Holder9008: Codeunit "LFS Holder 9008";
        Holder9150: Codeunit "LFS Holder 9150";
        HolderNever: Codeunit "LFS Holder Never";
    begin
        Check('holder filled by the ask for 9008', Holder9008.Dump(), 'dict=1/login temp=1/login');
        Check('holder filled by the ask for 9150', Holder9150.Dump(), 'dict=1/login temp=1/login');
        Check('holder filled by the ask for an unwritten table', HolderNever.Dump(), 'dict=1/login temp=1/login');
    end;

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1: expected <%2>, got <%3>.', Cell, Expected, Actual);
    end;
}
#endif
