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
// The expected values are the readings of the observe round, turned into Expect and Verify by convert.py per BC version, verbatim:
//   28.5 from a local leg of this corpus app (BC on Linux, the CI setup); 27.5, 28.5 and 29.0 from a standalone copy of these
//   objects with the same install code (28.5 gave the same readings in both). This pull request's CI run confirms them.
// Measured (BC on Linux, the CI setup of every leg):
//   - Every mode, every version: test A1's two Next calls return 100 and 101. Test A2 (same codeunit) and test B1 (later codeunit)
//     read Current 101, and B1's Next returns 102. No isolation mode gives the taken numbers back, in the same codeunit or later.
//   - Function (28.5, 29.0, the hub): the guard row is gone in test A2 and in test B1 (0): each test is rolled back on its own,
//     the table insert is undone, the Next calls are not. This is the reading of al-runner issue 10315 on BC 28.4.
//   - Codeunit (28.5, 29.0): test A2 still sees the guard row (1), test B1 does not (0): the codeunit is rolled back at its end.
//   - Disabled (28.5, 29.0): nothing is rolled back; test A2 and test B1 see the guard row (1).
//   - 27.5 (130450 for every codeunit): every mode reads as Codeunit (A2 1, B1 0). The two readings that differ from 28.5 and 29.0
//     (Function A2 and Disabled B1 guard_rows) carry a BC28PLUS guard; it marks the harness, not a platform change.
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
        Observer.Expect('a1_first', '100');
        Observer.Expect('a1_second', '101');
        // 27.5 runs this codeunit under 130450 (Codeunit isolation), see the header.
#if BC28PLUS
        Observer.Expect('guard_rows', '0');
#else
        Observer.Expect('guard_rows', '1');
#endif
        Observer.Expect('current', '101');
        Observer.Verify();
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
        Observer.Expect('guard_rows', '0');
        Observer.Expect('current', '101');
        Observer.Expect('next', '102');
        Observer.Verify();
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
        Observer.Expect('a1_first', '100');
        Observer.Expect('a1_second', '101');
        Observer.Expect('guard_rows', '1');
        Observer.Expect('current', '101');
        Observer.Verify();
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
        Observer.Expect('guard_rows', '0');
        Observer.Expect('current', '101');
        Observer.Expect('next', '102');
        Observer.Verify();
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
        Observer.Expect('a1_first', '100');
        Observer.Expect('a1_second', '101');
        Observer.Expect('guard_rows', '1');
        Observer.Expect('current', '101');
        Observer.Verify();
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
        // 27.5 runs this codeunit under 130450 (Codeunit isolation), see the header.
#if BC28PLUS
        Observer.Expect('guard_rows', '1');
#else
        Observer.Expect('guard_rows', '0');
#endif
        Observer.Expect('current', '101');
        Observer.Expect('next', '102');
        Observer.Verify();
    end;
}
