codeunit 60161 "Test Arithmetic Contracts"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure IntegerPlusDecimal_ProducesDecimalResult()
    var
        I: Integer;
        D: Decimal;
        Result: Decimal;
    begin
        // Arrange
        I := 5;
        D := 3.14;

        // Act
        Result := I + D;

        // Assert
        Assert.IsTrue((Result > 8.0) and (Result < 8.2), 'Integer + Decimal must produce Decimal result ≈ 8.14');
        Assert.AreEqual(8.14, Result, 'Integer 5 + Decimal 3.14 must equal 8.14');
    end;

    [Test]
    procedure IntegerDivision_ProducesDecimal()
    var
        Result: Decimal;
    begin
        // Act
        Result := 10 / 3;

        // Assert
        Assert.IsTrue((Result > 3.3) and (Result < 3.34), '10 / 3 must produce Decimal > 3.3 (not Integer 3)');
    end;

    [Test]
    procedure Modulo_ByZero_Throws()
    var
        I: Integer;
        Zero: Integer;
    begin
        // Arrange
        Zero := 0;

        // Act & Assert
        asserterror I := 5 mod Zero;
        Assert.AreNotEqual('', GetLastErrorText(), '5 mod 0 must throw a runtime error');
    end;

    [Test]
    procedure Integer_Div_IsIntegerDivision()
    var
        I: Integer;
    begin
        // Act
        I := 10 div 3;

        // Assert
        Assert.AreEqual(3, I, '10 div 3 must return Integer 3 (integer division truncates)');
    end;

    trigger OnRun()
    begin
        Cleanup.Initialize();
    end;


}
