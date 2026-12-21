// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects below (ids 98129-98153, prefix "NSQ")
// Probe (al-runner issue 10496): what a LATER test codeunit reads of a number sequence after an earlier test codeunit under codeunit
//   isolation (runner 130450) took numbers from it, restarted it or deleted it, and what it reads of the sequences the earlier
//   codeunit did not touch. SeqRestartRollback.al (this folder) has the restart and delete cells for sequences that the codeunit's own OnRun
//   makes; this file adds the sequences that an earlier codeunit made, an unrelated sequence beside a restart or delete, the sequences
//   that a codeunit takes numbers from and nothing else, and a Disabled codeunit before.
// Shape: "NSQ Setup" (98131, RequiredTestIsolation = Disabled) makes the older sequences in its OnRun and commits ("older"); a cell codeunit
//   makes its "own" sequences in its own OnRun and commits. Every sequence is CompanyWide = true, seed 1, increment 1. A cell has A_Seed
//   (commits a row), B_Act (the steps, logged) and C_Report (the later test of the codeunit reads and takes a Next; asserts the log). A step is
//   Next, Restart(1000000), Delete or Delete and Insert(500, 1); a write is a Record insert; an asserterror follows the write or comes alone.
//   Codeunits with a handler run under "Test Runner - Isol. Codeunit" (130450). "NSQ Reader" (98151) is the later codeunit: A_Current
//   reads Exists and Current of every sequence, B_Next takes a Next of each. "NSQ Late" (98149) and "NSQ Late Setup" (98150, Disabled)
//   make sequences after the cells.
//   - O1-O7 older sequence: O1 Next, Next. O2 Next, Restart, write, asserterror. O3 Next, Delete, write, asserterror. O4 Next, Delete and Insert,
//     asserterror (no write). O5 Delete and Insert, Next, write, asserterror. O6 Next, Restart, asserterror (no write). O7 Next, Delete,
//     asserterror (no write).
//   - N1-N3 own sequence: N1 Next, Next. N2 Next, Restart, write, asserterror. N3 Next, Delete, write, asserterror (the shape of "LT SRB D9").
//   - M1, M2 a restart or delete of an older sequence A beside an older sequence B that only takes Next, and an own sequence C that takes a Next.
//   - X1-X3 (from BC 28): codeunit under RequiredTestIsolation = Disabled. X1 Next, Restart, Commit. X2 Next, Delete and Insert, Next, Commit.
//     X3 Next, Delete, write, asserterror. Y1, Y2 as O3 and O2, in codeunits that run after the Disabled ones.
// Measured on BC 27.5, 28.5 and 29.0 (the standalone app of the probe; the same values on all three except where "from BC 28" is said):
//   - A sequence that an EARLIER codeunit made (O, M): the numbers a test took stay taken for the later codeunits (O1: Reader finds
//     Current 3 after the codeunit took 2 and its later test one more). A Restart or Delete (and Insert) of it is undone for the later
//     codeunits, with the numbers taken after it, also when no write comes before the asserterror (O4, O6, O7 keep the step inside the
//     codeunit, the Reader finds the sequence as it was before the step), and the numbers taken BEFORE the step stay (O3, O2: the
//     Reader finds the sequence one past them). A Next that the later test of the codeunit takes after the undone step stays taken.
//   - A sequence that the codeunit's OWN OnRun made (N, M, the Late codeunit): the later codeunits find it as OnRun left it (Current 1, Next
//     returns 1), also in N1 where the tests only took numbers and did no Restart or Delete.
//   - Beside a restart or delete of an older sequence A (M1, M2), an older sequence B that only took numbers keeps them, and an own
//     sequence C is as OnRun left it: what happens to one sequence does not touch another.
//   - A sequence that no earlier codeunit touched (U1) is as it was; U2 took a Next in "NSQ Late" and the Reader finds it taken. A sequence
//     that "NSQ Late Setup" made (LATE2) is read as made.
//   - From BC 28: a Disabled codeunit's Restart (X1), Delete and Insert (X2) and Delete (X3, also with a write and an asserterror) stand for
//     the later codeunits ("NSQ Reader X"). On BC 28 and later the Disabled codeunits (Setup, X1-X3, Late Setup) run before every codeunit of
//     isolation Codeunit whatever their ids, on 27.5 in id order and under codeunit isolation (so the cells X1-X3 are left out of 27.5).
// Not measured: Range, Insert of the same name and Restart of it by the later codeunit; the same cells with TestIsolation = Function or another
//   runner; CompanyWide = false; a sequence that a platform or base app code takes numbers from; an older sequence that the earlier codeunit
//   restarted AND deleted; a Disabled codeunit that runs after a codeunit of isolation Codeunit (not possible on BC 28 and later: the Disabled
//   codeunits run first).
codeunit 98129 "NSQ Probe"
{
    procedure State(Name: Text): Text
    begin
        if NumberSequence.Exists(Name, true) then
            exit('exists/' + Format(NumberSequence.Current(Name, true)));
        exit('missing');
    end;

    procedure TakeNext(Name: Text): Text
    begin
        if NumberSequence.Exists(Name, true) then
            exit(Format(NumberSequence.Next(Name, true)));
        exit('missing');
    end;

    procedure Fresh(Name: Text)
    begin
        if NumberSequence.Exists(Name, true) then
            NumberSequence.Delete(Name, true);
        NumberSequence.Insert(Name, 1, 1, true);
    end;

    procedure Seed()
    var
        Row: Record "NSQ Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(false);
        Commit();
    end;

    procedure WriteRow()
    var
        Row: Record "NSQ Row";
    begin
        Row.Id := 2;
        Row.Insert(false);
    end;

    procedure Step(Name: Text; Op: Text)
    begin
        case Op of
            'R':
                NumberSequence.Restart(Name, 1000000, true);
            'D':
                NumberSequence.Delete(Name, true);
            'DI':
                begin
                    NumberSequence.Delete(Name, true);
                    NumberSequence.Insert(Name, 500, 1, true);
                end;
        end;
    end;
}

table 98130 "NSQ Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// Setup (D): makes every older sequence and commits
codeunit 98131 "NSQ Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-O1');
        Probe.Fresh('NSQ-O2');
        Probe.Fresh('NSQ-O3');
        Probe.Fresh('NSQ-O4');
        Probe.Fresh('NSQ-O5');
        Probe.Fresh('NSQ-O6');
        Probe.Fresh('NSQ-O7');
        Probe.Fresh('NSQ-M1A');
        Probe.Fresh('NSQ-M1B');
        Probe.Fresh('NSQ-M2B');
        Probe.Fresh('NSQ-M2A');
        Probe.Fresh('NSQ-X1');
        Probe.Fresh('NSQ-X2');
        Probe.Fresh('NSQ-X3');
        Probe.Fresh('NSQ-Y1');
        Probe.Fresh('NSQ-Y2');
        Probe.Fresh('NSQ-U1');
        Probe.Fresh('NSQ-U2');
        Commit();
    end;

    [Test]
    procedure A_Make()
    begin
        Probe.State('NSQ-U1');
    end;
}

// O1 (C): older, Next Next
codeunit 98132 "NSQ O1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O1', Probe.State('NSQ-O1'));
        Log('next:O1', Probe.TakeNext('NSQ-O1'));
        Log('next:O1', Probe.TakeNext('NSQ-O1'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O1', Probe.State('NSQ-O1'));
        Observer.Observe('later_test_next:O1', Probe.TakeNext('NSQ-O1'));
        Observer.Observe('later_test_current_after_next:O1', Probe.State('NSQ-O1'));
        Observer.Expect('start:O1', 'exists/1');
        Observer.Expect('next:O1', '1');
        Observer.Expect('next:O1', '2');
        Observer.Expect('later_test_current:O1', 'exists/2');
        Observer.Expect('later_test_next:O1', '3');
        Observer.Expect('later_test_current_after_next:O1', 'exists/3');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// O2 (C): older, Next, Restart, write, asserterror
codeunit 98133 "NSQ O2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O2', Probe.State('NSQ-O2'));
        Log('next:O2', Probe.TakeNext('NSQ-O2'));
        Probe.Step('NSQ-O2', 'R');
        Log('after_R:O2', Probe.State('NSQ-O2'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:O2', Probe.State('NSQ-O2'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O2', Probe.State('NSQ-O2'));
        Observer.Observe('later_test_next:O2', Probe.TakeNext('NSQ-O2'));
        Observer.Observe('later_test_current_after_next:O2', Probe.State('NSQ-O2'));
        Observer.Expect('start:O2', 'exists/1');
        Observer.Expect('next:O2', '1');
        Observer.Expect('after_R:O2', 'exists/1000000');
        Observer.Expect('after_rollback:O2', 'exists/1');
        Observer.Expect('later_test_current:O2', 'exists/1');
        Observer.Expect('later_test_next:O2', '2');
        Observer.Expect('later_test_current_after_next:O2', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// O3 (C): older, Next, Delete, write, asserterror
codeunit 98134 "NSQ O3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O3', Probe.State('NSQ-O3'));
        Log('next:O3', Probe.TakeNext('NSQ-O3'));
        Probe.Step('NSQ-O3', 'D');
        Log('after_D:O3', Probe.State('NSQ-O3'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:O3', Probe.State('NSQ-O3'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O3', Probe.State('NSQ-O3'));
        Observer.Observe('later_test_next:O3', Probe.TakeNext('NSQ-O3'));
        Observer.Observe('later_test_current_after_next:O3', Probe.State('NSQ-O3'));
        Observer.Expect('start:O3', 'exists/1');
        Observer.Expect('next:O3', '1');
        Observer.Expect('after_D:O3', 'missing');
        Observer.Expect('after_rollback:O3', 'exists/1');
        Observer.Expect('later_test_current:O3', 'exists/1');
        Observer.Expect('later_test_next:O3', '2');
        Observer.Expect('later_test_current_after_next:O3', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// O4 (C): older, Next, Delete+Insert(500), asserterror (no write)
codeunit 98135 "NSQ O4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O4', Probe.State('NSQ-O4'));
        Log('next:O4', Probe.TakeNext('NSQ-O4'));
        Probe.Step('NSQ-O4', 'DI');
        Log('after_DI:O4', Probe.State('NSQ-O4'));
        asserterror Error('probe');
        Log('after_rollback:O4', Probe.State('NSQ-O4'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O4', Probe.State('NSQ-O4'));
        Observer.Observe('later_test_next:O4', Probe.TakeNext('NSQ-O4'));
        Observer.Observe('later_test_current_after_next:O4', Probe.State('NSQ-O4'));
        Observer.Expect('start:O4', 'exists/1');
        Observer.Expect('next:O4', '1');
        Observer.Expect('after_DI:O4', 'exists/500');
        Observer.Expect('after_rollback:O4', 'exists/500');
        Observer.Expect('later_test_current:O4', 'exists/500');
        Observer.Expect('later_test_next:O4', '500');
        Observer.Expect('later_test_current_after_next:O4', 'exists/500');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// O5 (C): older, Delete+Insert(500), Next, write, asserterror
codeunit 98136 "NSQ O5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O5', Probe.State('NSQ-O5'));
        Probe.Step('NSQ-O5', 'DI');
        Log('after_DI:O5', Probe.State('NSQ-O5'));
        Log('next:O5', Probe.TakeNext('NSQ-O5'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:O5', Probe.State('NSQ-O5'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O5', Probe.State('NSQ-O5'));
        Observer.Observe('later_test_next:O5', Probe.TakeNext('NSQ-O5'));
        Observer.Observe('later_test_current_after_next:O5', Probe.State('NSQ-O5'));
        Observer.Expect('start:O5', 'exists/1');
        Observer.Expect('after_DI:O5', 'exists/500');
        Observer.Expect('next:O5', '500');
        Observer.Expect('after_rollback:O5', 'exists/1');
        Observer.Expect('later_test_current:O5', 'exists/1');
        Observer.Expect('later_test_next:O5', '1');
        Observer.Expect('later_test_current_after_next:O5', 'exists/1');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// O6 (C): older, Next, Restart, asserterror (no write)
codeunit 98137 "NSQ O6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O6', Probe.State('NSQ-O6'));
        Log('next:O6', Probe.TakeNext('NSQ-O6'));
        Probe.Step('NSQ-O6', 'R');
        Log('after_R:O6', Probe.State('NSQ-O6'));
        asserterror Error('probe');
        Log('after_rollback:O6', Probe.State('NSQ-O6'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O6', Probe.State('NSQ-O6'));
        Observer.Observe('later_test_next:O6', Probe.TakeNext('NSQ-O6'));
        Observer.Observe('later_test_current_after_next:O6', Probe.State('NSQ-O6'));
        Observer.Expect('start:O6', 'exists/1');
        Observer.Expect('next:O6', '1');
        Observer.Expect('after_R:O6', 'exists/1000000');
        Observer.Expect('after_rollback:O6', 'exists/1000000');
        Observer.Expect('later_test_current:O6', 'exists/1000000');
        Observer.Expect('later_test_next:O6', '1000000');
        Observer.Expect('later_test_current_after_next:O6', 'exists/1000000');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// O7 (C): older, Next, Delete, asserterror (no write)
codeunit 98138 "NSQ O7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:O7', Probe.State('NSQ-O7'));
        Log('next:O7', Probe.TakeNext('NSQ-O7'));
        Probe.Step('NSQ-O7', 'D');
        Log('after_D:O7', Probe.State('NSQ-O7'));
        asserterror Error('probe');
        Log('after_rollback:O7', Probe.State('NSQ-O7'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:O7', Probe.State('NSQ-O7'));
        Observer.Observe('later_test_next:O7', Probe.TakeNext('NSQ-O7'));
        Observer.Observe('later_test_current_after_next:O7', Probe.State('NSQ-O7'));
        Observer.Expect('start:O7', 'exists/1');
        Observer.Expect('next:O7', '1');
        Observer.Expect('after_D:O7', 'missing');
        Observer.Expect('after_rollback:O7', 'missing');
        Observer.Expect('later_test_current:O7', 'missing');
        Observer.Expect('later_test_next:O7', 'missing');
        Observer.Expect('later_test_current_after_next:O7', 'missing');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// N1 (C): own (OnRun), Next Next
codeunit 98139 "NSQ N1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-N1');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:N1', Probe.State('NSQ-N1'));
        Log('next:N1', Probe.TakeNext('NSQ-N1'));
        Log('next:N1', Probe.TakeNext('NSQ-N1'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:N1', Probe.State('NSQ-N1'));
        Observer.Observe('later_test_next:N1', Probe.TakeNext('NSQ-N1'));
        Observer.Observe('later_test_current_after_next:N1', Probe.State('NSQ-N1'));
        Observer.Expect('start:N1', 'exists/1');
        Observer.Expect('next:N1', '1');
        Observer.Expect('next:N1', '2');
        Observer.Expect('later_test_current:N1', 'exists/2');
        Observer.Expect('later_test_next:N1', '3');
        Observer.Expect('later_test_current_after_next:N1', 'exists/3');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// N2 (C): own, Next, Restart, write, asserterror
codeunit 98140 "NSQ N2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-N2');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:N2', Probe.State('NSQ-N2'));
        Log('next:N2', Probe.TakeNext('NSQ-N2'));
        Probe.Step('NSQ-N2', 'R');
        Log('after_R:N2', Probe.State('NSQ-N2'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:N2', Probe.State('NSQ-N2'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:N2', Probe.State('NSQ-N2'));
        Observer.Observe('later_test_next:N2', Probe.TakeNext('NSQ-N2'));
        Observer.Observe('later_test_current_after_next:N2', Probe.State('NSQ-N2'));
        Observer.Expect('start:N2', 'exists/1');
        Observer.Expect('next:N2', '1');
        Observer.Expect('after_R:N2', 'exists/1000000');
        Observer.Expect('after_rollback:N2', 'exists/1');
        Observer.Expect('later_test_current:N2', 'exists/1');
        Observer.Expect('later_test_next:N2', '2');
        Observer.Expect('later_test_current_after_next:N2', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// N3 (C): own, Next, Delete, write, asserterror (SRB D9 shape)
codeunit 98141 "NSQ N3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-N3');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:N3', Probe.State('NSQ-N3'));
        Log('next:N3', Probe.TakeNext('NSQ-N3'));
        Probe.Step('NSQ-N3', 'D');
        Log('after_D:N3', Probe.State('NSQ-N3'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:N3', Probe.State('NSQ-N3'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:N3', Probe.State('NSQ-N3'));
        Observer.Observe('later_test_next:N3', Probe.TakeNext('NSQ-N3'));
        Observer.Observe('later_test_current_after_next:N3', Probe.State('NSQ-N3'));
        Observer.Expect('start:N3', 'exists/1');
        Observer.Expect('next:N3', '1');
        Observer.Expect('after_D:N3', 'missing');
        Observer.Expect('after_rollback:N3', 'exists/1');
        Observer.Expect('later_test_current:N3', 'exists/1');
        Observer.Expect('later_test_next:N3', '2');
        Observer.Expect('later_test_current_after_next:N3', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// M1 (C): older A: Next Delete write asserterror; older B Next Next; own C Next
codeunit 98142 "NSQ M1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-M1C');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:M1A', Probe.State('NSQ-M1A'));
        Log('start:M1B', Probe.State('NSQ-M1B'));
        Log('start:M1C', Probe.State('NSQ-M1C'));
        Log('next:M1A', Probe.TakeNext('NSQ-M1A'));
        Probe.Step('NSQ-M1A', 'D');
        Log('after_D:M1A', Probe.State('NSQ-M1A'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:M1A', Probe.State('NSQ-M1A'));
        Log('after_rollback:M1B', Probe.State('NSQ-M1B'));
        Log('after_rollback:M1C', Probe.State('NSQ-M1C'));
        Log('next:M1B', Probe.TakeNext('NSQ-M1B'));
        Log('next:M1B', Probe.TakeNext('NSQ-M1B'));
        Log('next:M1C', Probe.TakeNext('NSQ-M1C'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:M1A', Probe.State('NSQ-M1A'));
        Observer.Observe('later_test_next:M1A', Probe.TakeNext('NSQ-M1A'));
        Observer.Observe('later_test_current_after_next:M1A', Probe.State('NSQ-M1A'));
        Observer.Observe('later_test_current:M1B', Probe.State('NSQ-M1B'));
        Observer.Observe('later_test_next:M1B', Probe.TakeNext('NSQ-M1B'));
        Observer.Observe('later_test_current_after_next:M1B', Probe.State('NSQ-M1B'));
        Observer.Observe('later_test_current:M1C', Probe.State('NSQ-M1C'));
        Observer.Observe('later_test_next:M1C', Probe.TakeNext('NSQ-M1C'));
        Observer.Observe('later_test_current_after_next:M1C', Probe.State('NSQ-M1C'));
        Observer.Expect('start:M1A', 'exists/1');
        Observer.Expect('start:M1B', 'exists/1');
        Observer.Expect('start:M1C', 'exists/1');
        Observer.Expect('next:M1A', '1');
        Observer.Expect('after_D:M1A', 'missing');
        Observer.Expect('after_rollback:M1A', 'exists/1');
        Observer.Expect('after_rollback:M1B', 'exists/1');
        Observer.Expect('after_rollback:M1C', 'exists/1');
        Observer.Expect('next:M1B', '1');
        Observer.Expect('next:M1B', '2');
        Observer.Expect('next:M1C', '1');
        Observer.Expect('later_test_current:M1A', 'exists/1');
        Observer.Expect('later_test_next:M1A', '2');
        Observer.Expect('later_test_current_after_next:M1A', 'exists/2');
        Observer.Expect('later_test_current:M1B', 'exists/2');
        Observer.Expect('later_test_next:M1B', '3');
        Observer.Expect('later_test_current_after_next:M1B', 'exists/3');
        Observer.Expect('later_test_current:M1C', 'exists/1');
        Observer.Expect('later_test_next:M1C', '2');
        Observer.Expect('later_test_current_after_next:M1C', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// M2 (C): older A Restart write asserterror; older B Next; own C Next
codeunit 98143 "NSQ M2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-M2C');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:M2B', Probe.State('NSQ-M2B'));
        Log('start:M2A', Probe.State('NSQ-M2A'));
        Log('start:M2C', Probe.State('NSQ-M2C'));
        Log('next:M2B', Probe.TakeNext('NSQ-M2B'));
        Probe.Step('NSQ-M2A', 'R');
        Log('after_R:M2A', Probe.State('NSQ-M2A'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:M2B', Probe.State('NSQ-M2B'));
        Log('after_rollback:M2A', Probe.State('NSQ-M2A'));
        Log('after_rollback:M2C', Probe.State('NSQ-M2C'));
        Log('next:M2C', Probe.TakeNext('NSQ-M2C'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:M2B', Probe.State('NSQ-M2B'));
        Observer.Observe('later_test_next:M2B', Probe.TakeNext('NSQ-M2B'));
        Observer.Observe('later_test_current_after_next:M2B', Probe.State('NSQ-M2B'));
        Observer.Observe('later_test_current:M2A', Probe.State('NSQ-M2A'));
        Observer.Observe('later_test_next:M2A', Probe.TakeNext('NSQ-M2A'));
        Observer.Observe('later_test_current_after_next:M2A', Probe.State('NSQ-M2A'));
        Observer.Observe('later_test_current:M2C', Probe.State('NSQ-M2C'));
        Observer.Observe('later_test_next:M2C', Probe.TakeNext('NSQ-M2C'));
        Observer.Observe('later_test_current_after_next:M2C', Probe.State('NSQ-M2C'));
        Observer.Expect('start:M2B', 'exists/1');
        Observer.Expect('start:M2A', 'exists/1');
        Observer.Expect('start:M2C', 'exists/1');
        Observer.Expect('next:M2B', '1');
        Observer.Expect('after_R:M2A', 'exists/1000000');
        Observer.Expect('after_rollback:M2B', 'exists/1');
        Observer.Expect('after_rollback:M2A', 'exists/1');
        Observer.Expect('after_rollback:M2C', 'exists/1');
        Observer.Expect('next:M2C', '1');
        Observer.Expect('later_test_current:M2B', 'exists/1');
        Observer.Expect('later_test_next:M2B', '2');
        Observer.Expect('later_test_current_after_next:M2B', 'exists/2');
        Observer.Expect('later_test_current:M2A', 'exists/1');
        Observer.Expect('later_test_next:M2A', '1');
        Observer.Expect('later_test_current_after_next:M2A', 'exists/1');
        Observer.Expect('later_test_current:M2C', 'exists/1');
        Observer.Expect('later_test_next:M2C', '2');
        Observer.Expect('later_test_current_after_next:M2C', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

#if BC28PLUS
// X1 (D): Disabled: older, Next, Restart, Commit
codeunit 98144 "NSQ X1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    procedure A_Seed()
    begin
        Probe.Seed();
    end;

    [Test]
    procedure B_Act()
    begin
        Log('start:X1', Probe.State('NSQ-X1'));
        Log('next:X1', Probe.TakeNext('NSQ-X1'));
        Probe.Step('NSQ-X1', 'R');
        Log('after_R:X1', Probe.State('NSQ-X1'));
        Commit();
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:X1', Probe.State('NSQ-X1'));
        Observer.Observe('later_test_next:X1', Probe.TakeNext('NSQ-X1'));
        Observer.Observe('later_test_current_after_next:X1', Probe.State('NSQ-X1'));
        Observer.Expect('start:X1', 'exists/1');
        Observer.Expect('next:X1', '1');
        Observer.Expect('after_R:X1', 'exists/1000000');
        Observer.Expect('later_test_current:X1', 'exists/1000000');
        Observer.Expect('later_test_next:X1', '1000000');
        Observer.Expect('later_test_current_after_next:X1', 'exists/1000000');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;
}

#endif

#if BC28PLUS
// X2 (D): Disabled: older, Next, Delete+Insert, Next, Commit
codeunit 98145 "NSQ X2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    procedure A_Seed()
    begin
        Probe.Seed();
    end;

    [Test]
    procedure B_Act()
    begin
        Log('start:X2', Probe.State('NSQ-X2'));
        Log('next:X2', Probe.TakeNext('NSQ-X2'));
        Probe.Step('NSQ-X2', 'DI');
        Log('after_DI:X2', Probe.State('NSQ-X2'));
        Log('next:X2', Probe.TakeNext('NSQ-X2'));
        Commit();
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:X2', Probe.State('NSQ-X2'));
        Observer.Observe('later_test_next:X2', Probe.TakeNext('NSQ-X2'));
        Observer.Observe('later_test_current_after_next:X2', Probe.State('NSQ-X2'));
        Observer.Expect('start:X2', 'exists/1');
        Observer.Expect('next:X2', '1');
        Observer.Expect('after_DI:X2', 'exists/500');
        Observer.Expect('next:X2', '500');
        Observer.Expect('later_test_current:X2', 'exists/500');
        Observer.Expect('later_test_next:X2', '501');
        Observer.Expect('later_test_current_after_next:X2', 'exists/501');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;
}

#endif

#if BC28PLUS
// X3 (D): Disabled: older, Next, Delete, write, asserterror
codeunit 98146 "NSQ X3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    procedure A_Seed()
    begin
        Probe.Seed();
    end;

    [Test]
    procedure B_Act()
    begin
        Log('start:X3', Probe.State('NSQ-X3'));
        Log('next:X3', Probe.TakeNext('NSQ-X3'));
        Probe.Step('NSQ-X3', 'D');
        Log('after_D:X3', Probe.State('NSQ-X3'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:X3', Probe.State('NSQ-X3'));
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:X3', Probe.State('NSQ-X3'));
        Observer.Observe('later_test_next:X3', Probe.TakeNext('NSQ-X3'));
        Observer.Observe('later_test_current_after_next:X3', Probe.State('NSQ-X3'));
        Observer.Expect('start:X3', 'exists/1');
        Observer.Expect('next:X3', '1');
        Observer.Expect('after_D:X3', 'missing');
        Observer.Expect('after_rollback:X3', 'missing');
        Observer.Expect('later_test_current:X3', 'missing');
        Observer.Expect('later_test_next:X3', 'missing');
        Observer.Expect('later_test_current_after_next:X3', 'missing');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;
}

#endif

// Y1 (C): after Disabled: older, Next, Delete, write, asserterror
codeunit 98147 "NSQ Y1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:Y1', Probe.State('NSQ-Y1'));
        Log('next:Y1', Probe.TakeNext('NSQ-Y1'));
        Probe.Step('NSQ-Y1', 'D');
        Log('after_D:Y1', Probe.State('NSQ-Y1'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:Y1', Probe.State('NSQ-Y1'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:Y1', Probe.State('NSQ-Y1'));
        Observer.Observe('later_test_next:Y1', Probe.TakeNext('NSQ-Y1'));
        Observer.Observe('later_test_current_after_next:Y1', Probe.State('NSQ-Y1'));
        Observer.Expect('start:Y1', 'exists/1');
        Observer.Expect('next:Y1', '1');
        Observer.Expect('after_D:Y1', 'missing');
        Observer.Expect('after_rollback:Y1', 'exists/1');
        Observer.Expect('later_test_current:Y1', 'exists/1');
        Observer.Expect('later_test_next:Y1', '2');
        Observer.Expect('later_test_current_after_next:Y1', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// Y2 (C): after Disabled: older, Next, Restart, write, asserterror
codeunit 98148 "NSQ Y2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        Keys: List of [Text];
        Values: List of [Text];

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsq');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsq');
        Log('start:Y2', Probe.State('NSQ-Y2'));
        Log('next:Y2', Probe.TakeNext('NSQ-Y2'));
        Probe.Step('NSQ-Y2', 'R');
        Log('after_R:Y2', Probe.State('NSQ-Y2'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback:Y2', Probe.State('NSQ-Y2'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsq');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current:Y2', Probe.State('NSQ-Y2'));
        Observer.Observe('later_test_next:Y2', Probe.TakeNext('NSQ-Y2'));
        Observer.Observe('later_test_current_after_next:Y2', Probe.State('NSQ-Y2'));
        Observer.Expect('start:Y2', 'exists/1');
        Observer.Expect('next:Y2', '1');
        Observer.Expect('after_R:Y2', 'exists/1000000');
        Observer.Expect('after_rollback:Y2', 'exists/1');
        Observer.Expect('later_test_current:Y2', 'exists/1');
        Observer.Expect('later_test_next:Y2', '2');
        Observer.Expect('later_test_current_after_next:Y2', 'exists/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// Late (C): own LATE1 made in OnRun; reads the untouched older U1 and U2, takes a Next of U2 and LATE1
codeunit 98149 "NSQ Late"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-LATE1');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsq');
        Observer.Observe('late1_start', Probe.State('NSQ-LATE1'));
        Observer.Observe('late1_next', Probe.TakeNext('NSQ-LATE1'));
        Observer.Observe('u1_start', Probe.State('NSQ-U1'));
        Observer.Observe('u2_start', Probe.State('NSQ-U2'));
        Observer.Observe('u2_next', Probe.TakeNext('NSQ-U2'));
        Observer.Expect('late1_start', 'exists/1');
        Observer.Expect('late1_next', '1');
        Observer.Expect('u1_start', 'exists/1');
        Observer.Expect('u2_start', 'exists/1');
        Observer.Expect('u2_next', '1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// Late Setup (D): LATE2 made by a Disabled codeunit after the cells
codeunit 98150 "NSQ Late Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-LATE2');
        Commit();
    end;

    [Test]
    procedure A_Make()
    begin
        Probe.State('NSQ-LATE2');
    end;
}

// Reader (C): every name, Current then Next, in a later codeunit
codeunit 98151 "NSQ Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Current()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsq');
        Observer.Observe('cur:O1', Probe.State('NSQ-O1'));
        Observer.Observe('cur:O2', Probe.State('NSQ-O2'));
        Observer.Observe('cur:O3', Probe.State('NSQ-O3'));
        Observer.Observe('cur:O4', Probe.State('NSQ-O4'));
        Observer.Observe('cur:O5', Probe.State('NSQ-O5'));
        Observer.Observe('cur:O6', Probe.State('NSQ-O6'));
        Observer.Observe('cur:O7', Probe.State('NSQ-O7'));
        Observer.Observe('cur:N1', Probe.State('NSQ-N1'));
        Observer.Observe('cur:N2', Probe.State('NSQ-N2'));
        Observer.Observe('cur:N3', Probe.State('NSQ-N3'));
        Observer.Observe('cur:M1C', Probe.State('NSQ-M1C'));
        Observer.Observe('cur:M1A', Probe.State('NSQ-M1A'));
        Observer.Observe('cur:M1B', Probe.State('NSQ-M1B'));
        Observer.Observe('cur:M2C', Probe.State('NSQ-M2C'));
        Observer.Observe('cur:M2B', Probe.State('NSQ-M2B'));
        Observer.Observe('cur:M2A', Probe.State('NSQ-M2A'));
        Observer.Observe('cur:Y1', Probe.State('NSQ-Y1'));
        Observer.Observe('cur:Y2', Probe.State('NSQ-Y2'));
        Observer.Observe('cur:U1', Probe.State('NSQ-U1'));
        Observer.Observe('cur:U2', Probe.State('NSQ-U2'));
        Observer.Observe('cur:LATE1', Probe.State('NSQ-LATE1'));
        Observer.Observe('cur:LATE2', Probe.State('NSQ-LATE2'));
        Observer.Expect('cur:O1', 'exists/3');
        Observer.Expect('cur:O2', 'exists/2');
        Observer.Expect('cur:O3', 'exists/2');
        Observer.Expect('cur:O4', 'exists/1');
        Observer.Expect('cur:O5', 'exists/1');
        Observer.Expect('cur:O6', 'exists/1');
        Observer.Expect('cur:O7', 'exists/1');
        Observer.Expect('cur:N1', 'exists/1');
        Observer.Expect('cur:N2', 'exists/1');
        Observer.Expect('cur:N3', 'exists/1');
        Observer.Expect('cur:M1C', 'exists/1');
        Observer.Expect('cur:M1A', 'exists/2');
        Observer.Expect('cur:M1B', 'exists/3');
        Observer.Expect('cur:M2C', 'exists/1');
        Observer.Expect('cur:M2B', 'exists/2');
        Observer.Expect('cur:M2A', 'exists/1');
        Observer.Expect('cur:X1', 'exists/1000000');
        Observer.Expect('cur:X2', 'exists/501');
        Observer.Expect('cur:X3', 'missing');
        Observer.Expect('cur:Y1', 'exists/2');
        Observer.Expect('cur:Y2', 'exists/2');
        Observer.Expect('cur:U1', 'exists/1');
        Observer.Expect('cur:U2', 'exists/1');
        Observer.Expect('cur:LATE1', 'exists/1');
        Observer.Expect('cur:LATE2', 'exists/1');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Next()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsq');
        Observer.Observe('next:O1', Probe.TakeNext('NSQ-O1'));
        Observer.Observe('next:O2', Probe.TakeNext('NSQ-O2'));
        Observer.Observe('next:O3', Probe.TakeNext('NSQ-O3'));
        Observer.Observe('next:O4', Probe.TakeNext('NSQ-O4'));
        Observer.Observe('next:O5', Probe.TakeNext('NSQ-O5'));
        Observer.Observe('next:O6', Probe.TakeNext('NSQ-O6'));
        Observer.Observe('next:O7', Probe.TakeNext('NSQ-O7'));
        Observer.Observe('next:N1', Probe.TakeNext('NSQ-N1'));
        Observer.Observe('next:N2', Probe.TakeNext('NSQ-N2'));
        Observer.Observe('next:N3', Probe.TakeNext('NSQ-N3'));
        Observer.Observe('next:M1C', Probe.TakeNext('NSQ-M1C'));
        Observer.Observe('next:M1A', Probe.TakeNext('NSQ-M1A'));
        Observer.Observe('next:M1B', Probe.TakeNext('NSQ-M1B'));
        Observer.Observe('next:M2C', Probe.TakeNext('NSQ-M2C'));
        Observer.Observe('next:M2B', Probe.TakeNext('NSQ-M2B'));
        Observer.Observe('next:M2A', Probe.TakeNext('NSQ-M2A'));
        Observer.Observe('next:Y1', Probe.TakeNext('NSQ-Y1'));
        Observer.Observe('next:Y2', Probe.TakeNext('NSQ-Y2'));
        Observer.Observe('next:U1', Probe.TakeNext('NSQ-U1'));
        Observer.Observe('next:U2', Probe.TakeNext('NSQ-U2'));
        Observer.Observe('next:LATE1', Probe.TakeNext('NSQ-LATE1'));
        Observer.Observe('next:LATE2', Probe.TakeNext('NSQ-LATE2'));
        Observer.Expect('next:O1', '4');
        Observer.Expect('next:O2', '3');
        Observer.Expect('next:O3', '3');
        Observer.Expect('next:O4', '2');
        Observer.Expect('next:O5', '2');
        Observer.Expect('next:O6', '2');
        Observer.Expect('next:O7', '2');
        Observer.Expect('next:N1', '1');
        Observer.Expect('next:N2', '1');
        Observer.Expect('next:N3', '1');
        Observer.Expect('next:M1C', '1');
        Observer.Expect('next:M1A', '3');
        Observer.Expect('next:M1B', '4');
        Observer.Expect('next:M2C', '1');
        Observer.Expect('next:M2B', '3');
        Observer.Expect('next:M2A', '2');
        Observer.Expect('next:X1', '1000001');
        Observer.Expect('next:X2', '502');
        Observer.Expect('next:X3', 'missing');
        Observer.Expect('next:Y1', '3');
        Observer.Expect('next:Y2', '3');
        Observer.Expect('next:U1', '1');
        Observer.Expect('next:U2', '2');
        Observer.Expect('next:LATE1', '1');
        Observer.Expect('next:LATE2', '1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

#if BC28PLUS
// Reader X (C): the Disabled cells' sequences, from BC 28 on (27.5 runs a Disabled codeunit under codeunit isolation)
codeunit 98153 "NSQ Reader X"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_ReadX()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsq');
        Observer.Observe('cur:X1', Probe.State('NSQ-X1'));
        Observer.Observe('cur:X2', Probe.State('NSQ-X2'));
        Observer.Observe('cur:X3', Probe.State('NSQ-X3'));
        Observer.Observe('next:X1', Probe.TakeNext('NSQ-X1'));
        Observer.Observe('next:X2', Probe.TakeNext('NSQ-X2'));
        Observer.Observe('next:X3', Probe.TakeNext('NSQ-X3'));
        Observer.Expect('cur:X1', 'exists/1000000');
        Observer.Expect('cur:X2', 'exists/501');
        Observer.Expect('cur:X3', 'missing');
        Observer.Expect('next:X1', '1000001');
        Observer.Expect('next:X2', '502');
        Observer.Expect('next:X3', 'missing');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}
#endif
