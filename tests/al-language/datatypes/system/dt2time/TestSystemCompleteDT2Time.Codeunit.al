// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56795 "Test System Complete DT2Time"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure System_DT2Time_ExtractsTimeFromDateTime()
    var
        DT: DateTime;
        T: Time;
    begin
        Initialize();
        DT := CreateDateTime(20240101D, 120000T);
        T := DT2Time(DT);
        Assert.AreEqual(120000T, T, 'DT2Time must extract time portion from datetime');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
