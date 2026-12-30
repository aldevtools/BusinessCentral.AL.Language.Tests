// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   (OnAfterLogin of codeunit "System Initialization"; GetDatabaseTableTriggerSetup of codeunit "Global Triggers")
// Scope: in-scope
// Fixtures used: tests/al-language-login-first-fixture (holders "LFS Holder 9008", "LFS Holder 9150", "LFS Holder Never").
// Probe: al-runner issue 10624. Which tables BC asks about before a dependency app's login subscriber runs, and whether a
//   holder that this dependency fills once keeps the value of an ask or of its login.
// Cells: b1 the list of tables asked before the login; b2, b3, b4 a holder that the ask fills only for table 9008, only for
//   table 9150, or only for a table nothing writes; b5 the same holders in a second session opened within 60 seconds of the
//   first session's login.
// The CI job test-login-first publishes this app and its fixture alone, on a database no one logged in to. On BC 28 and later
//   the codeunit with TestPermissions = Disabled runs first, in the TestRunnerHub session; the other one runs after it in a
//   web service session. The values are those of this route and these two sessions.
// Measured on BC 28.5 outside CI (standalone apps, same test runner): the values below; in a web service session opened more
//   than 60 seconds after the first login, only 9008 is asked before the login (9008 holder "ask", the others "login").
// Not measured: a holder read after a test changed it; holder types other than Dictionary and temporary Record; an ask
//   subscriber in the holder itself (both in "ML F" of al-language-login-a); an API or background session.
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
        Check('asked before the login', Log.Before(), '2000000073,9008,9150,9152,9151,9153,472,2000000175,2000000184,2000000185,1990,3712,1997,1991,1992,1996');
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
        Check('holder filled by the ask for 9150', Holder.Dump(), 'dict=1/ask temp=1/ask');
    end;

    [Test]
    procedure T04_HolderForATableNothingWrites()
    var
        Holder: Codeunit "LFS Holder Never";
    begin
        Check('holder filled by the ask for an unwritten table', Holder.Dump(), 'dict=1/login temp=1/login');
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
