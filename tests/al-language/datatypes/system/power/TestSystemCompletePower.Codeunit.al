// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56789 "Test System Complete Power"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Math Functions: Power ───────────────────────────────────────────────────

    [Test]
    procedure System_Power_CalculatesPower()
    var
        Result: Decimal;
    begin
        Initialize();
        Result := Power(2, 3);
        Assert.AreEqual(8.0, Result, '2^3 must equal 8');
    end;

    [Test]
    procedure System_Power_PowerOfZero()
    var
        Result: Decimal;
    begin
        Initialize();
        Result := Power(5, 0);
        Assert.AreEqual(1.0, Result, '5^0 must equal 1');
    end;

    [Test]
    procedure System_Power_BaseOfOne()
    var
        Result: Decimal;
    begin
        Initialize();
        Result := Power(1, 100);
        Assert.AreEqual(1.0, Result, '1^100 must equal 1');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
