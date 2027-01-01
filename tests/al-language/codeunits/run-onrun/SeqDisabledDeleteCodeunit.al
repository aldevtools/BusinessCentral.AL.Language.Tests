// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-delete-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); NSQ Probe (96350) and NSQ Row (96351) of the later-codeunit file beside this one;
//   own objects ids 96375-96379 and 96392-96393
// Probe: whether a NumberSequence.Delete stands after an asserterror in a codeunit under RequiredTestIsolation = Disabled, by what
//   the test's transaction did before the Delete. Cell "NSQ X3" has the Delete before any write, with an Exists after it. D1 has no
//   Next and no Exists, D2 a Next and no Exists, D3 a Record write BEFORE the Delete. "NSQ DD Later" (96379) reads all three in a
//   later codeunit. D4 is D1 with the sequence made by the OnRun of the deleting codeunit (so it did not exist when that codeunit
//   started); A_Seed reads it before the Delete, to show that OnRun made it; "NSQ DD D4 Later" (96393) reads it at the end.
// Facts: with no write before the Delete (D1, D2) the Delete stands: the sequence is missing after the asserterror, in the next test
//   and in the later codeunit. With a write before the Delete (D3) the asserterror undoes it: the sequence exists in all three reads.
// The test procedures call the sequence methods through "NSQ Probe" on purpose: a CI route that sends a test with asserterror and the
//   data type's name in its own text to a runner under codeunit isolation measures a different thing (there the Delete is undone,
//   as in cell O3).
// Measured on BC 28.5 (standalone app); 27.5 has no RequiredTestIsolation and leaves the objects out.
// Not measured: a write before the Delete without a Next; a read of a table before the Delete; Restart.
#if BC28PLUS
// Makes the older sequences and commits
codeunit 96375 "NSQ DD Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-D1');
        Probe.Fresh('NSQ-D2');
        Probe.Fresh('NSQ-D3');
        Commit();
    end;

    [Test]
    procedure A_Make()
    begin
    end;
}

// D1: older, Delete, write, asserterror (no Next, no Exists)
codeunit 96376 "NSQ DD D1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        AfterRollback: Text;

    [Test]
    procedure A_Seed()
    begin
        Probe.Seed();
    end;

    [Test]
    procedure B_Act()
    begin
        Probe.Step('NSQ-D1', 'D');
        Probe.WriteRow();
        asserterror Error('probe');
        AfterRollback := Probe.State('NSQ-D1');
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('after_rollback:D1', AfterRollback);
        Observer.Observe('later_test_current:D1', Probe.State('NSQ-D1'));
        Observer.Expect('after_rollback:D1', 'missing');
        Observer.Expect('later_test_current:D1', 'missing');
        Observer.Verify();
    end;
}

// D2: older, Next, Delete, write, asserterror (cell X3 without the Exists after the Delete)
codeunit 96377 "NSQ DD D2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        AfterRollback: Text;

    [Test]
    procedure A_Seed()
    begin
        Probe.Seed();
    end;

    [Test]
    procedure B_Act()
    begin
        Probe.TakeNext('NSQ-D2');
        Probe.Step('NSQ-D2', 'D');
        Probe.WriteRow();
        asserterror Error('probe');
        AfterRollback := Probe.State('NSQ-D2');
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('after_rollback:D2', AfterRollback);
        Observer.Observe('later_test_current:D2', Probe.State('NSQ-D2'));
        Observer.Expect('after_rollback:D2', 'missing');
        Observer.Expect('later_test_current:D2', 'missing');
        Observer.Verify();
    end;
}

// D3: older, write, Next, Delete, write, asserterror
codeunit 96378 "NSQ DD D3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        AfterRollback: Text;

    [Test]
    procedure A_Seed()
    begin
        Probe.Seed();
    end;

    [Test]
    procedure B_Act()
    var
        Row: Record "NSQ Row";
    begin
        Row.Id := 3;
        Row.Insert(false);
        Probe.TakeNext('NSQ-D3');
        Probe.Step('NSQ-D3', 'D');
        Probe.WriteRow();
        asserterror Error('probe');
        AfterRollback := Probe.State('NSQ-D3');
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('after_rollback:D3', AfterRollback);
        Observer.Observe('later_test_current:D3', Probe.State('NSQ-D3'));
        Observer.Expect('after_rollback:D3', 'exists/1');
        Observer.Expect('later_test_current:D3', 'exists/1');
        Observer.Verify();
    end;
}

// The later codeunit reads the three sequences
codeunit 96379 "NSQ DD Later"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    [Test]
    procedure Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('later_codeunit_current:D1', Probe.State('NSQ-D1'));
        Observer.Observe('later_codeunit_current:D2', Probe.State('NSQ-D2'));
        Observer.Observe('later_codeunit_current:D3', Probe.State('NSQ-D3'));
        Observer.Expect('later_codeunit_current:D1', 'missing');
        Observer.Expect('later_codeunit_current:D2', 'missing');
        Observer.Expect('later_codeunit_current:D3', 'exists/1');
        Observer.Verify();
    end;
}

// D4: OnRun makes the sequence, Delete, write, asserterror
codeunit 96392 "NSQ DD D4"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";
        AfterRollback: Text;

    trigger OnRun()
    begin
        Probe.Fresh('NSQ-D4');
    end;

    [Test]
    procedure A_Seed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Seed();
        Observer.Observe('before_delete:D4', Probe.State('NSQ-D4'));
        Observer.Expect('before_delete:D4', 'exists/1');
        Observer.Verify();
    end;

    [Test]
    procedure B_Act()
    begin
        Probe.Step('NSQ-D4', 'D');
        Probe.WriteRow();
        asserterror Error('probe');
        AfterRollback := Probe.State('NSQ-D4');
    end;

    [Test]
    procedure C_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('after_rollback:D4', AfterRollback);
        Observer.Expect('after_rollback:D4', 'missing');
        Observer.Verify();
    end;
}

// The later codeunit reads the sequence OnRun made
codeunit 96393 "NSQ DD D4 Later"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "NSQ Probe";

    [Test]
    procedure Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('later_codeunit_current:D4', Probe.State('NSQ-D4'));
        Observer.Expect('later_codeunit_current:D4', 'missing');
        Observer.Verify();
    end;
}

#endif
