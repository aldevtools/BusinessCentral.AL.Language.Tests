// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: NSQ Probe (96350), NSQ Row (96351), Probe Observer (69160)
// Probe (AL Runner PR 11089, review round 4): a Restart or a Delete, then an asserterror, of a sequence that a test METHOD of a
//   codeunit with RequiredTestIsolation = Disabled inserted and committed. SeqLaterCodeunitCodeunit.al measures the same steps on
//   sequences made otherwise; SeqDisabledNextCodeunit.al measures reads of a test-made sequence without a step.
// Cells: sequences NSQD-D* are made by a test method ("NSQD W Test"), the control sequences NSQD-O* by an OnRun ("NSQD W OnRun").
//   In each cell codeunit A_Seed writes a row and commits, B_Act does the step, then a literal asserterror, and reads in the same
//   test; C_Report reads in the next test, "NSQD Reader" in a later codeunit (Current, Next, Current).
//   RN Restart, no access in between.  RW Restart, a Record write in between.  DN Delete, no access.  DW Delete, a write.
// Harness: a handler on the cell and reader tests, so they run through 130450. The D cells need a test-body insert to outlive
//   its codeunit, so they are left out below BC 28 (the runner there takes no account of RequiredTestIsolation).
// Measured (BC on Linux 28.5, standalone app, seed 100 and Restart(500)): D and O read the same in all four cells. Same test:
//   RN the restarted value, RW the seed, DN missing, DW the seed. Later codeunit: the seed in all four, and the first Next
//   returns it.
// BC versions: 27.5 (O cells), 28.5, 29.0

#if BC28PLUS
codeunit 64240 "NSQD W Test"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    [Test]
    procedure A_Make()
    begin
        Probe.Fresh('NSQD-DRN');
        Probe.Fresh('NSQD-DRW');
        Probe.Fresh('NSQD-DDN');
        Probe.Fresh('NSQD-DDW');
        Commit();
    end;
}
#endif

codeunit 64241 "NSQD W OnRun"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    trigger OnRun()
    begin
        Probe.Fresh('NSQD-ORN');
        Probe.Fresh('NSQD-ORW');
        Probe.Fresh('NSQD-ODN');
        Probe.Fresh('NSQD-ODW');
        Commit();
    end;

    [Test]
    procedure A_Make()
    begin
    end;
}

#if BC28PLUS
// DRN: Restart, no access in between, asserterror
codeunit 64242 "NSQD DRN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-DRN', 'R');
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-DRN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:DRN', SameTest);
        Observer.Observe('later_test:DRN', Probe.State('NSQD-DRN'));
        Observer.Expect('same_test:DRN', 'exists/1000000');
        Observer.Expect('later_test:DRN', 'exists/1000000');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// DRW: Restart, a Record write in between, asserterror
codeunit 64243 "NSQD DRW"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-DRW', 'R');
        Probe.WriteRow();
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-DRW');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:DRW', SameTest);
        Observer.Observe('later_test:DRW', Probe.State('NSQD-DRW'));
        Observer.Expect('same_test:DRW', 'exists/1');
        Observer.Expect('later_test:DRW', 'exists/1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// DDN: Delete, no access in between, asserterror
codeunit 64244 "NSQD DDN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-DDN', 'D');
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-DDN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:DDN', SameTest);
        Observer.Observe('later_test:DDN', Probe.State('NSQD-DDN'));
        Observer.Expect('same_test:DDN', 'missing');
        Observer.Expect('later_test:DDN', 'missing');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// DDW: Delete, a Record write in between, asserterror
codeunit 64245 "NSQD DDW"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-DDW', 'D');
        Probe.WriteRow();
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-DDW');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:DDW', SameTest);
        Observer.Observe('later_test:DDW', Probe.State('NSQD-DDW'));
        Observer.Expect('same_test:DDW', 'exists/1');
        Observer.Expect('later_test:DDW', 'exists/1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}
#endif

// ORN: Restart, no access in between, asserterror
codeunit 64246 "NSQD ORN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-ORN', 'R');
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-ORN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:ORN', SameTest);
        Observer.Observe('later_test:ORN', Probe.State('NSQD-ORN'));
        Observer.Expect('same_test:ORN', 'exists/1000000');
        Observer.Expect('later_test:ORN', 'exists/1000000');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// ORW: Restart, a Record write in between, asserterror
codeunit 64247 "NSQD ORW"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-ORW', 'R');
        Probe.WriteRow();
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-ORW');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:ORW', SameTest);
        Observer.Observe('later_test:ORW', Probe.State('NSQD-ORW'));
        Observer.Expect('same_test:ORW', 'exists/1');
        Observer.Expect('later_test:ORW', 'exists/1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// ODN: Delete, no access in between, asserterror
codeunit 64248 "NSQD ODN"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-ODN', 'D');
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-ODN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:ODN', SameTest);
        Observer.Observe('later_test:ODN', Probe.State('NSQD-ODN'));
        Observer.Expect('same_test:ODN', 'missing');
        Observer.Expect('later_test:ODN', 'missing');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// ODW: Delete, a Record write in between, asserterror
codeunit 64249 "NSQD ODW"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        SameTest: Text;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqd');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqd');
        Probe.Step('NSQD-ODW', 'D');
        Probe.WriteRow();
        asserterror Error('probe');
        SameTest := Probe.State('NSQD-ODW');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqd');
        Observer.Observe('same_test:ODW', SameTest);
        Observer.Observe('later_test:ODW', Probe.State('NSQD-ODW'));
        Observer.Expect('same_test:ODW', 'exists/1');
        Observer.Expect('later_test:ODW', 'exists/1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

codeunit 64250 "NSQD Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

#if BC28PLUS
    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_DRN()
    begin
        Message('nsqd');
        Check('DRN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_DRW()
    begin
        Message('nsqd');
        Check('DRW');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_DDN()
    begin
        Message('nsqd');
        Check('DDN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_DDW()
    begin
        Message('nsqd');
        Check('DDW');
    end;
#endif

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_ORN()
    begin
        Message('nsqd');
        Check('ORN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_ORW()
    begin
        Message('nsqd');
        Check('ORW');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_ODN()
    begin
        Message('nsqd');
        Check('ODN');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Z_ODW()
    begin
        Message('nsqd');
        Check('ODW');
    end;

    local procedure Check(Cell: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('later_codeunit_current:' + Cell, Probe.State('NSQD-' + Cell));
        Observer.Observe('later_codeunit_next:' + Cell, Probe.TakeNext('NSQD-' + Cell));
        Observer.Observe('later_codeunit_current_after_next:' + Cell, Probe.State('NSQD-' + Cell));
        Observer.Expect('later_codeunit_current:' + Cell, 'exists/1');
        Observer.Expect('later_codeunit_next:' + Cell, '1');
        Observer.Expect('later_codeunit_current_after_next:' + Cell, 'exists/1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}
