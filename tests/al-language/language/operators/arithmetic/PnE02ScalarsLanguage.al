// Split from PnE02Scalars.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50144 "LT PnE DateTime Round Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
}
