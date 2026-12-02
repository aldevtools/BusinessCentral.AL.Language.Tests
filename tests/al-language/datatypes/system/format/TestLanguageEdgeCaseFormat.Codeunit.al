// BC Language Edge Cases Contract Tests
// Tests obscure AL language behavioral contracts
// Runtime: 16.1, Target: Cloud
// Fixtures: IALTCompute (interface), ALTDouble (60011), ALTSquare (60012), ALT Status enum, ALT Universal table

codeunit 57002 "Test Language Edge Case Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Format() of Zero/Empty Values ────────────────────────────────────────

    [Test]
    procedure Format_ZeroDate_IsEmptyString()
    begin
        // Format(0D) must return empty string
        Assert.AreEqual('', Format(0D), 'Format(0D) must return empty string (zero date has no representation)');
    end;

    [Test]
    procedure Format_ZeroTime_IsEmptyString()
    begin
        // Format(0T) must return empty string
        Assert.AreEqual('', Format(0T), 'Format(0T) must return empty string (zero time has no representation)');
    end;

    [Test]
    procedure Format_ZeroDateTime_IsEmptyString()
    begin
        // Format(0DT) must return empty string
        Assert.AreEqual('', Format(0DT), 'Format(0DT) must return empty string (zero datetime has no representation)');
    end;

    [Test]
    procedure Format_EmptyGuid_ReturnsFormattedZeros()
    var
        G: Guid;
        S: Text;
    begin
        // Format(empty Guid) must return non-empty braced format and IsNullGuid must be true
        S := Format(G);
        Assert.AreNotEqual('', S, 'Format(empty Guid) must return non-empty string (braced zeros)');
        Assert.IsTrue(IsNullGuid(G), 'Uninitialized Guid must be null Guid');
    end;
}
