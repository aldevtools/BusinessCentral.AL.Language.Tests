// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dateformula/dateformula-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 57000 "Test DateFormula Co Relational"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── DateFormula equality ────────────────────────────────────────────────────

    [Test]
    procedure DateFormula_Comparison_Equal()
    var
        DF1: DateFormula;
        DF2: DateFormula;
    begin
        Initialize();
        Evaluate(DF1, '<1D>');
        Evaluate(DF2, '<1D>');
        Assert.AreEqual(Format(DF1), Format(DF2), 'Two DateFormulas from same expression must format identically');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
