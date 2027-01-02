// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonvalue/jsonvalue-data-type
// Scope: in-scope
// Fixtures used: Assert.
// What the Boolean and whole-number getters of JsonValue give for a number with a fraction, with an exponent, or
// beyond the BigInteger range. A cell reads as the value, or as the error code and, for Conversion, the target type.

codeunit 68617 "JVN Number Getter Shapes"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure ValueOf(Json: Text) Value: JsonValue
    var
        Arr: JsonArray;
        Token: JsonToken;
    begin
        Assert.IsTrue(Arr.ReadFrom('[' + Json + ']'), Json);
        Arr.Get(0, Token);
        Value := Token.AsValue();
    end;

    [TryFunction]
    local procedure TryGet(Value: JsonValue; Getter: Text; var Result: Text)
    var
        Opt: Option A,B,C;
        Dur: Duration;
    begin
        case Getter of
            'Boolean':
                Result := Format(Value.AsBoolean(), 0, 9);
            'Integer':
                Result := Format(Value.AsInteger(), 0, 9);
            'BigInteger':
                Result := Format(Value.AsBigInteger(), 0, 9);
            'Byte':
                Result := Format(Value.AsByte() + 0, 0, 9);
            'Option':
                begin
                    Opt := Value.AsOption();
                    Result := Format(Opt, 0, 2);
                end;
            'Duration':
                begin
                    Dur := Value.AsDuration();
                    Result := Format(Dur + 0, 0, 9);
                end;
        end;
    end;

    local procedure Cell(Value: JsonValue; Getter: Text): Text
    var
        Result: Text;
        ErrorText: Text;
    begin
        ClearLastError();
        if TryGet(Value, Getter, Result) then
            exit(Result);
        if GetLastErrorCode() <> 'Conversion' then
            exit(GetLastErrorCode());
        ErrorText := GetLastErrorText();
        exit('Conversion ' + DelStr(ErrorText, 1, StrPos(ErrorText, ' to ') + 3));
    end;

    local procedure Cells(Getter: Text; Numbers: List of [Text]): Text
    var
        Number: Text;
        Result: Text;
    begin
        foreach Number in Numbers do
            Result += Number + '=' + Cell(ValueOf(Number), Getter) + ';';
        exit(Result);
    end;

    [Test]
    procedure JsonValue_AsBoolean_NumberWithFractionOrExponent_TrueWhenNotZero()
    // CLAIM: AsBoolean of a number with a fraction or an exponent is true for a value that is not zero, also beyond the BigInteger range, and false for 0.0, -0.0 and 1e-400.
    var
        Numbers: List of [Text];
    begin
        Numbers.AddRange('1.50', '1e3', '0.5', '-1.5', '1e-30', '9223372036854775807.4', '1e19', '1e400', '0.0', '-0.0', '1e-400');
        Assert.AreEqual('1.50=true;1e3=true;0.5=true;-1.5=true;1e-30=true;9223372036854775807.4=true;1e19=true;1e400=true;0.0=false;-0.0=false;1e-400=false;',
            Cells('Boolean', Numbers), 'AsBoolean');
    end;

    [Test]
    procedure JsonValue_AsBoolean_WholeNumberBeyondBigInteger_ConversionError()
    // CLAIM: AsBoolean of a whole number is true within the BigInteger range and raises the conversion error beyond it.
    var
        Numbers: List of [Text];
    begin
        Numbers.AddRange('-1', '2', '9223372036854775807', '9223372036854775808', '-9223372036854775809', '12345678901234567890');
        Assert.AreEqual('-1=true;2=true;9223372036854775807=true;9223372036854775808=Conversion System.Boolean.;' +
            '-9223372036854775809=Conversion System.Boolean.;12345678901234567890=Conversion System.Boolean.;',
            Cells('Boolean', Numbers), 'AsBoolean');
    end;

    [Test]
    procedure JsonValue_AsIntegerAndBigInteger_Fraction_RoundsHalfToEven()
    // CLAIM: AsInteger and AsBigInteger of a number with a fraction round it, and a half goes to the even neighbour.
    var
        Numbers: List of [Text];
        Expected: Text;
    begin
        Numbers.AddRange('0.4', '0.5', '1.50', '2.5', '-0.5', '-1.5', '-2.5', '255.5');
        Expected := '0.4=0;0.5=0;1.50=2;2.5=2;-0.5=0;-1.5=-2;-2.5=-2;255.5=256;';
        Assert.AreEqual(Expected, Cells('Integer', Numbers), 'AsInteger');
        Assert.AreEqual(Expected, Cells('BigInteger', Numbers), 'AsBigInteger');
    end;

    [Test]
    procedure JsonValue_AsByteOptionDuration_Fraction_RoundsThenChecksTheRange()
    // CLAIM: AsByte, AsOption and AsDuration round a fraction the same way; AsByte raises outside 0 to 255 and AsOption above the Integer range.
    var
        Numbers: List of [Text];
    begin
        Numbers.AddRange('2.5', '255.4', '255.5', '-1.5', '2147483647.5');
        Assert.AreEqual('2.5=2;255.4=255;255.5=Conversion System.Byte.;-1.5=Conversion System.Byte.;2147483647.5=Conversion System.Byte.;',
            Cells('Byte', Numbers), 'AsByte');
        Assert.AreEqual('2.5=2;255.4=255;255.5=256;-1.5=-2;2147483647.5=Conversion Microsoft.Dynamics.Nav.Runtime.NavOption.;',
            Cells('Option', Numbers), 'AsOption');
        Assert.AreEqual('2.5=2;255.4=255;255.5=256;-1.5=-2;2147483647.5=2147483648;', Cells('Duration', Numbers), 'AsDuration in milliseconds');
    end;

    [Test]
    procedure JsonValue_WholeNumberGetters_BeyondTheTargetRange_ConversionError()
    // CLAIM: AsInteger, AsBigInteger, AsByte, AsOption and AsDuration of a whole number beyond the BigInteger range raise the conversion error that names their type.
    var
        Getters: List of [Text];
        Getter: Text;
        Result: Text;
    begin
        Getters.AddRange('Integer', 'BigInteger', 'Byte', 'Option', 'Duration');
        foreach Getter in Getters do
            Result += Cell(ValueOf('12345678901234567890'), Getter) + ';';
        Assert.AreEqual('Conversion System.Int32.;Conversion Microsoft.Dynamics.Nav.Runtime.NavBigInteger.;Conversion System.Byte.;' +
            'Conversion Microsoft.Dynamics.Nav.Runtime.NavOption.;Conversion Microsoft.Dynamics.Nav.Runtime.NavDuration.;', Result, 'beyond BigInteger');
    end;

    [Test]
    procedure JsonValue_AsIntegerAndBigInteger_FractionOrExponentAboveTheRange_ChecksEachType()
    // CLAIM: 2147483647.5 raises the conversion error from AsInteger and is 2147483648 from AsBigInteger, and AsBigInteger of 1e19 raises it.
    begin
        Assert.AreEqual('Conversion System.Int32.',Cell(ValueOf('2147483647.5'), 'Integer'), 'fraction that rounds above Integer');
        Assert.AreEqual('2147483648', Cell(ValueOf('2147483647.5'), 'BigInteger'), 'the same as BigInteger');
        Assert.AreEqual('Conversion Microsoft.Dynamics.Nav.Runtime.NavBigInteger.', Cell(ValueOf('1e19'), 'BigInteger'), 'exponent above BigInteger');
    end;

    [Test]
    procedure JsonValue_AsBoolean_DecimalSetFromAL_TrueBeyondBigInteger()
    // CLAIM: AsBoolean of a Decimal beyond the BigInteger range that AL set is true, while the same digits read from text raise the conversion error.
    var
        Value: JsonValue;
        Dec: Decimal;
    begin
        Dec := 12345678901234567890.0;
        Value.SetValue(Dec);
        Assert.AreEqual('true', Cell(Value, 'Boolean'), 'set from AL');
        Assert.AreEqual('Conversion System.Boolean.', Cell(ValueOf('12345678901234567890'), 'Boolean'), 'read from text');
    end;

    [Test]
    procedure JsonObject_TypedGet_NumberShapes_ConvertLikeTheValueGetters()
    // CLAIM: JsonObject.GetBoolean, GetInteger and GetBigInteger convert a fraction, an exponent and a whole number beyond BigInteger like the JsonValue getters.
    var
        Obj: JsonObject;
        Result: Integer;
        Flag: Boolean;
        Thousand: BigInteger;
    begin
        Thousand := 1000;
        Obj.ReadFrom('{"a":1.50,"b":1e3,"c":12345678901234567890}');
        Assert.IsTrue(Obj.GetBoolean('a'), 'GetBoolean of 1.50');
        Assert.AreEqual(2, Obj.GetInteger('a'), 'GetInteger of 1.50');
        Assert.AreEqual(Thousand, Obj.GetBigInteger('b'),'GetBigInteger of 1e3');
        asserterror Result := Obj.GetInteger('c');
        Assert.ExpectedErrorCode('Conversion');
        asserterror Flag := Obj.GetBoolean('c');
        Assert.ExpectedErrorCode('Conversion');
    end;

    [Test]
    procedure JsonValue_AsText_NegativeZero_KeepsTheSign()
    // CLAIM: AsText of -0.0 read from text is -0, and of 0.0 it is 0.
    begin
        Assert.AreEqual('-0', ValueOf('-0.0').AsText(), '-0.0');
        Assert.AreEqual('0', ValueOf('0.0').AsText(), '0.0');
    end;
}
