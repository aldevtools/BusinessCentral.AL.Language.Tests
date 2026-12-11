// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400); LT DMR Src (table 50485)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE. The pairs of the other files in this folder use local variables and literals;
// this file puts one operand of `div` into each other source: a table field, a procedure parameter by value, a var parameter, a global variable, a procedure call result and an array element.
// This file: left operand Decimal, right operand BigInteger; every source on the left (the right operand is a local variable) and on the right (the left operand is a local variable); the Variant V receives the result.
codeunit 50490 "LT DMR Src Div DecBig"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GDec: Decimal;
        GBig: BigInteger;

    local procedure ViaValueLeft(s: Decimal): Variant
    var
        o: BigInteger;
        V: Variant;
    begin
        o := 2;
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeft(var s: Decimal): Variant
    var
        o: BigInteger;
        V: Variant;
    begin
        o := 2;
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRight(s: BigInteger): Variant
    var
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRight(var s: BigInteger): Variant
    var
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        V := o div s;
        exit(V);
    end;

    local procedure CallDec(Value: Decimal): Decimal
    begin
        exit(Value);
    end;

    local procedure CallBig(Value: BigInteger): BigInteger
    begin
        exit(Value);
    end;

    [Test]
    procedure Div_Field_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 2;
        Src.Dec := 7;
        V := Src.Dec div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Field_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Big := 2;
        V := o div Src.Big;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
    begin
        o := 2;
        V := ViaValueLeft(7);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        V := ViaValueRight(2);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
        s: Decimal;
    begin
        o := 2;
        s := 7;
        V := ViaVarLeft(s);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        s: BigInteger;
    begin
        o := 7;
        s := 2;
        V := ViaVarRight(s);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
    begin
        o := 2;
        GDec := 7;
        V := GDec div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        GBig := 2;
        V := o div GBig;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
    begin
        o := 2;
        V := CallDec(7) div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        V := o div CallBig(2);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
        arr: array[3] of Decimal;
    begin
        o := 2;
        arr[2] := 7;
        V := arr[2] div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        arr: array[3] of BigInteger;
    begin
        o := 7;
        arr[2] := 2;
        V := o div arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;
}
