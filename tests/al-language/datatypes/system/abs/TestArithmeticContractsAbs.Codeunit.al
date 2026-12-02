codeunit 56994 "Test Arithmetic Contracts Abs"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Abs_NegativeInteger_ReturnsPositive()
    var
        Result: Integer;
    begin
        // Act
        Result := Abs(-2147483647);

        // Assert
        Assert.AreEqual(2147483647, Result, 'Abs(-MaxInt) must return MaxInt');
    end;

    [Test]
    procedure Abs_NegativeDecimal_ReturnsPositive()
    var
        Result: Decimal;
    begin
        // Act
        Result := Abs(-123.45);

        // Assert
        Assert.AreEqual(123.45, Result, 'Abs(-123.45) must return 123.45');
    end;

    trigger OnRun()
    begin
        Cleanup.Initialize();
    end;
}
