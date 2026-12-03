// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56794 "Test System Complete DT2Date"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── DateTime Functions ──────────────────────────────────────────────────────

    [Test]
    procedure System_DT2Date_ExtractsDateFromDateTime()
    var
        DT: DateTime;
        D: Date;
    begin
        Initialize();
        DT := CreateDateTime(20240101D, 120000T);
        D := DT2Date(DT);
        Assert.AreEqual(20240101D, D, 'DT2Date must extract date portion from datetime');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
