// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner PR 11091, review rounds 3 and 4): what the NEXT test codeunit finds of a number sequence that a test codeunit
//   with RequiredTestIsolation = Disabled inserted or took numbers from. SeqCompanyBoundaryFunction.al (this folder) pins one
//   row: "SQFI Setup F" inserts in OnRun and commits, and the next codeunit's first Next returns the seed. This file adds the
//   rows where the test method does the work, the rollback rows, and the rows with numbers taken.
// Cells: codeunit "SQDN W <cell>" writes, "SQDN R <cell>", the next codeunit by id, reads. Every cell has two sequences:
//   SQDN-<cell>-C (company-specific, the overloads without CompanySpecific) and SQDN-<cell>-F (CompanySpecific = false).
//   Seed 100, increment 1. The reader observes Exists, Current, Next and Next again; a call that raises is observed as
//   ERR(<error text>).
//   CTL  OnRun: Insert, Commit(). The control (the shape of "SQFI Setup F").
//   CTN  the same without RequiredTestIsolation (the hub's default isolation).
//   W2   test: Insert, Commit().
//   W3   test: Insert, no Commit; the test passes.
//   W4   test with TransactionModel AutoRollback: Insert.
//   W5   test: Insert, asserterror Error.
//   W6   test: guarded `if Codeunit.Run` of a codeunit that inserts and then raises.
//   W7   test: Insert, Commit(), asserterror Error.
//   P1, P2, P3   on a sequence "SQDN Old Setup" made earlier: test takes Next once, Next twice, Range of 3; then Commit().
//   P1N  as P1 without the Commit.  P1O  as P1 in OnRun.
//   P4, P5, P6, P4N, P4O   the same five on a sequence the writer inserts first.
//   X    "SQDN X Sets": IsolatedStorage.Set, Insert, Commit(). "SQDN X Guarded" (Disabled): takes Next only when the key is
//        missing. "SQDN X Contains" reads the key, "SQDN R X" the sequences.
// Harness: TestPermissions = Disabled and no handler, so on BC 28 and later the Linux legs run these codeunits through the
//   service tier's TestRunnerHub, which takes the isolation from RequiredTestIsolation. BC 27.5 has no TestRunnerHub: its legs
//   run them through 130450 (TestIsolation = Codeunit), which takes no account of the property. The 27.5 readings are not
//   measured yet, so the BC28PLUS guards leave them unasserted there (a harness difference, not a platform difference).
// Measured (BC on Linux 28.5, standalone app with the same objects; -C and -F read the same in every cell):
//   - An inserted sequence is there in the next codeunit with Current = seed and first Next = seed: after OnRun Insert and
//     Commit (CTL), after a test's Insert with Commit (W2) and without (W3), after Insert, Commit, asserterror (W7), and after
//     an Insert inside a failed guarded Codeunit.Run (W6).
//   - It is gone (Exists No, every call raises) after an AutoRollback test (W4), after Insert and asserterror without a
//     Commit (W5), and without RequiredTestIsolation = Disabled (CTN).
//   - Numbers taken stay taken, with or without a Commit, in a test or in OnRun: after one Next the reader's Next gives
//     seed+1 (P1, P1N, P1O, P4, P4N, P4O), after two seed+2 (P2, P5), after Range(3) seed+3 (P3, P6). Current reads the seed
//     after one Next (the first Next returns the seed).
//   - X: the key is there, and the sequences read as inserted (Current seed, Next seed): the guarded codeunit took nothing.
// BC versions: 28.5, 29.0 (27.5 compiled and run, not asserted)

codeunit 64140 "SQDN Seq"
{
    procedure Ins(Name: Text; Def: Boolean)
    begin
        if Def then
            NumberSequence.Insert(Name, 100, 1)
        else
            NumberSequence.Insert(Name, 100, 1, false);
    end;

    procedure Nxt(Name: Text; Def: Boolean): BigInteger
    begin
        if Def then
            exit(NumberSequence.Next(Name));
        exit(NumberSequence.Next(Name, false));
    end;

    procedure Rng(Name: Text; Def: Boolean): BigInteger
    begin
        if Def then
            exit(NumberSequence.Range(Name, 3));
        exit(NumberSequence.Range(Name, 3, false));
    end;

    procedure Ex(Name: Text; Def: Boolean): Boolean
    begin
        if Def then
            exit(NumberSequence.Exists(Name));
        exit(NumberSequence.Exists(Name, false));
    end;

    [TryFunction]
    local procedure TryCur(Name: Text; Def: Boolean; var V: BigInteger)
    begin
        if Def then
            V := NumberSequence.Current(Name)
        else
            V := NumberSequence.Current(Name, false);
    end;

    [TryFunction]
    local procedure TryNxt(Name: Text; Def: Boolean; var V: BigInteger)
    begin
        V := Nxt(Name, Def);
    end;

    procedure Obs(Name: Text; Def: Boolean): Text
    var
        V: BigInteger;
        R: Text;
    begin
        R := 'ex=' + Format(Ex(Name, Def));
        if TryCur(Name, Def, V) then
            R += ' cur=' + Format(V)
        else
            R += ' cur=ERR(' + GetLastErrorText() + ')';
        if TryNxt(Name, Def, V) then
            R += ' n1=' + Format(V)
        else
            R += ' n1=ERR(' + GetLastErrorText() + ')';
        if TryNxt(Name, Def, V) then
            R += ' n2=' + Format(V)
        else
            R += ' n2=ERR(' + GetLastErrorText() + ')';
        exit(R);
    end;
}

codeunit 64141 "SQDN W CTL"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-CTL-C', true);
        Commit();
        S.Ins('SQDN-CTL-F', false);
        Commit();
    end;

    [Test]
    procedure CTL_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        if S.Ex('SQDN-CTL-C', true) then;
    end;
}

codeunit 64142 "SQDN R CTL"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CTL_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-CTL-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure CTL_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-CTL-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64143 "SQDN W CTN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-CTN-C', true);
        Commit();
        S.Ins('SQDN-CTN-F', false);
        Commit();
    end;

    [Test]
    procedure CTN_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        if S.Ex('SQDN-CTN-C', true) then;
    end;
}

codeunit 64144 "SQDN R CTN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CTN_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-CTN-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=No cur=ERR(The number sequence ''SQDN-CTN-C'' does not exist.) n1=ERR(The number sequence ''SQDN-CTN-C'' does not exist.) n2=ERR(The number sequence ''SQDN-CTN-C'' does not exist.)');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure CTN_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-CTN-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=No cur=ERR(The number sequence ''SQDN-CTN-F'' does not exist.) n1=ERR(The number sequence ''SQDN-CTN-F'' does not exist.) n2=ERR(The number sequence ''SQDN-CTN-F'' does not exist.)');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64145 "SQDN W W2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure W2_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-W2-C', true);
        S.Ins('SQDN-W2-F', false);
        Commit();
    end;
}

codeunit 64146 "SQDN R W2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure W2_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W2-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure W2_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W2-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64147 "SQDN W W3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure W3_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-W3-C', true);
        S.Ins('SQDN-W3-F', false);
    end;
}

codeunit 64148 "SQDN R W3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure W3_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W3-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure W3_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W3-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64149 "SQDN W W4"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure W4_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-W4-C', true);
        S.Ins('SQDN-W4-F', false);
    end;
}

codeunit 64150 "SQDN R W4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure W4_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W4-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=No cur=ERR(The number sequence ''SQDN-W4-C'' does not exist.) n1=ERR(The number sequence ''SQDN-W4-C'' does not exist.) n2=ERR(The number sequence ''SQDN-W4-C'' does not exist.)');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure W4_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W4-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=No cur=ERR(The number sequence ''SQDN-W4-F'' does not exist.) n1=ERR(The number sequence ''SQDN-W4-F'' does not exist.) n2=ERR(The number sequence ''SQDN-W4-F'' does not exist.)');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64151 "SQDN W W5"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure W5_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-W5-C', true);
        S.Ins('SQDN-W5-F', false);
        asserterror Error('SQDN');
    end;
}

codeunit 64152 "SQDN R W5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure W5_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W5-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=No cur=ERR(The number sequence ''SQDN-W5-C'' does not exist.) n1=ERR(The number sequence ''SQDN-W5-C'' does not exist.) n2=ERR(The number sequence ''SQDN-W5-C'' does not exist.)');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure W5_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W5-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=No cur=ERR(The number sequence ''SQDN-W5-F'' does not exist.) n1=ERR(The number sequence ''SQDN-W5-F'' does not exist.) n2=ERR(The number sequence ''SQDN-W5-F'' does not exist.)');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64153 "SQDN Fail W6"
{
    trigger OnRun()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-W6-C', true);
        S.Ins('SQDN-W6-F', false);
        Error('SQDN fail');
    end;
}

codeunit 64154 "SQDN W W6"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure W6_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        if Codeunit.Run(Codeunit::"SQDN Fail W6") then
            Error('SQDN: the run did not fail');
    end;
}

codeunit 64155 "SQDN R W6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure W6_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W6-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure W6_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W6-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64156 "SQDN W W7"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure W7_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-W7-C', true);
        S.Ins('SQDN-W7-F', false);
        Commit();
        asserterror Error('SQDN');
    end;
}

codeunit 64157 "SQDN R W7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure W7_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W7-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure W7_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-W7-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64158 "SQDN Old Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-P1-C', true);
        S.Ins('SQDN-P1-F', false);
        S.Ins('SQDN-P2-C', true);
        S.Ins('SQDN-P2-F', false);
        S.Ins('SQDN-P3-C', true);
        S.Ins('SQDN-P3-F', false);
        S.Ins('SQDN-P1N-C', true);
        S.Ins('SQDN-P1N-F', false);
        S.Ins('SQDN-P1O-C', true);
        S.Ins('SQDN-P1O-F', false);
        Commit();
    end;

    [Test]
    procedure Old_SequencesExist()
    var
        S: Codeunit "SQDN Seq";
    begin
        if not S.Ex('SQDN-P1-C', true) then
            Error('SQDN-P1-C is missing');
    end;
}

codeunit 64159 "SQDN W P1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P1_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Nxt('SQDN-P1-C', true);
        Commit();
        S.Nxt('SQDN-P1-F', false);
        Commit();
    end;
}

codeunit 64160 "SQDN R P1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P1_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P1-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P1_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P1-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64161 "SQDN W P2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P2_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Nxt('SQDN-P2-C', true);
        S.Nxt('SQDN-P2-C', true);
        Commit();
        S.Nxt('SQDN-P2-F', false);
        S.Nxt('SQDN-P2-F', false);
        Commit();
    end;
}

codeunit 64162 "SQDN R P2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P2_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P2-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=101 n1=102 n2=103');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P2_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P2-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=101 n1=102 n2=103');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64163 "SQDN W P3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P3_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Rng('SQDN-P3-C', true);
        Commit();
        S.Rng('SQDN-P3-F', false);
        Commit();
    end;
}

codeunit 64164 "SQDN R P3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P3_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P3-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=102 n1=103 n2=104');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P3_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P3-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=102 n1=103 n2=104');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64165 "SQDN W P1N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P1N_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Nxt('SQDN-P1N-C', true);
        S.Nxt('SQDN-P1N-F', false);
    end;
}

codeunit 64166 "SQDN R P1N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P1N_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P1N-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P1N_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P1N-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64167 "SQDN W P1O"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Nxt('SQDN-P1O-C', true);
        Commit();
        S.Nxt('SQDN-P1O-F', false);
        Commit();
    end;

    [Test]
    procedure P1O_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        if S.Ex('SQDN-P1O-C', true) then;
    end;
}

codeunit 64168 "SQDN R P1O"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P1O_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P1O-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P1O_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P1O-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64169 "SQDN W P4"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P4_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-P4-C', true);
        S.Nxt('SQDN-P4-C', true);
        Commit();
        S.Ins('SQDN-P4-F', false);
        S.Nxt('SQDN-P4-F', false);
        Commit();
    end;
}

codeunit 64170 "SQDN R P4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P4_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P4-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P4_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P4-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64171 "SQDN W P5"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P5_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-P5-C', true);
        S.Nxt('SQDN-P5-C', true);
        S.Nxt('SQDN-P5-C', true);
        Commit();
        S.Ins('SQDN-P5-F', false);
        S.Nxt('SQDN-P5-F', false);
        S.Nxt('SQDN-P5-F', false);
        Commit();
    end;
}

codeunit 64172 "SQDN R P5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P5_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P5-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=101 n1=102 n2=103');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P5_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P5-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=101 n1=102 n2=103');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64173 "SQDN W P6"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P6_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-P6-C', true);
        S.Rng('SQDN-P6-C', true);
        Commit();
        S.Ins('SQDN-P6-F', false);
        S.Rng('SQDN-P6-F', false);
        Commit();
    end;
}

codeunit 64174 "SQDN R P6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P6_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P6-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=102 n1=103 n2=104');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P6_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P6-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=102 n1=103 n2=104');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64175 "SQDN W P4N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure P4N_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-P4N-C', true);
        S.Nxt('SQDN-P4N-C', true);
        S.Ins('SQDN-P4N-F', false);
        S.Nxt('SQDN-P4N-F', false);
    end;
}

codeunit 64176 "SQDN R P4N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P4N_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P4N-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P4N_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P4N-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64177 "SQDN W P4O"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        S: Codeunit "SQDN Seq";
    begin
        S.Ins('SQDN-P4O-C', true);
        S.Nxt('SQDN-P4O-C', true);
        Commit();
        S.Ins('SQDN-P4O-F', false);
        S.Nxt('SQDN-P4O-F', false);
        Commit();
    end;

    [Test]
    procedure P4O_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        if S.Ex('SQDN-P4O-C', true) then;
    end;
}

codeunit 64178 "SQDN R P4O"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P4O_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P4O-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure P4O_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-P4O-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=101 n2=102');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}

codeunit 64179 "SQDN X Sets"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure X_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        IsolatedStorage.Set('SQDN-X-K', 'v');
        S.Ins('SQDN-X-C', true);
        S.Ins('SQDN-X-F', false);
        Commit();
    end;
}

codeunit 64180 "SQDN X Guarded"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure XG_Writes()
    var
        S: Codeunit "SQDN Seq";
    begin
        if not IsolatedStorage.Contains('SQDN-X-K') then begin
            S.Nxt('SQDN-X-C', true);
            S.Nxt('SQDN-X-F', false);
        end;
    end;
}

codeunit 64181 "SQDN X Contains"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure X_KeyIsThere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('contains', Format(IsolatedStorage.Contains('SQDN-X-K')));
#if BC28PLUS
        Observer.Expect('contains', 'Yes');
#else
        Observer.Ignore('contains');
#endif
        Observer.Verify();
    end;
}

codeunit 64182 "SQDN R X"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure X_ReadC()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-X-C', true));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure X_ReadF()
    var
        S: Codeunit "SQDN Seq";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('obs', S.Obs('SQDN-X-F', false));
#if BC28PLUS
        Observer.Expect('obs', 'ex=Yes cur=100 n1=100 n2=101');
#else
        Observer.Ignore('obs');
#endif
        Observer.Verify();
    end;
}
