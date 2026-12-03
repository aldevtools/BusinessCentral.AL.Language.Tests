// BC Language Edge Cases Contract Tests
// Tests obscure AL language behavioral contracts
// Runtime: 16.1, Target: Cloud
// Fixtures: IALTCompute (interface), ALTDouble (60011), ALTSquare (60012), ALT Status enum, ALT Universal table

codeunit 57004 "Test Language Edge Ca Ordinals"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Enum Ordinals Contracts ──────────────────────────────────────────────

    [Test]
    procedure Enum_Ordinals_IncludesBlanks()
    var
        Ordinals: List of [Integer];
    begin
        // Ordinals() must return list including the blank ordinal (0)
        Ordinals := "ALT Status".Ordinals();
        Assert.IsTrue(Ordinals.Count() >= 4, 'ALT Status must have at least 4 ordinals including blank');
        Assert.IsTrue(Ordinals.Contains(0), 'Ordinals() must include the blank ordinal (0)');
    end;

    [Test]
    procedure Enum_Ordinals_ContainsAllDefinedValues()
    var
        Ordinals: List of [Integer];
    begin
        // Ordinals() must return all defined enum values
        Ordinals := "ALT Status".Ordinals();
        Assert.IsTrue(Ordinals.Contains(1), 'Ordinals() must include ordinal 1 (Draft)');
        Assert.IsTrue(Ordinals.Contains(2), 'Ordinals() must include ordinal 2 (Active)');
        Assert.IsTrue(Ordinals.Contains(3), 'Ordinals() must include ordinal 3 (Closed)');
    end;
}
