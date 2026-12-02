// Scope: in-scope

codeunit 56995 "Test Date CalcDate"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── CalcDate() ───────────────────────────────────────────────────────────

    [Test]
    procedure Date_CalcDate_AddsDays()
    var
        D: Date;
    begin
        Initialize();
        D := CalcDate('<+1D>', 20240101D);
        Assert.AreEqual(20240102D, D, 'CalcDate(''<+1D>'', 20240101D) must return 20240102D');
    end;

    [Test]
    procedure Date_CalcDate_SubtractsDays()
    var
        D: Date;
    begin
        Initialize();
        D := CalcDate('<-1D>', 20240102D);
        Assert.AreEqual(20240101D, D, 'CalcDate(''<-1D>'', 20240102D) must return 20240101D');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
