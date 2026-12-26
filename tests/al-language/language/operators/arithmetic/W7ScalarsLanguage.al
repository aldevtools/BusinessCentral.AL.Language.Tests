// Split from W7Scalars.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50173 "W7 Scalars Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
