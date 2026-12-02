// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dateformula/dateformula-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56999 "Test DateFormula Contr General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── DateFormula default value ───────────────────────────────────────────────

    [Test]
    procedure DateFormula_Default_IsEmpty()
    var
        DF: DateFormula;
    begin
        Initialize();
        Assert.AreEqual('', Format(DF), 'Default DateFormula must format to empty string');
    end;

    // ── DateFormula determinism ────────────────────────────────────────────────

    [Test]
    procedure DateFormula_Validate_DoesNotThrow()
    var
        DF: DateFormula;
        D1: Date;
        D2: Date;
    begin
        Initialize();
        Evaluate(DF, '<1Y>');
        D1 := CalcDate(DF, 20240101D);
        D2 := CalcDate(DF, 20240101D);
        Assert.AreEqual(D1, D2, 'CalcDate with same DateFormula must be deterministic');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
