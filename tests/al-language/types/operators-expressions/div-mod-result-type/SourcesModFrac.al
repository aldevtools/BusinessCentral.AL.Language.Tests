// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158); LT DMR Src (table 66218)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE of the types and states the other Sources files do not cover.
// Measured on BC 27.5, 28.5 and 29.0, the same on all three: the result type and value of each cell are the ones the same pair gives with local variables (files Div*.al, Mod*.al in this folder); the source never changes them.
// This file: a non-integral Decimal source. The Decimal is 7.5 on the left (partner 2) and 2.5 on the right (partner 7); the partner is a local Integer (prefix I) or a local Decimal (prefix D); every source of the other Sources files; the Variant V receives the result (type and value).
codeunit 66257 "LT DMR Src Mod Frac"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GDec: Decimal;

    local procedure ViaValueLeftDecInt(s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s mod o;
        exit(V);
    end;

    local procedure ViaVarLeftDecInt(var s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s mod o;
        exit(V);
    end;

    local procedure ViaValueRightDecInt(s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o mod s;
        exit(V);
    end;

    local procedure ViaVarRightDecInt(var s: Decimal; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o mod s;
        exit(V);
    end;

    local procedure ViaValueLeftDecDec(s: Decimal; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := s mod o;
        exit(V);
    end;

    local procedure ViaVarLeftDecDec(var s: Decimal; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := s mod o;
        exit(V);
    end;

    local procedure ViaValueRightDecDec(s: Decimal; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := o mod s;
        exit(V);
    end;

    local procedure ViaVarRightDecDec(var s: Decimal; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := o mod s;
        exit(V);
    end;

    local procedure CallDec(Value: Decimal): Decimal
    begin
        exit(Value);
    end;

    [Test]
    procedure Mod_I_Field_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 2;
        Src.Dec := 7.5;
        V := Src.Dec mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Field_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Dec := 2.5;
        V := o mod Src.Dec;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_ParamVal_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 2;
        a := 7.5;
        V := ViaValueLeftDecInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_ParamVal_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 2.5;
        V := ViaValueRightDecInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_ParamVar_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 2;
        a := 7.5;
        V := ViaVarLeftDecInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_ParamVar_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 2.5;
        V := ViaVarRightDecInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Global_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 2;
        GDec := 7.5;
        V := GDec mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Global_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GDec := 2.5;
        V := o mod GDec;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Call_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 2;
        a := 7.5;
        V := CallDec(a) mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Call_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 2.5;
        V := o mod CallDec(a);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Array_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Decimal;
    begin
        o := 2;
        arr[2] := 7.5;
        V := arr[2] mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I_Array_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Decimal;
    begin
        o := 7;
        arr[2] := 2.5;
        V := o mod arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Field_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 2;
        Src.Dec := 7.5;
        V := Src.Dec mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Field_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Dec := 2.5;
        V := o mod Src.Dec;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_ParamVal_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Decimal;
    begin
        o := 2;
        a := 7.5;
        V := ViaValueLeftDecDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_ParamVal_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 2.5;
        V := ViaValueRightDecDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_ParamVar_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Decimal;
    begin
        o := 2;
        a := 7.5;
        V := ViaVarLeftDecDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_ParamVar_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 2.5;
        V := ViaVarRightDecDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Global_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 2;
        GDec := 7.5;
        V := GDec mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Global_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        GDec := 2.5;
        V := o mod GDec;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Call_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Decimal;
    begin
        o := 2;
        a := 7.5;
        V := CallDec(a) mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Call_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Decimal;
    begin
        o := 7;
        a := 2.5;
        V := o mod CallDec(a);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Array_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        arr: array[3] of Decimal;
    begin
        o := 2;
        arr[2] := 7.5;
        V := arr[2] mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_D_Array_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        arr: array[3] of Decimal;
    begin
        o := 7;
        arr[2] := 2.5;
        V := o mod arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;
}
