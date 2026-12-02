// BC Language Edge Cases Contract Tests
// Tests obscure AL language behavioral contracts
// Runtime: 16.1, Target: Cloud
// Fixtures: IALTCompute (interface), ALTDouble (60011), ALTSquare (60012), ALT Status enum, ALT Universal table

codeunit 60165 "Test Language Edge Cases"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Test Initialization ──────────────────────────────────────────────────
    procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    // ── Codeunit Variable Contracts ──────────────────────────────────────────

    [Test]
    procedure CodeunitVariable_DirectMethodCall_NoRunRequired()
    var
        D: Codeunit ALTDouble;
    begin
        // In AL, a codeunit variable can be called directly without Codeunit.Run()
        Assert.AreEqual(10, D.Compute(5), 'Codeunit variable must allow direct method calls without Run()');
    end;

    // ── Interface Contracts ──────────────────────────────────────────────────

    [Test]
    procedure Interface_AssignedCodeunitVariable_CallsMethod()
    var
        C: Interface IALTCompute;
        D: Codeunit ALTDouble;
    begin
        // Assigned interface variable must call correct implementation
        C := D;
        Assert.AreEqual(8, C.Compute(4), 'Assigned interface must call correct implementation');
    end;

    [Test]
    procedure Interface_Reassign_SwitchesImplementation()
    var
        C: Interface IALTCompute;
        D: Codeunit ALTDouble;
        S: Codeunit ALTSquare;
        R1: Integer;
        R2: Integer;
    begin
        // Reassigning interface variable must switch implementation
        C := D;
        R1 := C.Compute(5);  // 2*5=10
        C := S;
        R2 := C.Compute(5);  // 5^2=25
        Assert.AreEqual(10, R1, 'ALTDouble.Compute(5) via interface must return 10');
        Assert.AreEqual(25, R2, 'ALTSquare.Compute(5) via interface after reassign must return 25');
    end;

    [Test]
    procedure Option_Uninitialized_DefaultsToZeroOrdinal()
    var
        Rec: Record "ALT Universal";
    begin
        // Uninitialized Option field must default to ordinal 0
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec.Get(1);
        Assert.AreEqual(0, Rec."Option Field", 'Uninitialized Option field must default to ordinal 0 (first option)');
    end;

    [Test]
    procedure Enum_Uninitialized_DefaultsToZeroOrdinal()
    var
        S: Enum "ALT Status";
    begin
        // Uninitialized Enum variable must be ordinal 0
        Assert.AreEqual(0, S.AsInteger(), 'Uninitialized Enum must default to ordinal 0');
    end;
}
