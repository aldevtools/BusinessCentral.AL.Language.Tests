// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dateformula/dateformula-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56998 "Test DateFormula Cont CalcDate"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── DateFormula with CalcDate() ─────────────────────────────────────────────

    [Test]
    procedure DateFormula_CalcDate_PlusOneDay()
    var
        DF: DateFormula;
        D: Date;
    begin
        Initialize();
        Evaluate(DF, '<1D>');
        D := CalcDate(DF, 20240101D);
        Assert.AreEqual(20240102D, D, 'CalcDate with DateFormula <1D> from Jan 1 must give Jan 2');
    end;

    [Test]
    procedure DateFormula_CalcDate_PlusOneMonth()
    var
        DF: DateFormula;
        D: Date;
    begin
        Initialize();
        Evaluate(DF, '<1M>');
        D := CalcDate(DF, 20240101D);
        Assert.AreEqual(20240201D, D, 'CalcDate with DateFormula <1M> from Jan 1 must give Feb 1');
    end;

    [Test]
    procedure DateFormula_CalcDate_MinusOneDay()
    var
        DF: DateFormula;
        D: Date;
    begin
        Initialize();
        Evaluate(DF, '<-1D>');
        D := CalcDate(DF, 20240102D);
        Assert.AreEqual(20240101D, D, 'CalcDate with DateFormula <-1D> from Jan 2 must give Jan 1');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
