// Format(Value, 0, <format string>) with <Filler Character,..> elements, one cell per test.
// Value: Integer 123, passed to Format as a Variant. Measured on BC 28.5.
// A cell that raises asserts the whole error text.
codeunit 74163 "FormatFillerElement IntPos"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure SignOneZeroIntegerZeroDecimals()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Sign,1><Filler Character,0><Integer,5><Filler Character,0><Decimals>',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Sign,1><Filler Character,0><Integer,5><Filler Character,0><Decimals>');
    end;

    [Test]
    procedure SignTwoZeroIntegerDecimals()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Sign,2><Filler Character,0><Integer,5><Decimals>',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Sign,2><Filler Character,0><Integer,5><Decimals>');
    end;

    [Test]
    procedure SignOneStarInteger()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign,1><Filler Character,*><Integer,6>', '*   123');
    end;

    [Test]
    procedure IntegerSignOneZero()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer,6><Sign,1><Filler Character,0>', '   1230');
    end;

    [Test]
    procedure SignIntegerZero()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign><Integer,6><Filler Character,0>', '000123');
    end;

    [Test]
    procedure SignStarInteger()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign><Filler Character,*><Integer,6>', '   123');
    end;

    [Test]
    procedure SignThreeStarBarInteger()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign,3><Filler Character,*>|<Integer,6>|', '***|   123|');
    end;

    [Test]
    procedure StarSignThreeBarInteger()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Filler Character,*><Sign,3>|<Integer,6>|', '   |   123|');
    end;

    [Test]
    procedure IntegerBarDecimalsStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Integer,6>|<Decimals,5><Filler Character,*>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6>|<Decimals,5><Filler Character,*>|');
    end;

    [Test]
    procedure IntegerHashBarDecimalsStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Integer,6><Filler Character,#>|<Decimals,5><Filler Character,*>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6><Filler Character,#>|<Decimals,5><Filler Character,*>|');
    end;

    [Test]
    procedure IntegerDecimalsStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Integer,6><Decimals,5><Filler Character,*>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6><Decimals,5><Filler Character,*>|');
    end;

    [Test]
    procedure IntegerBarDecimalsPlainStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Integer,6>|<Decimals><Filler Character,*>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6>|<Decimals><Filler Character,*>|');
    end;

    [Test]
    procedure IntegerAbStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer,6>ab<Filler Character,*>|', '   123ab|');
    end;

    [Test]
    procedure AbStarInteger()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, 'ab<Filler Character,*><Integer,6>|', 'ab   123|');
    end;

    [Test]
    procedure IntegerBarStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer,6>|<Filler Character,*>|', '   123||');
    end;

    [Test]
    procedure IntegerZeroStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer,6><Filler Character,0><Filler Character,*>|', '***123|');
    end;

    [Test]
    procedure SignThreeHashStarBarInteger()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign,3><Filler Character,#><Filler Character,*>|<Integer,6>|', '***|   123|');
    end;

    [Test]
    procedure IntegerTwoStarBarSignThree()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer,2><Filler Character,*>|<Sign,3>|', '**|   |');
    end;

    [Test]
    procedure IntegerStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer><Filler Character,*>|', '123|');
    end;

    [Test]
    procedure SignStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign><Filler Character,*>|', '|');
    end;

    [Test]
    procedure IntegerThousandStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Integer Thousand,8><Filler Character,*>|', '*****123|');
    end;

    [Test]
    procedure PrecisionStarIntegerDecimals()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Precision,2:2><Filler Character,*><Integer,6><Decimals>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Precision,2:2><Filler Character,*><Integer,6><Decimals>|');
    end;

    [Test]
    procedure IntegerPrecisionStarDecimals()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Integer,6><Precision,2:2><Filler Character,*><Decimals>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6><Precision,2:2><Filler Character,*><Decimals>|');
    end;

    [Test]
    procedure IntegerCommaStarDecimals()
    var
        Value: Integer;
        Result: Text;
    begin
        Value := 123;
        asserterror Result := Format(Value, 0, '<Integer,6><Comma,,><Filler Character,*><Decimals,4>|');
        Assert.AreEqual(
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6><Comma,,><Filler Character,*><Decimals,4>|',
          GetLastErrorText(), '<Integer,6><Comma,,><Filler Character,*><Decimals,4>|');
    end;

    [Test]
    procedure SignSpaceBarIntegerSpace()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign,3><Filler Character, >|<Integer,6><Filler Character, >|', '   |   123|');
    end;

    [Test]
    procedure StandardFormatStar()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Standard Format,0><Filler Character,*>|', '123|');
    end;

    [Test]
    procedure IntegerZeroDecimalsZero()
    var
        Value: Integer;
    begin
        Value := 123;
        Raises(Value, '<Integer,6><Filler Character,0><Decimals,4><Filler Character,0>|',
          'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer,6><Filler Character,0><Decimals,4><Filler Character,0>|');
    end;

    [Test]
    procedure SignOneIntegerZero()
    var
        Value: Integer;
    begin
        Value := 123;
        Cell(Value, '<Sign,1><Integer,6><Filler Character,0>|', ' 000123|');
    end;

    local procedure Cell(Value: Variant; FormatString: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Format(Value, 0, FormatString), FormatString);
    end;

    local procedure Raises(Value: Variant; FormatString: Text; Expected: Text)
    var
        Result: Text;
    begin
        asserterror Result := Format(Value, 0, FormatString);
        Assert.AreEqual(Expected, GetLastErrorText(), FormatString);
    end;
}
