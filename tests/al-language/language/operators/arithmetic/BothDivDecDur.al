// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400); LT DMR Src (table 50485)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the result type of div with both operands from sources that are not local variables (Decimal, Duration).
// Source pairs (left, right): table field and call result, call result and table field, parameter and global, var parameter and array element, array element and table field, field and field of another record variable. Values: left and right 7 and 2, a Decimal 7.5 on the left; the Variant V receives the result (type and value); the zero divisor on the first source pair.
codeunit 66726 "LT DMR Both Div DecDur"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GR: Duration;

    local procedure CallDec(Value: Decimal): Decimal
    begin
        exit(Value);
    end;

    local procedure CallDur(Value: Duration): Duration
    begin
        exit(Value);
    end;

    local procedure ParamGlobal(l: Decimal): Variant
    var
        V: Variant;
    begin
        V := l div GR;
        exit(V);
    end;

    local procedure VarParamArray(var l: Decimal; r: Duration): Variant
    var
        Arr: array[2] of Duration;
        V: Variant;
    begin
        Arr[2] := r;
        V := l div Arr[2];
        exit(V);
    end;

    [Test]
    procedure Div_FieldCall()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
    begin
        Rec.Dec := 7;
        V := Rec.Dec div CallDur(2);
        Observer.Observe('L7 R2', Kind.Describe(V));
        Rec.Dec := 7.5;
        V := Rec.Dec div CallDur(2);
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|3|3');
        Observer.Expect('L7.5 R2', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_CallField()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
    begin
        Rec.Dur := 2;
        V := CallDec(7) div Rec.Dur;
        Observer.Observe('L7 R2', Kind.Describe(V));
        Rec.Dur := 2;
        V := CallDec(7.5) div Rec.Dur;
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|3|3');
        Observer.Expect('L7.5 R2', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamGlobal()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
    begin
        GR := 2;
        V := ParamGlobal(7);
        Observer.Observe('L7 R2', Kind.Describe(V));
        GR := 2;
        V := ParamGlobal(7.5);
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|3|3');
        Observer.Expect('L7.5 R2', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_VarParamArray()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        a: Decimal;
    begin
        a := 7;
        V := VarParamArray(a, 2);
        Observer.Observe('L7 R2', Kind.Describe(V));
        a := 7.5;
        V := VarParamArray(a, 2);
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|3|3');
        Observer.Expect('L7.5 R2', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ArrayField()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
        Arr: array[2] of Decimal;
    begin
        Arr[2] := 7;
        Rec.Dur := 2;
        V := Arr[2] div Rec.Dur;
        Observer.Observe('L7 R2', Kind.Describe(V));
        Arr[2] := 7.5;
        Rec.Dur := 2;
        V := Arr[2] div Rec.Dur;
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|3|3');
        Observer.Expect('L7.5 R2', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_FieldField2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
        Rec2: Record "LT DMR Src";
    begin
        Rec.Dec := 7;
        Rec2.Dur := 2;
        V := Rec.Dec div Rec2.Dur;
        Observer.Observe('L7 R2', Kind.Describe(V));
        Rec.Dec := 7.5;
        Rec2.Dur := 2;
        V := Rec.Dec div Rec2.Dur;
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|3|3');
        Observer.Expect('L7.5 R2', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_FieldCall_Zero()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Rec: Record "LT DMR Src";
    begin
        Rec.Dec := 7;
        asserterror V := Rec.Dec div CallDur(0);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;
}
