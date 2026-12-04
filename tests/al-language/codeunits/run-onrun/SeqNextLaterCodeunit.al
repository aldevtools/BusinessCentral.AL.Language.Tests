// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT SQH Install (73339, SeqNextHubFunction.al: makes LTSQLF, LTSQLC and LTSQLD with
//   NumberSequence.Insert(Name, 100, 1) when the app is installed, outside any test isolation)
// Probe (al-runner issue 10315): a passing test takes NumberSequence.Next twice and inserts a guard row of the app's own table.
//   What do the next test of the SAME codeunit and a test of a LATER codeunit see of the sequence (Current, then Next) and of the
//   guard row? Asked under RequiredTestIsolation = Function (the issue's shape), with Codeunit and Disabled as controls.
//   Neighbours: SeqNextHubFunction.al (the same codeunit's next test under Function, sequences with other seeds) and SeqCarry.al
//   (Restart and Delete read by later codeunits under 130450).
// Shape: per isolation mode a pair of test codeunits, run in id order: "Change" (test A1 inserts the guard row and takes Next twice;
//   test A2 observes) and "Later Reader" (test B1 observes). The sequence is the issue's: CompanyWide = true (the overloads without
//   CompanyWide), seed 100, step 1, made by install code so that it exists before any test isolation starts (issue 1614: a
//   sequence made in OnRun was sometimes rolled back with a test on BC 28.5). One sequence and one guard Mode per isolation mode.
//   The numbers are absolute: they hold on a freshly installed app, as in every CI leg.
// Harness (see SeqNextHubFunction.al and RqIsolationModes.al): on BC 28 and later the Linux legs run a test codeunit without
//   [HandlerFunctions], with TestPermissions = Disabled and without asserterror through the service tier's TestRunnerHub, which takes
//   the isolation from RequiredTestIsolation. BC 27.5 has no TestRunnerHub: its legs run every codeunit here under "Test Runner -
//   Isol. Codeunit" (130450), whatever RequiredTestIsolation says. A 27.5 difference is the harness's, not the platform's.
// Observations: a1_first, a1_second = the numbers test A1's two Next calls returned (globals of the Change codeunit); guard_rows =
//   the guard rows of the mode; current = NumberSequence.Current ('missing' when Exists is false); next = what Next returns after that (test B1
//   only, so that B1 reads Current where test A1 left it).
// BC versions: 27.5, 28.5, 29.0

table 73632 "LT SQL Guard Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Mode; Code[10]) { }
        field(2; "No."; Integer) { }
    }

    keys
    {
        key(PK; Mode, "No.") { Clustered = true; }
    }
}

codeunit 73633 "LT SQL Lib"
{
    procedure GuardRows(Mode: Code[10]): Text
    var
        Guard: Record "LT SQL Guard Row";
    begin
        Guard.SetRange(Mode, Mode);
        exit(Format(Guard.Count()));
    end;

    // Test A1: deletes the mode's guard rows, inserts row 1, takes Next twice.
    procedure Change(Mode: Code[10]; Name: Text; var First: BigInteger; var Second: BigInteger)
    var
        Guard: Record "LT SQL Guard Row";
    begin
        Guard.SetRange(Mode, Mode);
        Guard.DeleteAll();
        Guard.Init();
        Guard.Mode := Mode;
        Guard."No." := 1;
        Guard.Insert();
        First := NumberSequence.Next(Name);
        Second := NumberSequence.Next(Name);
    end;

    procedure Cur(Name: Text): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit(Format(NumberSequence.Current(Name)));
    end;

    procedure TakeNext(Name: Text): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit(Format(NumberSequence.Next(Name)));
    end;
}

// Function: test A1 takes Next twice and inserts the guard row, test A2 reads (the same codeunit).
codeunit 73634 "LT SQL Fn Change"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Lib: Codeunit "LT SQL Lib";
        First: BigInteger;
        Second: BigInteger;

    [Test]
    procedure FnA1_TakesNextTwice()
    begin
        Lib.Change('F', 'LTSQLF', First, Second);
    end;

    [Test]
    procedure FnA2_SameCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('a1_first', Format(First));
        Observer.Observe('a1_second', Format(Second));
        Observer.Observe('guard_rows', Lib.GuardRows('F'));
        Observer.Observe('current', Lib.Cur('LTSQLF'));
        Observer.Finish();
    end;
}

// Function: a later codeunit reads what the Change codeunit left.
codeunit 73635 "LT SQL Fn Later Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Lib: Codeunit "LT SQL Lib";

    [Test]
    procedure FnB1_LaterCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('guard_rows', Lib.GuardRows('F'));
        Observer.Observe('current', Lib.Cur('LTSQLF'));
        Observer.Observe('next', Lib.TakeNext('LTSQLF'));
        Observer.Finish();
    end;
}

// Codeunit: test A1 takes Next twice and inserts the guard row, test A2 reads (the same codeunit).
codeunit 73636 "LT SQL Cu Change"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Lib: Codeunit "LT SQL Lib";
        First: BigInteger;
        Second: BigInteger;

    [Test]
    procedure CuA1_TakesNextTwice()
    begin
        Lib.Change('C', 'LTSQLC', First, Second);
    end;

    [Test]
    procedure CuA2_SameCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('a1_first', Format(First));
        Observer.Observe('a1_second', Format(Second));
        Observer.Observe('guard_rows', Lib.GuardRows('C'));
        Observer.Observe('current', Lib.Cur('LTSQLC'));
        Observer.Finish();
    end;
}

// Codeunit: a later codeunit reads what the Change codeunit left.
codeunit 73637 "LT SQL Cu Later Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Lib: Codeunit "LT SQL Lib";

    [Test]
    procedure CuB1_LaterCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('guard_rows', Lib.GuardRows('C'));
        Observer.Observe('current', Lib.Cur('LTSQLC'));
        Observer.Observe('next', Lib.TakeNext('LTSQLC'));
        Observer.Finish();
    end;
}

// Disabled: test A1 takes Next twice and inserts the guard row, test A2 reads (the same codeunit).
codeunit 73638 "LT SQL Dis Change"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Lib: Codeunit "LT SQL Lib";
        First: BigInteger;
        Second: BigInteger;

    [Test]
    procedure DisA1_TakesNextTwice()
    begin
        Lib.Change('D', 'LTSQLD', First, Second);
    end;

    [Test]
    procedure DisA2_SameCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('a1_first', Format(First));
        Observer.Observe('a1_second', Format(Second));
        Observer.Observe('guard_rows', Lib.GuardRows('D'));
        Observer.Observe('current', Lib.Cur('LTSQLD'));
        Observer.Finish();
    end;
}

// Disabled: a later codeunit reads what the Change codeunit left.
codeunit 73639 "LT SQL Dis Later Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Lib: Codeunit "LT SQL Lib";

    [Test]
    procedure DisB1_LaterCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('guard_rows', Lib.GuardRows('D'));
        Observer.Observe('current', Lib.Cur('LTSQLD'));
        Observer.Observe('next', Lib.TakeNext('LTSQLD'));
        Observer.Finish();
    end;
}
