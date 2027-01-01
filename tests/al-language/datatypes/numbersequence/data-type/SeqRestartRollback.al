// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects below (ids 61851-61853 and 61855-61888, prefix "LT SRB")
// Probe (al-runner issue 10496): a NumberSequence that a test Restarts or Deletes, with or without a Next, then a rollback inside the
//   run, then a read (Exists, Current, Next) in the same test, in a later test of the codeunit and in a later test codeunit.
// Harness: one codeunit per cell, R1-R18 (Restart with seed 1000000) and D1-D14 (Delete, or Delete and Insert(500, 1) in D3, D4, D11,
//   D13). OnRun makes the cell's sequence (seed 1, step 1) and commits. A_Seed writes a row and commits (the reporter's A). B_Act does
//   the step and the rollback and logs what it reads. C_LaterTestCurrent reads Current. D_Report takes a Next and asserts every logged
//   value (the codeunit is one instance for all its tests). Every test has a handler, so the Linux legs run the codeunit under
//   "Test Runner - Isol. Codeunit" (130450), see RqIsolationModes.al. A cell is: the step, a Next before it (R12, D9) or after it
//   (R1, R3, R5-R7, R9-R11, R16-R18, D3, D11), a Record insert between the step and the rollback ("write"), and the rollback:
//   asserterror (most), two asserterrors (R11), Commit() then asserterror (R5), a failing Codeunit.Run after the step (R6, R17, D5, D14),
//   the step inside the failing run (R7, R8, D6), an asserterror first and the step after it in a test that passes (R9, D8), no rollback
//   (R10, R18, D7). R13, R14, D10 use CompanyWide false, the others true. R15, R16, D12, D13 take a Next in the same test after the rollback.
//   61887 reads every cell sequence in a later test codeunit. Sample Exact (61888) is the reporter's codeunit as it came, without a
//   handler (on BC 28 and later the Linux legs send it through the hub; D_Report is ours).
// Measured on BC 27.5, 28.5 and 29.0, the same values on all three. "undone" = the sequence is as it was before the step (Restart: Current 1,
//   Delete: exists again at 1); "kept" = the Restart or Delete stands.
//   - A Record write between the step and an asserterror undoes the step, for Restart (R1, R2, R13), Delete (D1, D12), Delete and Insert
//     (D3, D4, D13), CompanyWide true and false (R13, D10), with and without a Next after the step. The Next after an undone Restart is
//     undone with it (the next Next returns 1). A Next taken BEFORE the step stays taken (R12, D9: the next Next returns 2), and a Next
//     taken after the rollback stays (R15, D12: the same-test Next returns 1, the later one 2).
//   - With no Record write between the step and the asserterror the step is kept: Restart (R3, R4, R11 with two asserterrors, R14
//     CompanyWide false), Delete (D2) and Delete and Insert (D11); a Next taken after a kept Restart is kept (the next Next returns
//     1000001, R3). The same-test read after the rollback sees the same state as the later test (R16).
//   - Commit() after the write keeps the step through the asserterror (R5).
//   - A failing Codeunit.Run after the step: with no write the step is kept and Run returns No (R17, D14); with a write the Run call
//     itself raises "An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance."
//     (R6, D5; B_Act uses asserterror around it) and the step is undone. The step inside the failing run: undone after a write in the run
//     (R7, D6), kept without one (R8).
//   - A step after an asserterror in a test that passes is kept for the later test (R9, D8); a step with no rollback is kept (R10, R18, D7).
//   - A later test codeunit sees none of it: every cell sequence is at Current 1 and the next Next returns 1, the kept Restarts, the
//     kept Deletes and the Next numbers taken included (61887).
//   - The reporter's sample (Sample Exact): the later read after the rollback is Current 1, and Next returns 1.
// Not asserted, because a failing test cannot be a green corpus test: a test that fails after the step (the first observation run of R6 and
//   D5 failed in B_Act with the text above): the later tests read the sequence undone (Current 1, exists again at 1).
codeunit 61853 "LT SRB Probe"
{
    procedure State(Name: Text; Cw: Boolean): Text
    begin
        if NumberSequence.Exists(Name, Cw) then
            exit('exists/' + Format(NumberSequence.Current(Name, Cw)));
        exit('missing');
    end;

    procedure TakeNext(Name: Text; Cw: Boolean): Text
    begin
        if NumberSequence.Exists(Name, Cw) then
            exit(Format(NumberSequence.Next(Name, Cw)));
        exit('missing');
    end;

    procedure Fresh(Name: Text; Cw: Boolean)
    begin
        if NumberSequence.Exists(Name, Cw) then
            NumberSequence.Delete(Name, Cw);
        NumberSequence.Insert(Name, 1, 1, Cw);
    end;

    procedure Seed()
    var
        Row: Record "LT SRB Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(false);
        Commit();
    end;

    procedure WriteRow()
    var
        Row: Record "LT SRB Row";
    begin
        Row.Id := 2;
        Row.Insert(false);
    end;

    procedure Step(Name: Text; Cw: Boolean; Op: Text)
    begin
        case Op of
            'R':
                NumberSequence.Restart(Name, 1000000, Cw);
            'D':
                NumberSequence.Delete(Name, Cw);
            'DI':
                begin
                    NumberSequence.Delete(Name, Cw);
                    NumberSequence.Insert(Name, 500, 1, Cw);
                end;
        end;
    end;
}

// local object: the probe's own table; a test writes a row of it between the sequence step and the rollback
table 61852 "LT SRB Row"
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

// local object: the failing run the cells call through Codeunit.Run; it does the step inside the run when asked, then raises
codeunit 61851 "LT SRB Run"
{
    var
        Probe: Codeunit "LT SRB Probe";
        SeqName: Text;
        SeqCw: Boolean;
        SeqOp: Text;
        SeqNext: Boolean;
        SeqWrite: Boolean;
        Taken: BigInteger;

    procedure SetUp(Name: Text; Cw: Boolean; Op: Text; DoNext: Boolean; DoWrite: Boolean)
    begin
        SeqName := Name;
        SeqCw := Cw;
        SeqOp := Op;
        SeqNext := DoNext;
        SeqWrite := DoWrite;
    end;

    trigger OnRun()
    begin
        Probe.Step(SeqName, SeqCw, SeqOp);
        if SeqNext then
            Taken := NumberSequence.Next(SeqName, SeqCw);
        if SeqWrite then
            Probe.WriteRow();
        Error('probe run failed');
    end;
}


// R1: Restart(seed 1000000), Next after, Record write, asserterror, CompanyWide true
codeunit 61855 "LT SRB R1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R1', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R1', true));
        Probe.Step('LTSRB-R1', true, 'R');
        Log('after_step', Probe.State('LTSRB-R1', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R1', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R1', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R1', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R1', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R1', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// R2: Restart(seed 1000000), Record write, asserterror, CompanyWide true
codeunit 61856 "LT SRB R2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R2', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R2', true));
        Probe.Step('LTSRB-R2', true, 'R');
        Log('after_step', Probe.State('LTSRB-R2', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R2', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R2', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R2', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R2', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// R3: Restart(seed 1000000), Next after, asserterror, CompanyWide true
codeunit 61857 "LT SRB R3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R3', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R3', true));
        Probe.Step('LTSRB-R3', true, 'R');
        Log('after_step', Probe.State('LTSRB-R3', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R3', true));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R3', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R3', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R3', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R3', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// R4: Restart(seed 1000000), asserterror, CompanyWide true
codeunit 61858 "LT SRB R4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R4', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R4', true));
        Probe.Step('LTSRB-R4', true, 'R');
        Log('after_step', Probe.State('LTSRB-R4', true));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R4', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R4', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R4', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R4', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000000');
        Observer.Expect('later_test_current_after_next', 'exists/1000000');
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

// R5: Restart(seed 1000000), Next after, Record write, Commit then asserterror, CompanyWide true
codeunit 61859 "LT SRB R5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R5', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R5', true));
        Probe.Step('LTSRB-R5', true, 'R');
        Log('after_step', Probe.State('LTSRB-R5', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R5', true));
        Probe.WriteRow();
        Commit();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R5', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R5', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R5', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R5', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// R6: Restart(seed 1000000), Next after, Record write, failing Codeunit.Run after, CompanyWide true
codeunit 61860 "LT SRB R6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R6', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R6', true));
        Probe.Step('LTSRB-R6', true, 'R');
        Log('after_step', Probe.State('LTSRB-R6', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R6', true));
        Probe.WriteRow();
        RunCu.SetUp('LTSRB-R6', true, '', false, false);
        asserterror Ran := RunCu.Run();
        Log('run_error', GetLastErrorText());
        Log('after_rollback', Probe.State('LTSRB-R6', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R6', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R6', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R6', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('run_error', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// R7: Restart(seed 1000000), Next after, Record write, op inside a failing Codeunit.Run, CompanyWide true
codeunit 61861 "LT SRB R7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R7', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R7', true));
        RunCu.SetUp('LTSRB-R7', true, 'R', true, true);
        Log('run_result', Format(RunCu.Run()));
        Log('after_rollback', Probe.State('LTSRB-R7', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R7', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R7', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R7', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('run_result', 'No');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// R8: Restart(seed 1000000), op inside a failing Codeunit.Run, CompanyWide true
codeunit 61862 "LT SRB R8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R8', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R8', true));
        RunCu.SetUp('LTSRB-R8', true, 'R', false, false);
        Log('run_result', Format(RunCu.Run()));
        Log('after_rollback', Probe.State('LTSRB-R8', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R8', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R8', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R8', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('run_result', 'No');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000000');
        Observer.Expect('later_test_current_after_next', 'exists/1000000');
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

// R9: Restart(seed 1000000), Next after, Record write, asserterror first, op after, test passes, CompanyWide true
codeunit 61863 "LT SRB R9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R9', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R9', true));
        asserterror Error('probe');
        Log('after_first_rollback', Probe.State('LTSRB-R9', true));
        Probe.Step('LTSRB-R9', true, 'R');
        Log('after_step', Probe.State('LTSRB-R9', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R9', true));
        Probe.WriteRow();
        Log('after_all', Probe.State('LTSRB-R9', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R9', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R9', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R9', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_first_rollback', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_all', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// R10: Restart(seed 1000000), Next after, Record write, no rollback (control), CompanyWide true
codeunit 61864 "LT SRB R10"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R10', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R10', true));
        Probe.Step('LTSRB-R10', true, 'R');
        Log('after_step', Probe.State('LTSRB-R10', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R10', true));
        Probe.WriteRow();
        Log('after_all', Probe.State('LTSRB-R10', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R10', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R10', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R10', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_all', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// R11: Restart(seed 1000000), Next after, two asserterrors, CompanyWide true
codeunit 61865 "LT SRB R11"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R11', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R11', true));
        Probe.Step('LTSRB-R11', true, 'R');
        Log('after_step', Probe.State('LTSRB-R11', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R11', true));
        asserterror Error('probe');
        Log('after_first_rollback', Probe.State('LTSRB-R11', true));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R11', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R11', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R11', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R11', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_first_rollback', 'exists/1000000');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// R12: Next before, Restart(seed 1000000), Record write, asserterror, CompanyWide true
codeunit 61866 "LT SRB R12"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R12', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R12', true));
        Log('next_before', Probe.TakeNext('LTSRB-R12', true));
        Probe.Step('LTSRB-R12', true, 'R');
        Log('after_step', Probe.State('LTSRB-R12', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R12', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R12', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R12', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R12', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('next_before', '1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '2');
        Observer.Expect('later_test_current_after_next', 'exists/2');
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

// R13: Restart(seed 1000000), Next after, Record write, asserterror, CompanyWide false
codeunit 61867 "LT SRB R13"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R13', false);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R13', false));
        Probe.Step('LTSRB-R13', false, 'R');
        Log('after_step', Probe.State('LTSRB-R13', false));
        Log('next_after_step', Probe.TakeNext('LTSRB-R13', false));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R13', false));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R13', false));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R13', false));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R13', false));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// R14: Restart(seed 1000000), asserterror, CompanyWide false
codeunit 61868 "LT SRB R14"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R14', false);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R14', false));
        Probe.Step('LTSRB-R14', false, 'R');
        Log('after_step', Probe.State('LTSRB-R14', false));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R14', false));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R14', false));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R14', false));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R14', false));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000000');
        Observer.Expect('later_test_current_after_next', 'exists/1000000');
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

// R15: Restart(seed 1000000), Record write, asserterror, CompanyWide true, Next in the same test
codeunit 61869 "LT SRB R15"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R15', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R15', true));
        Probe.Step('LTSRB-R15', true, 'R');
        Log('after_step', Probe.State('LTSRB-R15', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R15', true));
        Log('same_test_next', Probe.TakeNext('LTSRB-R15', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R15', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R15', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R15', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('same_test_next', '1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '2');
        Observer.Expect('later_test_current_after_next', 'exists/2');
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

// R16: Restart(seed 1000000), Next after, asserterror, CompanyWide true, Next in the same test
codeunit 61870 "LT SRB R16"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R16', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R16', true));
        Probe.Step('LTSRB-R16', true, 'R');
        Log('after_step', Probe.State('LTSRB-R16', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R16', true));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-R16', true));
        Log('same_test_next', Probe.TakeNext('LTSRB-R16', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R16', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R16', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R16', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('same_test_next', '1000001');
        Observer.Expect('later_test_current', 'exists/1000001');
        Observer.Expect('later_test_next', '1000002');
        Observer.Expect('later_test_current_after_next', 'exists/1000002');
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

// R17: Restart(seed 1000000), Next after, failing Codeunit.Run after, CompanyWide true
codeunit 61871 "LT SRB R17"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R17', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R17', true));
        Probe.Step('LTSRB-R17', true, 'R');
        Log('after_step', Probe.State('LTSRB-R17', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R17', true));
        RunCu.SetUp('LTSRB-R17', true, '', false, false);
        Log('run_result', Format(RunCu.Run()));
        Log('after_rollback', Probe.State('LTSRB-R17', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R17', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R17', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R17', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('run_result', 'No');
        Observer.Expect('after_rollback', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// R18: Restart(seed 1000000), Next after, no rollback (control), CompanyWide true
codeunit 61872 "LT SRB R18"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-R18', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-R18', true));
        Probe.Step('LTSRB-R18', true, 'R');
        Log('after_step', Probe.State('LTSRB-R18', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-R18', true));
        Log('after_all', Probe.State('LTSRB-R18', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-R18', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-R18', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-R18', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/1000000');
        Observer.Expect('next_after_step', '1000000');
        Observer.Expect('after_all', 'exists/1000000');
        Observer.Expect('later_test_current', 'exists/1000000');
        Observer.Expect('later_test_next', '1000001');
        Observer.Expect('later_test_current_after_next', 'exists/1000001');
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

// D1: Delete, Record write, asserterror, CompanyWide true
codeunit 61873 "LT SRB D1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D1', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D1', true));
        Probe.Step('LTSRB-D1', true, 'D');
        Log('after_step', Probe.State('LTSRB-D1', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D1', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D1', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D1', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D1', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// D2: Delete, asserterror, CompanyWide true
codeunit 61874 "LT SRB D2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D2', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D2', true));
        Probe.Step('LTSRB-D2', true, 'D');
        Log('after_step', Probe.State('LTSRB-D2', true));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D2', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D2', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D2', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D2', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_rollback', 'missing');
        Observer.Expect('later_test_current', 'missing');
        Observer.Expect('later_test_next', 'missing');
        Observer.Expect('later_test_current_after_next', 'missing');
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

// D3: Delete then Insert(500, 1), Next after, Record write, asserterror, CompanyWide true
codeunit 61875 "LT SRB D3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D3', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D3', true));
        Probe.Step('LTSRB-D3', true, 'DI');
        Log('after_step', Probe.State('LTSRB-D3', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-D3', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D3', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D3', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D3', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D3', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/500');
        Observer.Expect('next_after_step', '500');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// D4: Delete then Insert(500, 1), Record write, asserterror, CompanyWide true
codeunit 61876 "LT SRB D4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D4', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D4', true));
        Probe.Step('LTSRB-D4', true, 'DI');
        Log('after_step', Probe.State('LTSRB-D4', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D4', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D4', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D4', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D4', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/500');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// D5: Delete, Record write, failing Codeunit.Run after, CompanyWide true
codeunit 61877 "LT SRB D5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D5', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D5', true));
        Probe.Step('LTSRB-D5', true, 'D');
        Log('after_step', Probe.State('LTSRB-D5', true));
        Probe.WriteRow();
        RunCu.SetUp('LTSRB-D5', true, '', false, false);
        asserterror Ran := RunCu.Run();
        Log('run_error', GetLastErrorText());
        Log('after_rollback', Probe.State('LTSRB-D5', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D5', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D5', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D5', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('run_error', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// D6: Delete, Record write, op inside a failing Codeunit.Run, CompanyWide true
codeunit 61878 "LT SRB D6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D6', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D6', true));
        RunCu.SetUp('LTSRB-D6', true, 'D', false, true);
        Log('run_result', Format(RunCu.Run()));
        Log('after_rollback', Probe.State('LTSRB-D6', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D6', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D6', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D6', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('run_result', 'No');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// D7: Delete, Record write, no rollback (control), CompanyWide true
codeunit 61879 "LT SRB D7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D7', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D7', true));
        Probe.Step('LTSRB-D7', true, 'D');
        Log('after_step', Probe.State('LTSRB-D7', true));
        Probe.WriteRow();
        Log('after_all', Probe.State('LTSRB-D7', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D7', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D7', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D7', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_all', 'missing');
        Observer.Expect('later_test_current', 'missing');
        Observer.Expect('later_test_next', 'missing');
        Observer.Expect('later_test_current_after_next', 'missing');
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

// D8: Delete, Record write, asserterror first, op after, test passes, CompanyWide true
codeunit 61880 "LT SRB D8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D8', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D8', true));
        asserterror Error('probe');
        Log('after_first_rollback', Probe.State('LTSRB-D8', true));
        Probe.Step('LTSRB-D8', true, 'D');
        Log('after_step', Probe.State('LTSRB-D8', true));
        Probe.WriteRow();
        Log('after_all', Probe.State('LTSRB-D8', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D8', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D8', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D8', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_first_rollback', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_all', 'missing');
        Observer.Expect('later_test_current', 'missing');
        Observer.Expect('later_test_next', 'missing');
        Observer.Expect('later_test_current_after_next', 'missing');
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

// D9: Next before, Delete, Record write, asserterror, CompanyWide true
codeunit 61881 "LT SRB D9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D9', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D9', true));
        Log('next_before', Probe.TakeNext('LTSRB-D9', true));
        Probe.Step('LTSRB-D9', true, 'D');
        Log('after_step', Probe.State('LTSRB-D9', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D9', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D9', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D9', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D9', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('next_before', '1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '2');
        Observer.Expect('later_test_current_after_next', 'exists/2');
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

// D10: Delete, Record write, asserterror, CompanyWide false
codeunit 61882 "LT SRB D10"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D10', false);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D10', false));
        Probe.Step('LTSRB-D10', false, 'D');
        Log('after_step', Probe.State('LTSRB-D10', false));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D10', false));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D10', false));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D10', false));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D10', false));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '1');
        Observer.Expect('later_test_current_after_next', 'exists/1');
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

// D11: Delete then Insert(500, 1), Next after, asserterror, CompanyWide true
codeunit 61883 "LT SRB D11"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D11', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D11', true));
        Probe.Step('LTSRB-D11', true, 'DI');
        Log('after_step', Probe.State('LTSRB-D11', true));
        Log('next_after_step', Probe.TakeNext('LTSRB-D11', true));
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D11', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D11', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D11', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D11', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/500');
        Observer.Expect('next_after_step', '500');
        Observer.Expect('after_rollback', 'exists/500');
        Observer.Expect('later_test_current', 'exists/500');
        Observer.Expect('later_test_next', '501');
        Observer.Expect('later_test_current_after_next', 'exists/501');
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

// D12: Delete, Record write, asserterror, CompanyWide true, Next in the same test
codeunit 61884 "LT SRB D12"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D12', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D12', true));
        Probe.Step('LTSRB-D12', true, 'D');
        Log('after_step', Probe.State('LTSRB-D12', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D12', true));
        Log('same_test_next', Probe.TakeNext('LTSRB-D12', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D12', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D12', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D12', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('same_test_next', '1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '2');
        Observer.Expect('later_test_current_after_next', 'exists/2');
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

// D13: Delete then Insert(500, 1), Record write, asserterror, CompanyWide true, Next in the same test
codeunit 61885 "LT SRB D13"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D13', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D13', true));
        Probe.Step('LTSRB-D13', true, 'DI');
        Log('after_step', Probe.State('LTSRB-D13', true));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after_rollback', Probe.State('LTSRB-D13', true));
        Log('same_test_next', Probe.TakeNext('LTSRB-D13', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D13', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D13', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D13', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'exists/500');
        Observer.Expect('after_rollback', 'exists/1');
        Observer.Expect('same_test_next', '1');
        Observer.Expect('later_test_current', 'exists/1');
        Observer.Expect('later_test_next', '2');
        Observer.Expect('later_test_current_after_next', 'exists/2');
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

// D14: Delete, failing Codeunit.Run after, CompanyWide true
codeunit 61886 "LT SRB D14"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('LTSRB-D14', true);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('srb');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    var
        RunCu: Codeunit "LT SRB Run";
        Ran: Boolean;
    begin
        Message('srb');
        Log('start', Probe.State('LTSRB-D14', true));
        Probe.Step('LTSRB-D14', true, 'D');
        Log('after_step', Probe.State('LTSRB-D14', true));
        RunCu.SetUp('LTSRB-D14', true, '', false, false);
        Log('run_result', Format(RunCu.Run()));
        Log('after_rollback', Probe.State('LTSRB-D14', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_LaterTestCurrent()
    begin
        Message('srb');
        Log('later_test_current', Probe.State('LTSRB-D14', true));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('srb');
        Log('later_test_next', Probe.TakeNext('LTSRB-D14', true));
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later_test_current_after_next', Probe.State('LTSRB-D14', true));
        Observer.Expect('start', 'exists/1');
        Observer.Expect('after_step', 'missing');
        Observer.Expect('run_result', 'No');
        Observer.Expect('after_rollback', 'missing');
        Observer.Expect('later_test_current', 'missing');
        Observer.Expect('later_test_next', 'missing');
        Observer.Expect('later_test_current_after_next', 'missing');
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

// Reader: the codeunit after every cell; what a LATER test codeunit sees of each cell sequence (the end-of-codeunit rollback of 130450)
codeunit 61887 "LT SRB Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT SRB Probe";

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_LaterCodeunitCurrent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('srb');
        Observer.Observe('R1', Probe.State('LTSRB-R1', true));
        Observer.Observe('R2', Probe.State('LTSRB-R2', true));
        Observer.Observe('R3', Probe.State('LTSRB-R3', true));
        Observer.Observe('R4', Probe.State('LTSRB-R4', true));
        Observer.Observe('R5', Probe.State('LTSRB-R5', true));
        Observer.Observe('R6', Probe.State('LTSRB-R6', true));
        Observer.Observe('R7', Probe.State('LTSRB-R7', true));
        Observer.Observe('R8', Probe.State('LTSRB-R8', true));
        Observer.Observe('R9', Probe.State('LTSRB-R9', true));
        Observer.Observe('R10', Probe.State('LTSRB-R10', true));
        Observer.Observe('R11', Probe.State('LTSRB-R11', true));
        Observer.Observe('R12', Probe.State('LTSRB-R12', true));
        Observer.Observe('R13', Probe.State('LTSRB-R13', false));
        Observer.Observe('R14', Probe.State('LTSRB-R14', false));
        Observer.Observe('R15', Probe.State('LTSRB-R15', true));
        Observer.Observe('R16', Probe.State('LTSRB-R16', true));
        Observer.Observe('R17', Probe.State('LTSRB-R17', true));
        Observer.Observe('R18', Probe.State('LTSRB-R18', true));
        Observer.Observe('D1', Probe.State('LTSRB-D1', true));
        Observer.Observe('D2', Probe.State('LTSRB-D2', true));
        Observer.Observe('D3', Probe.State('LTSRB-D3', true));
        Observer.Observe('D4', Probe.State('LTSRB-D4', true));
        Observer.Observe('D5', Probe.State('LTSRB-D5', true));
        Observer.Observe('D6', Probe.State('LTSRB-D6', true));
        Observer.Observe('D7', Probe.State('LTSRB-D7', true));
        Observer.Observe('D8', Probe.State('LTSRB-D8', true));
        Observer.Observe('D9', Probe.State('LTSRB-D9', true));
        Observer.Observe('D10', Probe.State('LTSRB-D10', false));
        Observer.Observe('D11', Probe.State('LTSRB-D11', true));
        Observer.Observe('D12', Probe.State('LTSRB-D12', true));
        Observer.Observe('D13', Probe.State('LTSRB-D13', true));
        Observer.Observe('D14', Probe.State('LTSRB-D14', true));
        Observer.Expect('R1', 'exists/1');
        Observer.Expect('R2', 'exists/1');
        Observer.Expect('R3', 'exists/1');
        Observer.Expect('R4', 'exists/1');
        Observer.Expect('R5', 'exists/1');
        Observer.Expect('R6', 'exists/1');
        Observer.Expect('R7', 'exists/1');
        Observer.Expect('R8', 'exists/1');
        Observer.Expect('R9', 'exists/1');
        Observer.Expect('R10', 'exists/1');
        Observer.Expect('R11', 'exists/1');
        Observer.Expect('R12', 'exists/1');
        Observer.Expect('R13', 'exists/1');
        Observer.Expect('R14', 'exists/1');
        Observer.Expect('R15', 'exists/1');
        Observer.Expect('R16', 'exists/1');
        Observer.Expect('R17', 'exists/1');
        Observer.Expect('R18', 'exists/1');
        Observer.Expect('D1', 'exists/1');
        Observer.Expect('D2', 'exists/1');
        Observer.Expect('D3', 'exists/1');
        Observer.Expect('D4', 'exists/1');
        Observer.Expect('D5', 'exists/1');
        Observer.Expect('D6', 'exists/1');
        Observer.Expect('D7', 'exists/1');
        Observer.Expect('D8', 'exists/1');
        Observer.Expect('D9', 'exists/1');
        Observer.Expect('D10', 'exists/1');
        Observer.Expect('D11', 'exists/1');
        Observer.Expect('D12', 'exists/1');
        Observer.Expect('D13', 'exists/1');
        Observer.Expect('D14', 'exists/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_LaterCodeunitNext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('srb');
        Observer.Observe('R1', Probe.TakeNext('LTSRB-R1', true));
        Observer.Observe('R2', Probe.TakeNext('LTSRB-R2', true));
        Observer.Observe('R3', Probe.TakeNext('LTSRB-R3', true));
        Observer.Observe('R4', Probe.TakeNext('LTSRB-R4', true));
        Observer.Observe('R5', Probe.TakeNext('LTSRB-R5', true));
        Observer.Observe('R6', Probe.TakeNext('LTSRB-R6', true));
        Observer.Observe('R7', Probe.TakeNext('LTSRB-R7', true));
        Observer.Observe('R8', Probe.TakeNext('LTSRB-R8', true));
        Observer.Observe('R9', Probe.TakeNext('LTSRB-R9', true));
        Observer.Observe('R10', Probe.TakeNext('LTSRB-R10', true));
        Observer.Observe('R11', Probe.TakeNext('LTSRB-R11', true));
        Observer.Observe('R12', Probe.TakeNext('LTSRB-R12', true));
        Observer.Observe('R13', Probe.TakeNext('LTSRB-R13', false));
        Observer.Observe('R14', Probe.TakeNext('LTSRB-R14', false));
        Observer.Observe('R15', Probe.TakeNext('LTSRB-R15', true));
        Observer.Observe('R16', Probe.TakeNext('LTSRB-R16', true));
        Observer.Observe('R17', Probe.TakeNext('LTSRB-R17', true));
        Observer.Observe('R18', Probe.TakeNext('LTSRB-R18', true));
        Observer.Observe('D1', Probe.TakeNext('LTSRB-D1', true));
        Observer.Observe('D2', Probe.TakeNext('LTSRB-D2', true));
        Observer.Observe('D3', Probe.TakeNext('LTSRB-D3', true));
        Observer.Observe('D4', Probe.TakeNext('LTSRB-D4', true));
        Observer.Observe('D5', Probe.TakeNext('LTSRB-D5', true));
        Observer.Observe('D6', Probe.TakeNext('LTSRB-D6', true));
        Observer.Observe('D7', Probe.TakeNext('LTSRB-D7', true));
        Observer.Observe('D8', Probe.TakeNext('LTSRB-D8', true));
        Observer.Observe('D9', Probe.TakeNext('LTSRB-D9', true));
        Observer.Observe('D10', Probe.TakeNext('LTSRB-D10', false));
        Observer.Observe('D11', Probe.TakeNext('LTSRB-D11', true));
        Observer.Observe('D12', Probe.TakeNext('LTSRB-D12', true));
        Observer.Observe('D13', Probe.TakeNext('LTSRB-D13', true));
        Observer.Observe('D14', Probe.TakeNext('LTSRB-D14', true));
        Observer.Expect('R1', '1');
        Observer.Expect('R2', '1');
        Observer.Expect('R3', '1');
        Observer.Expect('R4', '1');
        Observer.Expect('R5', '1');
        Observer.Expect('R6', '1');
        Observer.Expect('R7', '1');
        Observer.Expect('R8', '1');
        Observer.Expect('R9', '1');
        Observer.Expect('R10', '1');
        Observer.Expect('R11', '1');
        Observer.Expect('R12', '1');
        Observer.Expect('R13', '1');
        Observer.Expect('R14', '1');
        Observer.Expect('R15', '1');
        Observer.Expect('R16', '1');
        Observer.Expect('R17', '1');
        Observer.Expect('R18', '1');
        Observer.Expect('D1', '1');
        Observer.Expect('D2', '1');
        Observer.Expect('D3', '1');
        Observer.Expect('D4', '1');
        Observer.Expect('D5', '1');
        Observer.Expect('D6', '1');
        Observer.Expect('D7', '1');
        Observer.Expect('D8', '1');
        Observer.Expect('D9', '1');
        Observer.Expect('D10', '1');
        Observer.Expect('D11', '1');
        Observer.Expect('D12', '1');
        Observer.Expect('D13', '1');
        Observer.Expect('D14', '1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// Sample: the reporter's codeunit as it came (al-runner issue 10496), only the ids and names are ours. No handler function: on BC 28 and later the Linux legs
// send it through the service tier's TestRunnerHub, on BC 27 through 130450. Its C test raises when Current is not 1. D_Report is ours.
table 61853 "LT SRB Sample Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 61888 "LT SRB Sample Exact"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        _SequenceName: Text;

    trigger OnRun()
    begin
        _SequenceName := 'PLATOPROBE' + DelChr(Format(CreateGuid()), '=', '{}-');
        NumberSequence.Insert(_SequenceName, 1, 1, true);
        Commit();
    end;

    [Test]
    procedure A_SeedCommittedRecord()
    var
        PLATOSeqProbe: Record "LT SRB Sample Row";
    begin
        PLATOSeqProbe.Id := 1;
        PLATOSeqProbe.Insert(false);
        Commit();

        if not PLATOSeqProbe.Get(1) then
            Error('The seed record is missing.');
    end;

    [Test]
    procedure B_RestartSequenceAndRollBack()
    var
        PLATOSeqProbe: Record "LT SRB Sample Row";
        SequenceValue: BigInteger;
    begin
        NumberSequence.Restart(_SequenceName, 1000000, true);
        SequenceValue := NumberSequence.Next(_SequenceName, true);

        if SequenceValue <> 1000000 then
            Error('The restarted sequence returned an unexpected value.');

        PLATOSeqProbe.Id := 2;
        PLATOSeqProbe.Insert(false);

        asserterror Error('Expected probe error');
        if GetLastErrorText() <> 'Expected probe error' then
            Error('Unexpected error: %1', GetLastErrorText());
    end;

    [Test]
    procedure C_ReadSequenceAfterRollback()
    var
        SequenceValue: BigInteger;
    begin
        SequenceValue := NumberSequence.Current(_SequenceName, true);

        if SequenceValue <> 1 then
            Error('Expected current sequence value 1; actual: %1', SequenceValue);
    end;

    [Test]
    procedure D_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        if NumberSequence.Exists(_SequenceName, true) then begin
            Observer.Observe('current', Format(NumberSequence.Current(_SequenceName, true)));
            Observer.Observe('next', Format(NumberSequence.Next(_SequenceName, true)));
        end else
            Observer.Observe('current', 'missing');
        Observer.Expect('current', '1');
        Observer.Expect('next', '1');
        Observer.Verify();
    end;
}
