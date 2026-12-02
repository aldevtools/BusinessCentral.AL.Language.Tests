codeunit 56992 "Test Arithmetic Contract Power"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Power_ZeroToZero_ReturnsOne()
    var
        Result: Decimal;
    begin
        // Act
        Result := Power(0, 0);

        // Assert
        Assert.AreEqual(1, Result, 'Power(0, 0) must return 1 by mathematical convention');
    end;

    [Test]
    procedure Power_TwoToNegativeOne_ReturnsHalf()
    var
        Result: Decimal;
    begin
        // Act
        Result := Power(2, -1);

        // Assert
        Assert.AreEqual(0.5, Result, 'Power(2, -1) must return 0.5 (negative exponent = reciprocal)');
    end;

    [Test]
    procedure Power_PositiveExponent_Correct()
    var
        Result: Decimal;
    begin
        // Act
        Result := Power(2, 10);

        // Assert
        Assert.AreEqual(1024, Result, 'Power(2, 10) must return 1024');
    end;

    trigger OnRun()
    begin
        Cleanup.Initialize();
    end;
}
