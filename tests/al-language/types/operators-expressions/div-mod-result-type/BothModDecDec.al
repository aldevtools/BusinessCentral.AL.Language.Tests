// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158); LT DMR Src (table 66218)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the result type of mod with both operands from sources that are not local variables (Decimal, Decimal).
// Source pairs (left, right): table field and call result, call result and table field, parameter and global, var parameter and array element, array element and table field, field and field of another record variable. Values: left and right 7 and 2, a Decimal 7.5 on the left, a Decimal 2.5 on the right; the Variant V receives the result (type and value); the zero divisor on the first source pair.
codeunit 66281 "LT DMR Both Mod DecDec"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GR: Decimal;

    local procedure CallDec(Value: Decimal): Decimal
    begin
        exit(Value);
    end;

    local procedure ParamGlobal(l: Decimal): Variant
    var
        V: Variant;
    begin
        V := l mod GR;
        exit(V);
    end;

    local procedure VarParamArray(var l: Decimal; r: Decimal): Variant
    var
        Arr: array[2] of Decimal;
        V: Variant;
    begin
        Arr[2] := r;
        V := l mod Arr[2];
        exit(V);
    end;

    [Test]
    procedure Mod_FieldCall()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
    begin
        Rec.Dec := 7;
        V := Rec.Dec mod CallDec(2);
        Observer.Observe('L7 R2', Kind.Describe(V));
        Rec.Dec := 7.5;
        V := Rec.Dec mod CallDec(2);
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Rec.Dec := 7;
        V := Rec.Dec mod CallDec(2.5);
        Observer.Observe('L7 R2.5', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|1|1');
        Observer.Expect('L7.5 R2', 'Decimal,|1.5|1.5');
        Observer.Expect('L7 R2.5', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_CallField()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
    begin
        Rec.Dec := 2;
        V := CallDec(7) mod Rec.Dec;
        Observer.Observe('L7 R2', Kind.Describe(V));
        Rec.Dec := 2;
        V := CallDec(7.5) mod Rec.Dec;
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Rec.Dec := 2.5;
        V := CallDec(7) mod Rec.Dec;
        Observer.Observe('L7 R2.5', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|1|1');
        Observer.Expect('L7.5 R2', 'Decimal,|1.5|1.5');
        Observer.Expect('L7 R2.5', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamGlobal()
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
        GR := 2.5;
        V := ParamGlobal(7);
        Observer.Observe('L7 R2.5', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|1|1');
        Observer.Expect('L7.5 R2', 'Decimal,|1.5|1.5');
        Observer.Expect('L7 R2.5', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_VarParamArray()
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
        a := 7;
        V := VarParamArray(a, 2.5);
        Observer.Observe('L7 R2.5', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|1|1');
        Observer.Expect('L7.5 R2', 'Decimal,|1.5|1.5');
        Observer.Expect('L7 R2.5', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ArrayField()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
        Arr: array[2] of Decimal;
    begin
        Arr[2] := 7;
        Rec.Dec := 2;
        V := Arr[2] mod Rec.Dec;
        Observer.Observe('L7 R2', Kind.Describe(V));
        Arr[2] := 7.5;
        Rec.Dec := 2;
        V := Arr[2] mod Rec.Dec;
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Arr[2] := 7;
        Rec.Dec := 2.5;
        V := Arr[2] mod Rec.Dec;
        Observer.Observe('L7 R2.5', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|1|1');
        Observer.Expect('L7.5 R2', 'Decimal,|1.5|1.5');
        Observer.Expect('L7 R2.5', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_FieldField2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Kind: Codeunit "LT DMR Kind";
        Rec: Record "LT DMR Src";
        Rec2: Record "LT DMR Src";
    begin
        Rec.Dec := 7;
        Rec2.Dec := 2;
        V := Rec.Dec mod Rec2.Dec;
        Observer.Observe('L7 R2', Kind.Describe(V));
        Rec.Dec := 7.5;
        Rec2.Dec := 2;
        V := Rec.Dec mod Rec2.Dec;
        Observer.Observe('L7.5 R2', Kind.Describe(V));
        Rec.Dec := 7;
        Rec2.Dec := 2.5;
        V := Rec.Dec mod Rec2.Dec;
        Observer.Observe('L7 R2.5', Kind.Describe(V));
        Observer.Expect('L7 R2', 'Decimal,|1|1');
        Observer.Expect('L7.5 R2', 'Decimal,|1.5|1.5');
        Observer.Expect('L7 R2.5', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_FieldCall_Zero()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Rec: Record "LT DMR Src";
    begin
        Rec.Dec := 7;
        asserterror V := Rec.Dec mod CallDec(0);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;
}
