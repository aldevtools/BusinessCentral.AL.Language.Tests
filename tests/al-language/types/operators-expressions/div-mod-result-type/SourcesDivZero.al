// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158); LT DMR Src (table 66218)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE of the types and states the other Sources files do not cover.
// Measured on BC 27.5, 28.5 and 29.0, the same on all three: the result type and value of each cell are the ones the same pair gives with local variables (files Div*.al, Mod*.al in this folder); the source never changes them.
// This file: the source of the zero divisor. The earlier Sources files give each source the value 2; here the source is the right operand with the value 0 (the left operand a local Integer 7), for an Integer, a Decimal, a BigInteger and an Enum source, from each of the six sources. Every cell raises DivideByZero.
codeunit 66243 "LT DMR Src Div Zero"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GInt: Integer;
        GDec: Decimal;
        GBig: BigInteger;
        GEnum: Enum "LT DMR Enum";

    local procedure ViaValueLeftIntInt(s: Integer; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeftIntInt(var s: Integer; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRightIntInt(s: Integer; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRightIntInt(var s: Integer; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaValueLeftDecInt(s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeftDecInt(var s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRightDecInt(s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRightDecInt(var s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaValueLeftBigInt(s: BigInteger; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeftBigInt(var s: BigInteger; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRightBigInt(s: BigInteger; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRightBigInt(var s: BigInteger; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaValueLeftEnumInt(s: Enum "LT DMR Enum"; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeftEnumInt(var s: Enum "LT DMR Enum"; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRightEnumInt(s: Enum "LT DMR Enum"; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRightEnumInt(var s: Enum "LT DMR Enum"; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure CallBig(Value: BigInteger): BigInteger
    begin
        exit(Value);
    end;

    local procedure CallDec(Value: Decimal): Decimal
    begin
        exit(Value);
    end;

    local procedure CallEnum(Value: Enum "LT DMR Enum"): Enum "LT DMR Enum"
    begin
        exit(Value);
    end;

    local procedure CallInt(Value: Integer): Integer
    begin
        exit(Value);
    end;

    [Test]
    procedure Div_Int_Field_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Int := 0;
        asserterror V := o div Src.Int;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Int_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Integer;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightIntInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Int_ParamVar_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Integer;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightIntInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Int_Global_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GInt := 0;
        asserterror V := o div GInt;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Int_Call_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Integer;
    begin
        o := 7;
        a := 0;
        asserterror V := o div CallInt(a);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Int_Array_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Integer;
    begin
        o := 7;
        arr[2] := 0;
        asserterror V := o div arr[2];
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Dec_Field_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Dec := 0;
        asserterror V := o div Src.Dec;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Dec_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightDecInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Dec_ParamVar_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightDecInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Dec_Global_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GDec := 0;
        asserterror V := o div GDec;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Dec_Call_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 0;
        asserterror V := o div CallDec(a);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Dec_Array_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Decimal;
    begin
        o := 7;
        arr[2] := 0;
        asserterror V := o div arr[2];
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Big_Field_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Big := 0;
        asserterror V := o div Src.Big;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Big_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: BigInteger;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightBigInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Big_ParamVar_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: BigInteger;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightBigInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Big_Global_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GBig := 0;
        asserterror V := o div GBig;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Big_Call_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: BigInteger;
    begin
        o := 7;
        a := 0;
        asserterror V := o div CallBig(a);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Big_Array_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of BigInteger;
    begin
        o := 7;
        arr[2] := 0;
        asserterror V := o div arr[2];
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Enum_Field_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Kind := 0;
        asserterror V := o div Src.Kind;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Enum_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Enum "LT DMR Enum";
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightEnumInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Enum_ParamVar_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Enum "LT DMR Enum";
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightEnumInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Enum_Global_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GEnum := 0;
        asserterror V := o div GEnum;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Enum_Call_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Enum "LT DMR Enum";
    begin
        o := 7;
        a := 0;
        asserterror V := o div CallEnum(a);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Enum_Array_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Enum "LT DMR Enum";
    begin
        o := 7;
        arr[2] := 0;
        asserterror V := o div arr[2];
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;
}
