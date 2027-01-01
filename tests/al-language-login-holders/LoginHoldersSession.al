// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   (OnAfterLogin of codeunit "System Initialization"; GetDatabaseTableTriggerSetup of codeunit "Global Triggers")
// Scope: in-scope
// Fixtures used: tests/al-language-login-holders-fixture (holders "LFH Holder 9008", "LFH Holder 9150", "LFH Holder Never").
// Probe: al-runner issue 10624. The cells b1 to b5 of tests/al-language-login-first (see its header for the rule and what is
//   not measured), asserted here for a database with the Base Application: both app.json name `application`, and the CI job
//   test-login-holders publishes this app and its fixture alone, on a database no one logged in to. tests/al-language-login-first
//   asserts the same cells without the Base Application.
// Measured on BC 27.5 and 28.5 outside CI (standalone apps, same test runners); on BC 28.5 also in a second session. Not
//   measured outside CI: BC 29.0.
// BC versions: 27 - 29

codeunit 98310 "LFH T First Session"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure T01_TablesAskedBeforeTheLogin()
    var
        Log: Codeunit "LFH Log";
    begin
        Check('logins', Format(Log.LoginCount()), '1');
        Check('asked before the login', Log.Before(), '2000000073,9008,9150,9152,9151,9153,472,2000000175,2000000184,2000000185,1990,3712,1997,1991,1992,1996');
    end;

    [Test]
    procedure T02_HolderTheAskForUserLoginFills()
    var
        Holder: Codeunit "LFH Holder 9008";
    begin
        Check('holder filled by the ask for 9008', Holder.Dump(), 'dict=1/ask temp=1/ask');
    end;

    [Test]
    procedure T03_HolderTheAskForTable9150Fills()
    var
        Holder: Codeunit "LFH Holder 9150";
    begin
        Check('holder filled by the ask for 9150', Holder.Dump(), 'dict=1/ask temp=1/ask');
    end;

    [Test]
    procedure T04_HolderForATableNothingWrites()
    var
        Holder: Codeunit "LFH Holder Never";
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
codeunit 98311 "LFH T Next Session"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_NothingAskedBeforeTheLogin()
    var
        Log: Codeunit "LFH Log";
    begin
        Check('logins', Format(Log.LoginCount()), '1');
        Check('asked before the login', Log.Before(), '');
    end;

    [Test]
    procedure T02_HoldersKeepTheLogin()
    var
        Holder9008: Codeunit "LFH Holder 9008";
        Holder9150: Codeunit "LFH Holder 9150";
        HolderNever: Codeunit "LFH Holder Never";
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
