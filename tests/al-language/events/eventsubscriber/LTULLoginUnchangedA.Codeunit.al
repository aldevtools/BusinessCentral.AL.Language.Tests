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

// Part 2 (al-runner issue 9699): XApp A caches "LT UL XA One" (98925: five Booleans, one List of [Enum], a locked Label), "LT UL XA Three"
//   (98926: five Booleans, three List of [Enum]) and "LT UL XA Ask One" (98927: filled in the setup ask of a row the login inserts, then
//   changed by a second login subscriber). Each is read from test code, from the OnInsert trigger of an Insert(true) on table 74823 and
//   by the OnCompanyOpenCompleted subscriber of codeunit 74824 (a copy of what session-open code saw). Read in test 1 of codeunit C, in
//   test 2 of C after test 1 added to the lists, and in codeunit D.
// Facts of part 2 (same on BC 27.5, 28.5 and 29.0): every reader site (test code, OnInsert of Insert(true), the session-open copy) sees
//   the same state. The one-list and three-list caches hold what the login left (Decided = Yes and an empty list; the third list holds
//   one value, the other two are empty). The setup ask of the row the login inserts ran before the second login subscriber: the list
//   holds Retail (ask fill), then Restaurant (second subscriber), and Decided = Yes. The session-open subscriber ran once, after both
//   login subscribers. What test 1 adds is seen by test 2, by its OnInsert and by codeunit D; the session-open copy keeps the login state.

table 74823 "LT UL Read Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; OneState; Text[250]) { }
        field(3; ThreeState; Text[250]) { }
        field(4; AskState; Text[250]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        One: Codeunit "LT UL XA One";
        Three: Codeunit "LT UL XA Three";
        AskOne: Codeunit "LT UL XA Ask One";
    begin
        OneState := CopyStr(One.State(), 1, MaxStrLen(OneState));
        ThreeState := CopyStr(Three.State(), 1, MaxStrLen(ThreeState));
        AskState := CopyStr(AskOne.State(), 1, MaxStrLen(AskState));
    end;
}

// singleinstance-shared-on-purpose: the copy is what session-open code saw; both test codeunits C and D read the same copy.
codeunit 74824 "LT UL Open Copy"
{
    SingleInstance = true;

    var
        Calls: Integer;
        SeenOne: Text;
        SeenThree: Text;
        SeenAsk: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompanyOpenCompleted()
    var
        One: Codeunit "LT UL XA One";
        Three: Codeunit "LT UL XA Three";
        AskOne: Codeunit "LT UL XA Ask One";
    begin
        Calls += 1;
        if Calls = 1 then begin
            SeenOne := One.State();
            SeenThree := Three.State();
            SeenAsk := AskOne.State();
        end;
    end;

    procedure Report(Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('open calls', Format(Calls));
        Observer.Observe('open one', SeenOne);
        Observer.Observe('open three', SeenThree);
        Observer.Observe('open ask', SeenAsk);
    end;
}

codeunit 74825 "LT UL Shapes Reporter"
{
    procedure Report(Observer: Codeunit "Probe Observer")
    var
        One: Codeunit "LT UL XA One";
        Three: Codeunit "LT UL XA Three";
        AskOne: Codeunit "LT UL XA Ask One";
        OpenCopy: Codeunit "LT UL Open Copy";
        Row: Record "LT UL Read Row";
    begin
        Observer.Observe('test one', One.State());
        Observer.Observe('test three', Three.State());
        Observer.Observe('test ask', AskOne.State());
        Row.DeleteAll();
        Row.Init();
        Row."No." := 1;
        Row.Insert(true);
        Row.Get(1);
        Observer.Observe('insert one', Row.OneState);
        Observer.Observe('insert three', Row.ThreeState);
        Observer.Observe('insert ask', Row.AskState);
        OpenCopy.Report(Observer);
    end;

    procedure AddToLists()
    var
        One: Codeunit "LT UL XA One";
        Three: Codeunit "LT UL XA Three";
        AskOne: Codeunit "LT UL XA Ask One";
    begin
        One.TakeModules();
        Three.TakeModules();
        AskOne.TakeModules();
    end;
}

codeunit 70898 "LT UL Login Shapes C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure UlC_T1_FirstRead_ThenAdd()
    var
        Observer: Codeunit "Probe Observer";
        Reporter: Codeunit "LT UL Shapes Reporter";
    begin
        Reporter.Report(Observer);
        Reporter.AddToLists();
        Observer.Expect('test one', 'r=No f=No d=Yes m=0: k=No t=No l=LT.UL.One');
        Observer.Expect('test three', 'r=No f=No d=No m=0: o=0: x=1:2; k=Yes t=No');
        Observer.Expect('test ask', 'r=No f=No d=Yes m=2:1;2; k=Yes t=No l=LT.UL.Ask');
        Observer.Expect('insert one', 'r=No f=No d=Yes m=0: k=No t=No l=LT.UL.One');
        Observer.Expect('insert three', 'r=No f=No d=No m=0: o=0: x=1:2; k=Yes t=No');
        Observer.Expect('insert ask', 'r=No f=No d=Yes m=2:1;2; k=Yes t=No l=LT.UL.Ask');
        Observer.Expect('open calls', '1');
        Observer.Expect('open one', 'r=No f=No d=Yes m=0: k=No t=No l=LT.UL.One');
        Observer.Expect('open three', 'r=No f=No d=No m=0: o=0: x=1:2; k=Yes t=No');
        Observer.Expect('open ask', 'r=No f=No d=Yes m=2:1;2; k=Yes t=No l=LT.UL.Ask');
        Observer.Verify();
    end;

    [Test]
    procedure UlC_T2_AfterAdd()
    var
        Observer: Codeunit "Probe Observer";
        Reporter: Codeunit "LT UL Shapes Reporter";
    begin
        Reporter.Report(Observer);
        Observer.Expect('test one', 'r=No f=No d=Yes m=1:3; k=Yes t=Yes l=LT.UL.One');
        Observer.Expect('test three', 'r=No f=No d=No m=1:1; o=1:1; x=1:2; k=Yes t=Yes');
        Observer.Expect('test ask', 'r=No f=No d=Yes m=3:1;2;3; k=Yes t=Yes l=LT.UL.Ask');
        Observer.Expect('insert one', 'r=No f=No d=Yes m=1:3; k=Yes t=Yes l=LT.UL.One');
        Observer.Expect('insert three', 'r=No f=No d=No m=1:1; o=1:1; x=1:2; k=Yes t=Yes');
        Observer.Expect('insert ask', 'r=No f=No d=Yes m=3:1;2;3; k=Yes t=Yes l=LT.UL.Ask');
        Observer.Expect('open calls', '1');
        Observer.Expect('open one', 'r=No f=No d=Yes m=0: k=No t=No l=LT.UL.One');
        Observer.Expect('open three', 'r=No f=No d=No m=0: o=0: x=1:2; k=Yes t=No');
        Observer.Expect('open ask', 'r=No f=No d=Yes m=2:1;2; k=Yes t=No l=LT.UL.Ask');
        Observer.Verify();
    end;
}

codeunit 70899 "LT UL Login Shapes D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure UlD_T1_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Reporter: Codeunit "LT UL Shapes Reporter";
    begin
        Reporter.Report(Observer);
        Observer.Expect('test one', 'r=No f=No d=Yes m=1:3; k=Yes t=Yes l=LT.UL.One');
        Observer.Expect('test three', 'r=No f=No d=No m=1:1; o=1:1; x=1:2; k=Yes t=Yes');
        Observer.Expect('test ask', 'r=No f=No d=Yes m=3:1;2;3; k=Yes t=Yes l=LT.UL.Ask');
        Observer.Expect('insert one', 'r=No f=No d=Yes m=1:3; k=Yes t=Yes l=LT.UL.One');
        Observer.Expect('insert three', 'r=No f=No d=No m=1:1; o=1:1; x=1:2; k=Yes t=Yes');
        Observer.Expect('insert ask', 'r=No f=No d=Yes m=3:1;2;3; k=Yes t=Yes l=LT.UL.Ask');
        Observer.Expect('open calls', '1');
        Observer.Expect('open one', 'r=No f=No d=Yes m=0: k=No t=No l=LT.UL.One');
        Observer.Expect('open three', 'r=No f=No d=No m=0: o=0: x=1:2; k=Yes t=No');
        Observer.Expect('open ask', 'r=No f=No d=Yes m=2:1;2; k=Yes t=No l=LT.UL.Ask');
        Observer.Verify();
    end;
}
