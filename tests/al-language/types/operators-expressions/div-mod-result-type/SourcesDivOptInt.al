// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158); LT DMR Src (table 66218)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE of the types and states the other Sources files do not cover.
// Measured on BC 27.5, 28.5 and 29.0, the same on all three: the result type and value of each cell are the ones the same pair gives with local variables (files Div*.al, Mod*.al in this folder); the source never changes them.
// This file: the source operand is a Option and the other operand a Integer local variable. The source is on the left (7, partner 2) and on the right (2, partner 7), from a table field, a procedure parameter by value, a var parameter, a global variable, a procedure call result and an array element; the Variant V receives the result (type and value).
// Also per source: the source as a zero divisor on the right (asserterror: text and code of the error).
codeunit 66241 "LT DMR Src Div OptInt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GOpt: Option A,B,C,D,E,F,G,H;

    local procedure ViaValueLeftOptInt(s: Option A,B,C,D,E,F,G,H; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeftOptInt(var s: Option A,B,C,D,E,F,G,H; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRightOptInt(s: Option A,B,C,D,E,F,G,H; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRightOptInt(var s: Option A,B,C,D,E,F,G,H; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure CallOpt(Value: Option A,B,C,D,E,F,G,H): Option A,B,C,D,E,F,G,H
    begin
        exit(Value);
    end;

    [Test]
    procedure Div_Field_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 2;
        Src.Opt := 7;
        V := Src.Opt div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Field_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Opt := 2;
        V := o div Src.Opt;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 2;
        a := 7;
        V := ViaValueLeftOptInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        a := 2;
        V := ViaValueRightOptInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 2;
        a := 7;
        V := ViaVarLeftOptInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        a := 2;
        V := ViaVarRightOptInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 2;
        GOpt := 7;
        V := GOpt div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GOpt := 2;
        V := o div GOpt;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 2;
        a := 7;
        V := CallOpt(a) div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        a := 2;
        V := o div CallOpt(a);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Option A,B,C,D,E,F,G,H;
    begin
        o := 2;
        arr[2] := 7;
        V := arr[2] div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        arr[2] := 2;
        V := o div arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Field_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        Src: Record "LT DMR Src" temporary;
    begin
        o := 7;
        Src.Opt := 0;
        asserterror V := o div Src.Opt;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightOptInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightOptInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GOpt := 0;
        asserterror V := o div GOpt;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Option A,B,C,D,E,F,G,H;
    begin
        o := 7;
        a := 0;
        asserterror V := o div CallOpt(a);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Option A,B,C,D,E,F,G,H;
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
