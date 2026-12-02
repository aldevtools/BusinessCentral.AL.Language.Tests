// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-dmy2date-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); declares enum 74044, table 74045
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: DMY2Date with one or two arguments (day, then day and month; the rest comes from today or from WorkDate, compared as relations, never as dates of today); Evaluate of decimal-looking text into Integer and BigInteger; Format of a Record with a field of every scalar type (defaults, filled, temporary, with a length, with standard formats)
// BC versions: 29 (27 and 28 by CI)

codeunit 56986 "LT P133 Date Eval For Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P133_Evaluate_DecimalText_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        Ok: Boolean;
    begin
        I := 99;
        Ok := Evaluate(I, '110.74398');
        Observer.Observe('110.74398', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '110.0');
        Observer.Observe('110.0', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '110.');
        Observer.Observe('110.', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '-110.5');
        Observer.Observe('-110.5', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '.5');
        Observer.Observe('.5', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '1E3');
        Observer.Observe('1E3', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '110,74398');
        Observer.Observe('110,74398', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '0.00001');
        Observer.Observe('0.00001', Format(Ok) + '|' + Format(I));
        I := 99;
        Ok := Evaluate(I, '682.12312');
        Observer.Observe('682.12312', Format(Ok) + '|' + Format(I));
        I := 99;
        asserterror Evaluate(I, '110.74398', 9);
        Observer.ObserveError('xml format 110.74398');
        I := 99;
        Ok := Evaluate(I, '110.74398', 9);
        Observer.Observe('xml format result', Format(Ok) + '|' + Format(I));
        Observer.Expect('110.74398', 'No|99');
        Observer.Expect('110.0', 'Yes|110');
        Observer.Expect('110.', 'Yes|110');
        Observer.Expect('-110.5', 'No|99');
        Observer.Expect('.5', 'No|99');
        Observer.Expect('1E3', 'Yes|1000');
        Observer.Expect('110,74398', 'Yes|11074398');
        Observer.Expect('0.00001', 'No|99');
        Observer.Expect('682.12312', 'No|99');
        Observer.Expect('xml format 110.74398|text', 'The value "110.74398" can''t be evaluated into type Integer.');
        Observer.Expect('xml format 110.74398|code', 'Evaluate');
        Observer.Expect('xml format result', 'No|99');
        Observer.Verify();
    end;

    [Test]
    procedure P133_Evaluate_DecimalText_IntoBigIntegerAndDecimal()
    var
        Observer: Codeunit "Probe Observer";
        B: BigInteger;
        D: Decimal;
        Ok: Boolean;
    begin
        B := 99;
        Ok := Evaluate(B, '110.74398');
        Observer.Observe('big 110.74398', Format(Ok) + '|' + Format(B));
        B := 99;
        Ok := Evaluate(B, '110.0');
        Observer.Observe('big 110.0', Format(Ok) + '|' + Format(B));
        B := 99;
        Ok := Evaluate(B, '-3.5');
        Observer.Observe('big -3.5', Format(Ok) + '|' + Format(B));
        D := 99;
        Ok := Evaluate(D, '110.74398');
        Observer.Observe('dec 110.74398', Format(Ok) + '|' + Format(D));
        D := 99;
        Ok := Evaluate(D, '110.');
        Observer.Observe('dec 110.', Format(Ok) + '|' + Format(D));
        D := 99;
        Ok := Evaluate(D, '.5');
        Observer.Observe('dec .5', Format(Ok) + '|' + Format(D));
        Observer.Expect('big 110.74398', 'No|99');
        Observer.Expect('big 110.0', 'Yes|110');
        Observer.Expect('big -3.5', 'No|99');
        Observer.Expect('dec 110.74398', 'Yes|110.74398');
        Observer.Expect('dec 110.', 'Yes|110');
        Observer.Expect('dec .5', 'Yes|0.5');
        Observer.Verify();
    end;
}
