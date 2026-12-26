// Split from TestDateFormulaContracts.al (corpus restructure): the tests of this file that belong to language/operators/relational.

codeunit 50152 "Test DateFormula Contract Lang"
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
