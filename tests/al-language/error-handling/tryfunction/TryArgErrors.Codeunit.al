// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope. Errors raised while an argument of a [TryFunction] is evaluated: arithmetic written in the argument, the same
//   arithmetic inside a procedure the argument calls, and errors of platform methods and conversions.
// Fixtures used: Library Assert; "TAE Shape", "TAE Kind" (TryArgFixtures.al); the AllObj table.
// Probe: written for al-runner issue 12871, observed on BC 28.5. Every literal asserted below is what BC produced.
// Facts: an outcome is `<result>|<body ran>|<trace>|<last error text>|<code>` when the call returned, and
//   `raised|<trace>|<last error text>|<code>` when the error left the statement.
// Results: every measured error is trapped by the [TryFunction] (result No, body not run), except division by zero, mod and
//   Integer, BigInteger and Decimal overflow written in the argument itself. Those leave the statement.
// BC versions: 27, 28, 29

codeunit 77314 "TAE Argument Error Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Ran: Boolean;
        Ended: Boolean;
        Trace: Text;
        Outcome: Text;

    [Test]
    procedure Argument_DivisionByZero()
    var
        Zero: Integer;
    begin
        Start();
        asserterror Finish(TryNumber(1 div Zero));
        Check('raised||Attempted to divide by zero.|AL:DivideByZero');
    end;

    [Test]
    procedure Argument_Modulo()
    var
        Zero: Integer;
    begin
        Start();
        asserterror Finish(TryNumber(1 mod Zero));
        Check('raised||Attempted to divide by zero.|AL:DivideByZero');
    end;

    [Test]
    procedure Argument_DecimalDivision()
    var
        Zero: Decimal;
    begin
        Start();
        asserterror Finish(TryDecimal(1 / Zero));
        Check('raised||Attempted to divide by zero.|AL:DivideByZero');
    end;

    [Test]
    procedure Argument_FormatOfDivision()
    var
        Zero: Integer;
    begin
        Start();
        asserterror Finish(TryText(Format(1 div Zero)));
        Check('raised||Attempted to divide by zero.|AL:DivideByZero');
    end;

    [Test]
    procedure Argument_IntegerOverflow()
    var
        Big: Integer;
    begin
        Start();
        Big := 2147483647;
        asserterror Finish(TryNumber(Big + 1));
        Check('raised||Arithmetic operation resulted in an overflow.|AL:Overflow');
    end;

    [Test]
    procedure Argument_IntegerMultiplication()
    var
        I: Integer;
    begin
        Start();
        I := 2000000000;
        asserterror Finish(TryNumber(I * 2));
        Check('raised||Arithmetic operation resulted in an overflow.|AL:Overflow');
    end;

    [Test]
    procedure Argument_BigIntegerOverflow()
    var
        B: BigInteger;
    begin
        Start();
        B := 9223372036854775807L;
        asserterror Finish(TryBigInteger(B + 1));
        Check('raised||Arithmetic operation resulted in an overflow.|AL:Overflow');
    end;

    [Test]
    procedure Argument_DecimalOverflow()
    var
        D: Decimal;
    begin
        Start();
        D := 99999999999999.0;
        D := D * 10000000000000.0;
        asserterror Finish(TryDecimal(D * D));
        Check('raised||Value was either too large or too small for a Decimal.|AL:Overflow');
    end;

    [Test]
    procedure Procedure_DivisionByZero()
    begin
        Start();
        asserterror Finish(TryNumber(Divides()));
        Check('No|No||Attempted to divide by zero.|AL:DivideByZero');
    end;

    [Test]
    procedure Procedure_Overflow()
    begin
        Start();
        asserterror Finish(TryNumber(Overflows()));
        Check('No|No||Arithmetic operation resulted in an overflow.|AL:Overflow');
    end;

    [Test]
    procedure Procedure_Error()
    var
        Ok: Boolean;
    begin
        Ok := TryNumber(Raises());
        Assert.IsFalse(Ok, 'result');
        Assert.AreEqual('The argument raises', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure Procedure_ErrorInfo()
    begin
        Start();
        asserterror Finish(TryNumber(RaisesErrorInfo()));
        Check('No|No||The info raises|Dialog');
    end;

    [Test]
    procedure TextTooLongForParameter()
    var
        Ok: Boolean;
        Long: Text;
    begin
        Long := 'four';
        Ok := TryShortText(Long);
        Assert.IsFalse(Ok, 'result');
        Assert.AreEqual('StringLengthExceeded', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure ArrayIndex()
    var
        Numbers: array[2] of Integer;
        I: Integer;
    begin
        Start();
        I := 3;
        asserterror Finish(TryNumber(Numbers[I]));
        Check('No|No||Index out of bounds.|IndexOutOfBounds');
    end;

    [Test]
    procedure ListGet()
    var
        Numbers: List of [Integer];
    begin
        Start();
        asserterror Finish(TryNumber(Numbers.Get(3)));
        Check('No|No||An invalid argument was passed to a ''List'' data type method.|ArgumentOutOfRange');
    end;

    [Test]
    procedure DictionaryGet()
    var
        Numbers: Dictionary of [Text, Integer];
    begin
        Start();
        asserterror Finish(TryNumber(Numbers.Get('x')));
        Check('No|No||The given key was not present in the dictionary.|KeyNotFound');
    end;

    [Test]
    procedure CopyStrPosition()
    var
        I: Integer;
    begin
        Start();
        asserterror Finish(TryText(CopyStr('abc', I)));
        Check('No|No||The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2048.|OutsidePermittedRange');
    end;

    [Test]
    procedure SelectStrIndex()
    begin
        Start();
        asserterror Finish(TryText(SelectStr(5, 'a,b')));
        Check('No|No||The SELECTSTR comma-string a,b does not contain a value for index 5.|InvalidStringFormat');
    end;

    [Test]
    procedure Dmy2DateDay()
    begin
        Start();
        asserterror Finish(TryDate(DMY2Date(32, 1, 2020)));
        Check('No|No||The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 32. The permitted range is: from 1 to 31.|OutsidePermittedRange');
    end;

    [Test]
    procedure VariantIntoInteger()
    var
        V: Variant;
    begin
        Start();
        V := 'abc';
        asserterror Finish(TryNumber(V));
        Check('No|No||The expression Variant cannot be type-converted to a Integer value.|TypeConversion:Format');
    end;

    [Test]
    procedure RecordRefClosed()
    var
        Ref: RecordRef;
    begin
        Start();
        asserterror Finish(TryNumber(Ref.Count()));
        Check('No|No||The record is not open.|RecordNotOpened');
    end;

    [Test]
    procedure JsonNullValue()
    var
        Token: JsonToken;
    begin
        Start();
        asserterror Finish(TryNumber(Token.AsValue().AsInteger()));
        Check('No|No||Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
    end;

    [Test]
    procedure InterfaceCast()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryShape(Shape as "TAE Shape"));
        Check('No|No||The expression cannot be the target interface.|UnableToCast');
    end;

    [Test]
    procedure CalcDateFormula()
    var
        Formula: Text;
    begin
        Start();
        Formula := 'xx';
        asserterror Finish(TryDate(CalcDate(Formula, Today())));
        Check('No|No||The date formula ''XX'' should include a time unit.\\Time units can be: D,WD,W,M,Q, or Y.\C, meaning current time unit based on date, can be specified as a prefix to the time unit.|Evaluate');
    end;

    [Test]
    procedure EnumFromIntegerUnknownOrdinal()
    begin
        Start();
        asserterror Finish(TryKind(Enum::"TAE Kind".FromInteger(7)));
        Check('Yes|Yes|||');
    end;

    [Test]
    procedure SubstringStart()
    var
        T: Text;
    begin
        Start();
        T := 'abc';
        asserterror Finish(TryText(T.Substring(9)));
        Check('No|No||startIndex cannot be larger than length of string. (Parameter ''startIndex'')|ArgumentOutOfRange');
    end;

    [Test]
    procedure RecordRefUnknownField()
    var
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::AllObj);
        asserterror Finish(TryNumber(Ref.Field(99999).Number()));
        Check('No|No||The supplied field number ''99999'' cannot be found in the ''AllObj'' table.|FieldNotFound');
    end;

    [TryFunction]
    local procedure TryShape(Shape: Interface "TAE Shape")
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryNumber(N: Integer)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryBigInteger(N: BigInteger)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryDecimal(D: Decimal)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryText(T: Text)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryShortText(T: Text[3])
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryDate(D: Date)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryKind(K: Enum "TAE Kind")
    begin
        Ran := true;
    end;

    local procedure Raises(): Integer
    begin
        Error('The argument raises');
    end;

    local procedure RaisesErrorInfo(): Integer
    begin
        Error(ErrorInfo.Create('The info raises'));
    end;

    local procedure Divides(): Integer
    var
        Zero: Integer;
    begin
        exit(1 div Zero);
    end;

    local procedure Overflows(): Integer
    var
        I: Integer;
    begin
        I := 2147483647;
        exit(I + 1);
    end;

    local procedure YesNo(B: Boolean): Text
    begin
        if B then
            exit('Yes');
        exit('No');
    end;

    local procedure Start()
    begin
        ClearLastError();
        Ran := false;
        Ended := false;
        Trace := '';
        Outcome := '';
    end;

    local procedure Finish(Ok: Boolean)
    begin
        Ended := true;
        Outcome := YesNo(Ok) + '|' + YesNo(Ran) + '|' + Trace + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Error('end');
    end;

    local procedure Check(Expected: Text)
    begin
        if not Ended then
            Outcome := 'raised|' + Trace + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Assert.AreEqual(Expected, Outcome, 'outcome');
    end;
}
