// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/date/date-data-type
// Scope: in-scope
// Fixtures used: self-contained
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// RISKY (may not compile): Date + fractional Decimal.
// BC versions: 29 (27 and 28 by CI)

codeunit 70343 "LT P98 DateFraction"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P98_DatePlusFraction_Literal()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        D := DMY2Date(10, 3, 2021);
        asserterror Observer.Observe('plus25', Format(D + 2.5, 0, 9));
        Observer.ObserveError('af20');
        asserterror Observer.Observe('minus25', Format(D - 2.5, 0, 9));
        Observer.ObserveError('af22');
        asserterror Observer.Observe('plus15', Format(D + 1.5, 0, 9));
        Observer.ObserveError('af24');
        asserterror Observer.Observe('plus05', Format(D + 0.5, 0, 9));
        Observer.ObserveError('x1');
        asserterror Observer.Observe('minus05', Format(D - 0.5, 0, 9));
        Observer.ObserveError('x2');
        Observer.Expect('af20|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('af20|code', 'ConversionCast');
        Observer.Expect('af22|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -2.5 to System.Int32.');
        Observer.Expect('af22|code', 'ConversionCast');
        Observer.Expect('af24|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32.');
        Observer.Expect('af24|code', 'ConversionCast');
        Observer.Expect('x1|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int32.');
        Observer.Expect('x1|code', 'ConversionCast');
        Observer.Expect('x2|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -0.5 to System.Int32.');
        Observer.Expect('x2|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure P98_DatePlusFraction_Variable()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
        Dec: Decimal;
    begin
        D := DMY2Date(10, 3, 2021);
        Dec := 2.5;
        asserterror Observer.Observe('plus', Format(D + Dec, 0, 9));
        Observer.ObserveError('af38');
        asserterror Observer.Observe('minus', Format(D - Dec, 0, 9));
        Observer.ObserveError('af41');
        Dec := 2.4;
        asserterror Observer.Observe('plus24', Format(D + Dec, 0, 9));
        Observer.ObserveError('af45');
        Dec := 2.6;
        asserterror Observer.Observe('plus26', Format(D + Dec, 0, 9));
        Observer.ObserveError('x3');
        Dec := -2.5;
        asserterror Observer.Observe('plusNeg25', Format(D + Dec, 0, 9));
        Observer.ObserveError('x4');
        Observer.Expect('af38|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('af38|code', 'ConversionCast');
        Observer.Expect('af41|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -2.5 to System.Int32.');
        Observer.Expect('af41|code', 'ConversionCast');
        Observer.Expect('af45|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.4 to System.Int32.');
        Observer.Expect('af45|code', 'ConversionCast');
        Observer.Expect('x3|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.6 to System.Int32.');
        Observer.Expect('x3|code', 'ConversionCast');
        Observer.Expect('x4|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -2.5 to System.Int32.');
        Observer.Expect('x4|code', 'ConversionCast');
        Observer.Verify();
    end;

    local procedure GappedKindField(var RecRef: RecordRef; var FldRef: FieldRef)
    begin
        RecRef.Open(Database::"ALT Field Enum Type Fix");
        FldRef := RecRef.Field(2);
    end;

    [Test]
    procedure GappedEnum_IndexOutOfRange_AnswersMinusOneAndEmpty()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        GappedKindField(RecRef, FldRef);
        Assert.AreEqual(-1, FldRef.GetEnumValueOrdinal(0), 'GetEnumValueOrdinal(0) is below the 1-based range');
        Assert.AreEqual(-1, FldRef.GetEnumValueOrdinal(4), 'GetEnumValueOrdinal(4) is past the last of 3 values');
        Assert.AreEqual('', FldRef.GetEnumValueCaption(4), 'GetEnumValueCaption(4) is past the last of 3 values');
    end;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ReRead_NoSend_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'none', 'findminus');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimePlusDecimal_Overflow()
    var
        Observer: Codeunit "Probe Observer";
        Dt: DateTime;
        D: Decimal;
        R: DateTime;
    begin
        Dt := CreateDateTime(DMY2Date(1, 1, 2022), 120000T);
        D := 999999999999999999.0;
        asserterror R := Dt + D;
        Observer.ObserveError('plusHuge');
        D := -999999999999999999.0;
        asserterror R := Dt + D;
        Observer.ObserveError('minusHuge');
        Observer.Expect('plusHuge|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('plusHuge|code', 'AL:Overflow');
        Observer.Expect('minusHuge|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('minusHuge|code', 'AL:Overflow');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryDateTimePlus(Stamp: DateTime; Amount: Decimal; var Result: DateTime)
    begin
        Result := Stamp + Amount;
    end;

    [TryFunction]
    local procedure TryDateTimeMinus(Stamp: DateTime; Amount: Decimal; var Result: DateTime)
    begin
        Result := Stamp - Amount;
    end;

    [Test]
    procedure DateTimePlusDecimal_ErrorCodeAndWholeDecimal()
    var
        Observer: Codeunit "Probe Observer";
        Stamp: DateTime;
        Result: DateTime;
        Whole: Decimal;
        Fraction: Decimal;
        Big: Decimal;
    begin
        Stamp := CreateDateTime(DMY2Date(5, 3, 2024), 120000T);
        Whole := 1000.0;
        Fraction := 1000.5;
        Big := 99999999999999999.0;
        Observer.Observe('plus whole decimal variable', Format(Stamp + Whole, 0, 9));
        Observer.Observe('plus decimal literal 1000.0', Format(Stamp + 1000.0, 0, 9));
        Observer.Observe('minus whole decimal variable', Format(Stamp - Whole, 0, 9));
        Observer.Observe('plus negative whole', Format(Stamp + (-Whole), 0, 9));
        Observer.Observe('plus whole decimal from division', Format(Stamp + (2000 / 2), 0, 9));
        Observer.Observe('try fraction', Format(TryDateTimePlus(Stamp, Fraction, Result)));
        Observer.ObserveError('plus fraction');
        Observer.Observe('try minus fraction', Format(TryDateTimeMinus(Stamp, Fraction, Result)));
        Observer.ObserveError('minus fraction');
        Observer.Observe('try fraction 0.4', Format(TryDateTimePlus(Stamp, 0.4, Result)));
        Observer.ObserveError('plus 0.4');
        Observer.Observe('try big', Format(TryDateTimePlus(Stamp, Big, Result)));
        Observer.ObserveError('plus big');
        Observer.Observe('try undefined plus whole', Format(TryDateTimePlus(0DT, Whole, Result)));
        Observer.Observe('result of undefined plus whole', Format(Result, 0, 9));
        Observer.Expect('plus whole decimal variable', '2024-03-05T12:00:01Z');
        Observer.Expect('plus decimal literal 1000.0', '2024-03-05T12:00:01Z');
        Observer.Expect('minus whole decimal variable', '2024-03-05T11:59:59Z');
        Observer.Expect('plus negative whole', '2024-03-05T11:59:59Z');
        Observer.Expect('plus whole decimal from division', '2024-03-05T12:00:01Z');
        Observer.Expect('try fraction', 'No');
        Observer.Expect('plus fraction|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int64.');
        Observer.Expect('plus fraction|code', 'ConversionCast');
        Observer.Expect('try minus fraction', 'No');
        Observer.Expect('minus fraction|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1000.5 to System.Int64.');
        Observer.Expect('minus fraction|code', 'ConversionCast');
        Observer.Expect('try fraction 0.4', 'No');
        Observer.Expect('plus 0.4|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.4 to System.Int64.');
        Observer.Expect('plus 0.4|code', 'ConversionCast');
        Observer.Expect('try big', 'No');
        Observer.Expect('plus big|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('plus big|code', 'AL:Overflow');
        Observer.Expect('try undefined plus whole', 'No');
        Observer.Expect('result of undefined plus whole', '');
        Observer.Verify();
    end;
}
