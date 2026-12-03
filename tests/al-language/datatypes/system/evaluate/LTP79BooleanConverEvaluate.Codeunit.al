// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/boolean/boolean-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own codeunit 73943
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Boolean and BigInteger/Integer/Option through Evaluate and Format numbers 0-9 (direct conversions that do not compile are must-not-compile cases)
// BC versions: 29 (27 and 28 by CI)

codeunit 57049 "LT P79 Boolean Conver Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryEvalBool(Txt: Text; var R: Text)
    var
        B: Boolean;
    begin
        B := true;
        if Evaluate(B, Txt) then
            R := 'ok/' + Format(B, 0, 2)
        else
            R := 'false/' + Format(B, 0, 2);
    end;

    local procedure EB(Txt: Text): Text
    var
        R: Text;
    begin
        if TryEvalBool(Txt, R) then
            exit(R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Boolean_EvaluateFromText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0', EB('0'));
        Observer.Observe('1', EB('1'));
        Observer.Observe('2', EB('2'));
        Observer.Observe('-1', EB('-1'));
        Observer.Observe('true', EB('true'));
        Observer.Observe('TRUE', EB('TRUE'));
        Observer.Observe('false', EB('false'));
        Observer.Observe('yes', EB('yes'));
        Observer.Observe('no', EB('no'));
        Observer.Observe('Yes', EB('Yes'));
        Observer.Observe('Ja', EB('Ja'));
        Observer.Observe('empty', EB(''));
        Observer.Observe('space-1', EB(' 1'));
        Observer.Observe('big', EB('4294967296'));
        Observer.Observe('1.0', EB('1.0'));
        Observer.Observe('x', EB('x'));
        Observer.Expect('0', 'ok/0');
        Observer.Expect('1', 'ok/1');
        Observer.Expect('2', 'false/1');
        Observer.Expect('-1', 'false/1');
        Observer.Expect('true', 'ok/1');
        Observer.Expect('TRUE', 'ok/1');
        Observer.Expect('false', 'ok/0');
        Observer.Expect('yes', 'ok/1');
        Observer.Expect('no', 'ok/0');
        Observer.Expect('Yes', 'ok/1');
        Observer.Expect('Ja', 'false/1');
        Observer.Expect('empty', 'false/1');
        Observer.Expect('space-1', 'ok/1');
        Observer.Expect('big', 'false/1');
        Observer.Expect('1.0', 'ok/1');
        Observer.Expect('x', 'false/1');
        Observer.Verify();
    end;

    [Test]
    procedure Boolean_EvaluateFromBigIntegerText()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigInteger;
    begin
        Evaluate(Big, '0');
        Observer.Observe('0', EB(Format(Big)));
        Evaluate(Big, '1');
        Observer.Observe('1', EB(Format(Big)));
        Evaluate(Big, '5');
        Observer.Observe('5', EB(Format(Big)));
        Evaluate(Big, '-1');
        Observer.Observe('-1', EB(Format(Big, 0, 2)));
        Evaluate(Big, '9223372036854775807');
        Observer.Observe('max', EB(Format(Big, 0, 2)));
        Observer.Expect('0', 'ok/0');
        Observer.Expect('1', 'ok/1');
        Observer.Expect('5', 'false/1');
        Observer.Expect('-1', 'false/1');
        Observer.Expect('max', 'false/1');
        Observer.Verify();
    end;
}
