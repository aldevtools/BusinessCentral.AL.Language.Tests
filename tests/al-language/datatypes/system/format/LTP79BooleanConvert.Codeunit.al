// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/boolean/boolean-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own codeunit 73943
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Boolean and BigInteger/Integer/Option through Evaluate and Format numbers 0-9 (direct conversions that do not compile are must-not-compile cases)
// BC versions: 29 (27 and 28 by CI)

codeunit 73943 "LT P79 Boolean Convert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryBoolFormat(B: Boolean; N: Integer; var R: Text)
    begin
        R := Format(B, 0, N);
    end;

    local procedure BF(B: Boolean; N: Integer): Text
    var
        R: Text;
    begin
        if TryBoolFormat(B, N, R) then
            exit(R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Boolean_FormatNumbers()
    var
        Observer: Codeunit "Probe Observer";
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Observer.Observe('t' + Format(i), BF(true, i));
            Observer.Observe('f' + Format(i), BF(false, i));
        end;
        Observer.Expect('t0', 'Yes');
        Observer.Expect('f0', 'No');
        Observer.Expect('t1', 'Yes');
        Observer.Expect('f1', 'No');
        Observer.Expect('t2', '1');
        Observer.Expect('f2', '0');
        Observer.Expect('t3', 'error:Standard format number 3 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('f3', 'error:Standard format number 3 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('t4', 'error:Standard format number 4 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('f4', 'error:Standard format number 4 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('t5', 'error:Standard format number 5 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('f5', 'error:Standard format number 5 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('t6', 'error:Standard format number 6 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('f6', 'error:Standard format number 6 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('t7', 'error:Standard format number 7 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('f7', 'error:Standard format number 7 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('t8', 'error:Standard format number 8 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('f8', 'error:Standard format number 8 does not exist for the type ''Char''.|InvalidStandardFormat');
        Observer.Expect('t9', 'true');
        Observer.Expect('f9', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure Boolean_ToIntegerViaFormat()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        Ok: Boolean;
    begin
        Ok := Evaluate(I, Format(true, 0, 2));
        Observer.Observe('true-eval', Format(Ok) + '/' + Format(I));
        Ok := Evaluate(I, Format(false, 0, 2));
        Observer.Observe('false-eval', Format(Ok) + '/' + Format(I));
        Ok := Evaluate(I, Format(true, 0, 1));
        Observer.Observe('true-n1-eval', Format(Ok) + '/' + Format(I));
        Ok := Evaluate(I, Format(true));
        Observer.Observe('true-default-eval', Format(Ok));
        Observer.Expect('true-eval', 'Yes/1');
        Observer.Expect('false-eval', 'Yes/0');
        Observer.Expect('true-n1-eval', 'No/0');
        Observer.Expect('true-default-eval', 'No');
        Observer.Verify();
    end;
}
