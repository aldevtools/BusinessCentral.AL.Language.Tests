// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope. Evaluate into a Decimal of a text that starts with a comparison sign ('<300', '>300', '<=300', '>=300',
//   '<>300', '=300'), of a sign alone ('<'), of a sign and a space ('< 300'), of a range ('..300', '300..400') and of a text of
//   25 spaces, in the Boolean form and as a statement. Integers only, so no decimal or thousands separator is involved.
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82992 "Evaluate Decimal Compare Text"
// Probe: from al-runner issue 8219 (Evaluate of a comparison filter text into a Decimal). Such a text reaches Evaluate when
//   a filter expression is evaluated as a value (a mutation that drops the check for the sign produces it).
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - Each of the six texts with a sign and 300, and the 25 spaces, is rejected: the Boolean form answers false and
//     leaves the variable unchanged; the statement raises 'The value "<text>" can't be evaluated into type Decimal.' with code
//     Evaluate. Control: '300' gives 300 in both forms.
// Observe round: Evaluate_Decimal_SignAlone_SignSpace_Range ends with Observer.Finish() and fails on purpose; the next commit
//   asserts its readings.
// BC versions: 27, 28, 29 by CI
codeunit 82992 "Evaluate Decimal Compare Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryStatement(var D: Decimal; T: Text)
    begin
        Evaluate(D, T);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Name: Text; T: Text)
    var
        D: Decimal;
        Ok: Boolean;
    begin
        D := 7;
        Ok := Evaluate(D, T);
        Observer.Observe(Name + '|bool', Format(Ok) + ' d=' + Format(D));
        D := 7;
        ClearLastError();
        if TryStatement(D, T) then
            Observer.Observe(Name + '|stmt', 'ok d=' + Format(D))
        else
            Observer.ObserveError(Name + '|stmt');
    end;

    local procedure Rejected(var Observer: Codeunit "Probe Observer"; Name: Text; T: Text)
    begin
        Run(Observer, Name, T);
        Observer.Expect(Name + '|bool', 'No d=7');
        Observer.Expect(Name + '|stmt|text', 'The value "' + T + '" can''t be evaluated into type Decimal.');
        Observer.Expect(Name + '|stmt|code', 'Evaluate');
    end;

    [Test]
    procedure Evaluate_Decimal_ComparisonSigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Rejected(Observer, 'lt', '<300');
        Rejected(Observer, 'gt', '>300');
        Rejected(Observer, 'le', '<=300');
        Rejected(Observer, 'ge', '>=300');
        Rejected(Observer, 'ne', '<>300');
        Rejected(Observer, 'eq', '=300');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Decimal_TwentyFiveSpaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Rejected(Observer, 'sp25', PadStr('', 25, ' '));
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Decimal_PlainInteger_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'plain', '300');
        Observer.Expect('plain|bool', 'Yes d=300');
        Observer.Expect('plain|stmt', 'ok d=300');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Decimal_SignAlone_SignSpace_Range()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'lt alone', '<');
        Run(Observer, 'lt space', '< 300');
        Run(Observer, 'range to', '..300');
        Run(Observer, 'range from to', '300..400');
        Observer.Finish();
    end;
}
