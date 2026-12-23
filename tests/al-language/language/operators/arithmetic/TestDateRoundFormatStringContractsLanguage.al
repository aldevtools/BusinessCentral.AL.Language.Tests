// Split from TestDateRoundFormatStringContracts.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50157 "Probe Date Round Format Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure StrCheckSum_IsModulusMinusWeightedDigitSum_AndWeightsRepeat()
    begin
        Initialize();

        Assert.AreEqual(0, StrCheckSum('12345', '12345', 11), 'weighted sum 55, modulus 11');
        Assert.AreEqual(5, StrCheckSum('12345', '12345', 10), 'weighted sum 55, modulus 10');
        Assert.AreEqual(0, StrCheckSum('1234', '1234', 10), 'weighted sum 30, modulus 10');
        Assert.AreEqual(0, StrCheckSum('0', '1', 10), 'weighted sum 0');
        Assert.AreEqual(0, StrCheckSum('123456789', '987654321', 11), 'weighted sum 165, modulus 11');
        Assert.AreEqual(7, StrCheckSum('12345', '1', 11), 'a short weight string repeats: sum 15, 11 - 4');
        Assert.AreEqual(1, StrCheckSum('9', '1', 10), 'sum 9: 10 - 9');
        Assert.AreEqual(2, StrCheckSum('99', '11', 10), 'sum 18: 10 - 8');
    end;

    [Test]
    procedure Decimal_Division_KeepsEighteenSignificantDigits()
    begin
        Initialize();

        Assert.AreEqual('2.333', Format(Round(7 / 3, 0.001)), 'rounded');
        Assert.AreEqual('2.33333333333333333', Format(7 / 3), 'default Format of 7 / 3');
        Assert.AreEqual('0.333333333333333333', Format(1 / 3, 0, 9), 'format 9 of 1 / 3');
        Assert.AreEqual('0.666666666666666667', Format(2 / 3), '2 / 3 is rounded at the last digit');
    end;
}
