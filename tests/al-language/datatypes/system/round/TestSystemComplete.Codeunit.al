// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 60142 "Test System Complete"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Math Functions: Rounding ────────────────────────────────────────────────

    [Test]
    procedure System_Round_HalfValue_RoundsHalfUp()
    var
        Value: Decimal;
        Result: Decimal;
    begin
        Initialize();
        Value := 2.5;
        Result := Round(Value, 1);
        Assert.AreEqual(3.0, Result, 'Round(2.5, 1) must use round-half-away-from-zero (standard BC rounding) and return 3');
    end;

    [Test]
    procedure System_Round_WithPrecision()
    var
        Value: Decimal;
        Result: Decimal;
    begin
        Initialize();
        Value := 3.14159;
        Result := Round(Value, 0.01);
        Assert.AreEqual(3.14, Result, 'Round with 0.01 precision must round to 3.14');
    end;

    [Test]
    procedure System_Round_NegativeValue_RoundsHalfAwayFromZero()
    var
        Value: Decimal;
        Result: Decimal;
    begin
        Initialize();
        Value := -2.5;
        Result := Round(Value, 1);
        Assert.AreEqual(-3.0, Result, 'Round(-2.5, 1) must use round-half-away-from-zero and return -3');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
