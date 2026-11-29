// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XApp A tests/al-language-xapp-a/UlXaLoginUnchangedList.al (SingleInstance codeunits 98921 and
//   98922, enums 98920 and 98924, subscriber 98923 of "System Initialization".OnAfterLogin); reporter codeunit 70897 below.
// Probe (al-runner issue 9699): what the test session sees of a dependency app's SingleInstance codeunit with Boolean globals and globals of
//   type List of [Enum] after the app's own OnAfterLogin subscriber changed it. Cells: the subscriber changes one Boolean and leaves the two
//   List of [Enum] untouched ("LT UL XA Filter"); the subscriber fills both lists ("LT UL XA Filled"). Read in test 1 of codeunit A, in test 2
//   of A after test 1 added to the lists, and in codeunit B.
// Facts (same on BC 27.5, 28.5 and 29.0): the first test sees the login change (Decided = Yes) and the untouched lists empty;
//   the filled lists hold what the subscriber added, for the non-extensible and the extensible enum alike. What test 1 adds
//   to the lists and Booleans is still there in test 2 of the same codeunit and in codeunit B: the SingleInstance state
//   is kept across tests and test codeunits in one run.
// BC versions: 27 - 29

codeunit 70895 "LT UL Login Unchanged A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure UlA_T1_FirstRead_ThenAdd()
    var
        Observer: Codeunit "Probe Observer";
        Filter: Codeunit "LT UL XA Filter";
        Filled: Codeunit "LT UL XA Filled";
        Reporter: Codeunit "LT UL Reporter";
    begin
        Reporter.Report(Observer, Filter, Filled);
        Filter.TakeModules();
        Filled.AddMembership();
        Observer.Expect('filter resolving', 'No');
        Observer.Expect('filter filtered', 'No');
        Observer.Expect('filter decided', 'Yes');
        Observer.Expect('filter modules', '0:');
        Observer.Expect('filter open modules', '0:');
        Observer.Expect('filter known', 'No');
        Observer.Expect('filter taken', 'No');
        Observer.Expect('filter key', 'LT.UL.Key');
        Observer.Expect('filled resolving', 'No');
        Observer.Expect('filled filtered', 'No');
        Observer.Expect('filled decided', 'No');
        Observer.Expect('filled modules', '2:1;2;');
        Observer.Expect('filled open modules', '1:2;');
        Observer.Expect('filled known', 'Yes');
        Observer.Expect('filled taken', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UlA_T2_AfterAdd()
    var
        Observer: Codeunit "Probe Observer";
        Filter: Codeunit "LT UL XA Filter";
        Filled: Codeunit "LT UL XA Filled";
        Reporter: Codeunit "LT UL Reporter";
    begin
        Reporter.Report(Observer, Filter, Filled);
        Observer.Expect('filter resolving', 'No');
        Observer.Expect('filter filtered', 'No');
        Observer.Expect('filter decided', 'Yes');
        Observer.Expect('filter modules', '1:3;');
        Observer.Expect('filter open modules', '0:');
        Observer.Expect('filter known', 'Yes');
        Observer.Expect('filter taken', 'Yes');
        Observer.Expect('filter key', 'LT.UL.Key');
        Observer.Expect('filled resolving', 'No');
        Observer.Expect('filled filtered', 'No');
        Observer.Expect('filled decided', 'No');
        Observer.Expect('filled modules', '3:1;2;3;');
        Observer.Expect('filled open modules', '1:2;');
        Observer.Expect('filled known', 'Yes');
        Observer.Expect('filled taken', 'Yes');
        Observer.Verify();
    end;
}

codeunit 70896 "LT UL Login Unchanged B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure UlB_T1_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Filter: Codeunit "LT UL XA Filter";
        Filled: Codeunit "LT UL XA Filled";
        Reporter: Codeunit "LT UL Reporter";
    begin
        Reporter.Report(Observer, Filter, Filled);
        Observer.Expect('filter resolving', 'No');
        Observer.Expect('filter filtered', 'No');
        Observer.Expect('filter decided', 'Yes');
        Observer.Expect('filter modules', '1:3;');
        Observer.Expect('filter open modules', '0:');
        Observer.Expect('filter known', 'Yes');
        Observer.Expect('filter taken', 'Yes');
        Observer.Expect('filter key', 'LT.UL.Key');
        Observer.Expect('filled resolving', 'No');
        Observer.Expect('filled filtered', 'No');
        Observer.Expect('filled decided', 'No');
        Observer.Expect('filled modules', '3:1;2;3;');
        Observer.Expect('filled open modules', '1:2;');
        Observer.Expect('filled known', 'Yes');
        Observer.Expect('filled taken', 'Yes');
        Observer.Verify();
    end;
}

codeunit 70897 "LT UL Reporter"
{
    procedure Report(Observer: Codeunit "Probe Observer"; Filter: Codeunit "LT UL XA Filter"; Filled: Codeunit "LT UL XA Filled")
    begin
        Observer.Observe('filter resolving', Format(Filter.RawResolving()));
        Observer.Observe('filter filtered', Format(Filter.RawFiltered()));
        Observer.Observe('filter decided', Format(Filter.RawDecided()));
        Observer.Observe('filter modules', Filter.RawModules());
        Observer.Observe('filter open modules', Filter.RawOpenModules());
        Observer.Observe('filter known', Format(Filter.RawKnown()));
        Observer.Observe('filter taken', Format(Filter.RawTaken()));
        Observer.Observe('filter key', Filter.KeyText());
        Observer.Observe('filled resolving', Format(Filled.RawResolving()));
        Observer.Observe('filled filtered', Format(Filled.RawFiltered()));
        Observer.Observe('filled decided', Format(Filled.RawDecided()));
        Observer.Observe('filled modules', Filled.RawModules());
        Observer.Observe('filled open modules', Filled.RawOpenModules());
        Observer.Observe('filled known', Format(Filled.RawKnown()));
        Observer.Observe('filled taken', Format(Filled.RawTaken()));
    end;
}
