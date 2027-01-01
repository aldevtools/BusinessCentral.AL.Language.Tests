// Format(Value, 0, <format string>) with <Filler Character,..> elements, one cell per test.
// Value: Decimal 1234567, passed to Format as a Variant. Measured on BC 28.5.
// A cell that raises asserts the whole error text.
codeunit 74162 "FormatFillerElement DecBig"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure SignOneZeroIntegerZeroDecimals()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,1><Filler Character,0><Integer,5><Filler Character,0><Decimals>', '0*****');
    end;

    [Test]
    procedure SignTwoZeroIntegerDecimals()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,2><Filler Character,0><Integer,5><Decimals>', '00*****');
    end;

    [Test]
    procedure SignOneStarInteger()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,1><Filler Character,*><Integer,6>', '*******');
    end;

    [Test]
    procedure IntegerSignOneZero()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Sign,1><Filler Character,0>', '******0');
    end;

    [Test]
    procedure SignIntegerZero()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign><Integer,6><Filler Character,0>', '******');
    end;

    [Test]
    procedure SignStarInteger()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign><Filler Character,*><Integer,6>', '******');
    end;

    [Test]
    procedure SignThreeStarBarInteger()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,3><Filler Character,*>|<Integer,6>|', '***|******|');
    end;

    [Test]
    procedure StarSignThreeBarInteger()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Filler Character,*><Sign,3>|<Integer,6>|', '   |******|');
    end;

    [Test]
    procedure IntegerBarDecimalsStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6>|<Decimals,5><Filler Character,*>|', '******|.****|');
    end;

    [Test]
    procedure IntegerHashBarDecimalsStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Filler Character,#>|<Decimals,5><Filler Character,*>|', '******|.****|');
    end;

    [Test]
    procedure IntegerDecimalsStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Decimals,5><Filler Character,*>|', '******.****|');
    end;

    [Test]
    procedure IntegerBarDecimalsPlainStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6>|<Decimals><Filler Character,*>|', '******||');
    end;

    [Test]
    procedure IntegerAbStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6>ab<Filler Character,*>|', '******ab|');
    end;

    [Test]
    procedure AbStarInteger()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, 'ab<Filler Character,*><Integer,6>|', 'ab******|');
    end;

    [Test]
    procedure IntegerBarStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6>|<Filler Character,*>|', '******||');
    end;

    [Test]
    procedure IntegerZeroStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Filler Character,0><Filler Character,*>|', '******|');
    end;

    [Test]
    procedure SignThreeHashStarBarInteger()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,3><Filler Character,#><Filler Character,*>|<Integer,6>|', '***|******|');
    end;

    [Test]
    procedure IntegerTwoStarBarSignThree()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,2><Filler Character,*>|<Sign,3>|', '**|   |');
    end;

    [Test]
    procedure IntegerStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer><Filler Character,*>|', '1234567|');
    end;

    [Test]
    procedure SignStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign><Filler Character,*>|', '|');
    end;

    [Test]
    procedure IntegerThousandStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer Thousand,8><Filler Character,*>|', '********|');
    end;

    [Test]
    procedure PrecisionStarIntegerDecimals()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Precision,2:2><Filler Character,*><Integer,6><Decimals>|', '******.00|');
    end;

    [Test]
    procedure IntegerPrecisionStarDecimals()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Precision,2:2><Filler Character,*><Decimals>|', '******|');
    end;

    [Test]
    procedure IntegerCommaStarDecimals()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Comma,,><Filler Character,*><Decimals,4>|', '******.000|');
    end;

    [Test]
    procedure SignSpaceBarIntegerSpace()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,3><Filler Character, >|<Integer,6><Filler Character, >|', '   |******|');
    end;

    [Test]
    procedure StandardFormatStar()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Standard Format,0><Filler Character,*>|', '1,234,567|');
    end;

    [Test]
    procedure IntegerZeroDecimalsZero()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Integer,6><Filler Character,0><Decimals,4><Filler Character,0>|', '******.000|');
    end;

    [Test]
    procedure SignOneIntegerZero()
    var
        Value: Decimal;
    begin
        Value := 1234567;
        Cell(Value, '<Sign,1><Integer,6><Filler Character,0>|', ' ******|');
    end;

    local procedure Cell(Value: Variant; FormatString: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Format(Value, 0, FormatString), FormatString);
    end;
}
