// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/decimal/decimal-data-type
// Scope: in-scope
// Fixtures used: Assert; own test codeunit 68458
// Facts: two Decimal literals joined by + in one expression are combined before the result is cut to the digits a Decimal variable
//   holds. "LT DOX Overflow Tests" measures the same for -. Tracks al-runner issue 9414.
// BC versions: 27, 28, 29
codeunit 68458 "DEC LiteralFold Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    begin
        // no tables are used
    end;

    [Test]
    procedure Decimal_Plus_LiteralAndNegatedLiteral_KeepsDigitsAVariableDrops()
    // CLAIM: literal + -literal keeps 93543950335, while the same two values held in variables add up to 0.
    var
        Large: Decimal;
        Held: Decimal;
        FromLiterals: Decimal;
    begin
        Initialize();
        Large := 79228162514264337593543950335.0;
        Held := 79228162514264337500000000000.0;
        FromLiterals := 79228162514264337593543950335.0 + -79228162514264337500000000000.0;
        Assert.AreEqual(93543950335.0, FromLiterals, 'two literals');
        Assert.AreEqual(0.0, Large + -Held, 'two variables');
    end;
}
