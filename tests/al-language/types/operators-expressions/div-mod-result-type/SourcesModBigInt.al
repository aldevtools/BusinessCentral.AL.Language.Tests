// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400); LT DMR Src (table 50485)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE. The pairs of the other files in this folder use local variables and literals;
// this file puts one operand of `mod` into each other source: a table field, a procedure parameter by value, a var parameter, a global variable, a procedure call result and an array element.
// This file: left operand BigInteger, right operand Integer; every source on the left (the right operand is a local variable) and on the right (the left operand is a local variable); the Variant V receives the result.
codeunit 50498 "LT DMR Src Mod BigInt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GBig: BigInteger;
        GInt: Integer;

    local procedure ViaValueLeft(s: BigInteger): Variant
    var
        o: Integer;
        V: Variant;
    begin
        o := 2;
        V := s mod o;
        exit(V);
    end;

    local procedure ViaVarLeft(var s: BigInteger): Variant
    var
        o: Integer;
        V: Variant;
    begin
        o := 2;
        V := s mod o;
        exit(V);
    end;

    local procedure ViaValueRight(s: Integer): Variant
    var
        o: BigInteger;
        V: Variant;
    begin
        o := 7;
        V := o mod s;
        exit(V);
    end;

    local procedure ViaVarRight(var s: Integer): Variant
    var
        o: BigInteger;
        V: Variant;
    begin
        o := 7;
        V := o mod s;
        exit(V);
    end;

    local procedure CallBig(Value: BigInteger): BigInteger
    begin
        exit(Value);
    end;

    local procedure CallInt(Value: Integer): Integer
    begin
        exit(Value);
    end;

    [Test]
    procedure Mod_Field_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 2;
        Src.Big := 7;
        V := Src.Big mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Field_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Int := 2;
        V := o mod Src.Int;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVal_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 2;
        V := ViaValueLeft(7);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVal_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
    begin
        o := 7;
        V := ViaValueRight(2);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVar_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        s: BigInteger;
    begin
        o := 2;
        s := 7;
        V := ViaVarLeft(s);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVar_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
        s: Integer;
    begin
        o := 7;
        s := 2;
        V := ViaVarRight(s);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Global_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 2;
        GBig := 7;
        V := GBig mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Global_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
    begin
        o := 7;
        GInt := 2;
        V := o mod GInt;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Call_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 2;
        V := CallBig(7) mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Call_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
    begin
        o := 7;
        V := o mod CallInt(2);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Array_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of BigInteger;
    begin
        o := 2;
        arr[2] := 7;
        V := arr[2] mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Array_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: BigInteger;
        V: Variant;
        arr: array[3] of Integer;
    begin
        o := 7;
        arr[2] := 2;
        V := o mod arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;
}
