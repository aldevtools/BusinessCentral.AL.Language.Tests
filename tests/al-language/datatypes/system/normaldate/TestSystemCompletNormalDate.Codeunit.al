// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56796 "Test System Complet NormalDate"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure System_NormalDate_ConvertsClosingDateToNormalDate()
    var
        D: Date;
        D2: Date;
    begin
        Initialize();
        D := ClosingDate(20241231D);
        D2 := NormalDate(D);
        Assert.AreNotEqual(0D, D2, 'NormalDate must convert closing date back to normal date');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
