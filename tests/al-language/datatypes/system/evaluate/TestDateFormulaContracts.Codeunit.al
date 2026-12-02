// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dateformula/dateformula-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 60180 "Test DateFormula Contracts"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── DateFormula.Evaluate() ──────────────────────────────────────────────────

    [Test]
    procedure DateFormula_Evaluate_PlusOneDay_Parseable()
    var
        DF: DateFormula;
    begin
        Initialize();
        Evaluate(DF, '<1D>');
        Assert.AreNotEqual('', Format(DF), 'Evaluate("<1D>") must parse DateFormula successfully');
    end;

    [Test]
    procedure DateFormula_Evaluate_PlusOneMonth_Parseable()
    var
        DF: DateFormula;
    begin
        Initialize();
        Evaluate(DF, '<1M>');
        Assert.AreNotEqual('', Format(DF), 'Evaluate("<1M>") must parse DateFormula');
    end;

    // ── DateFormula with current month ──────────────────────────────────────────

    [Test]
    procedure DateFormula_Evaluate_CurrentMonth()
    var
        DF: DateFormula;
        D: Date;
    begin
        Initialize();
        Evaluate(DF, '<CM>');
        D := CalcDate(DF, Today());
        Assert.AreEqual(Date2DMY(Today(), 2), Date2DMY(D, 2), 'DateFormula <CM> must stay in current month');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
