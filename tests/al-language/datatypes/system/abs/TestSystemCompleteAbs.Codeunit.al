// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56792 "Test System Complete Abs"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Math Functions: Absolute Value ──────────────────────────────────────────

    [Test]
    procedure System_Abs_ReturnsAbsoluteValue()
    var
        Value: Decimal;
        Result: Decimal;
    begin
        Initialize();
        Value := -42;
        Result := Abs(Value);
        Assert.AreEqual(42, Result, 'Abs must return absolute value of decimal');
    end;

    [Test]
    procedure System_Abs_WithBigInteger_ReturnsAbsoluteValue()
    var
        BI: BigInteger;
        Result: BigInteger;
    begin
        Initialize();
        BI := -100;
        Result := Abs(BI);
        Assert.IsTrue(Result = 100, 'Abs must return absolute value of BigInteger');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
