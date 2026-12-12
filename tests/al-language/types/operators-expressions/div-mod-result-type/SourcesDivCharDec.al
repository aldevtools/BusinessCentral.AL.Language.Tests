// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158); LT DMR Src (table 66218)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE of the types and states the other Sources files do not cover.
// Measured on BC 27.5, 28.5 and 29.0, the same on all three: the result type and value of each cell are the ones the same pair gives with local variables (files Div*.al, Mod*.al in this folder); the source never changes them.
// This file: the source operand is a Char and the other operand a Decimal local variable. The source is on the left (7, partner 2) and on the right (2, partner 7), from a table field (not for Byte and Char: no table field type, must-not-compile case 5306), a procedure parameter by value, a var parameter, a global variable, a procedure call result and an array element; the Variant V receives the result (type and value).
// Also per source: the source as a zero divisor on the right (asserterror: text and code of the error), and a non-integral Decimal partner (2.5 on the right of the source, 7.5 on its left).
codeunit 66240 "LT DMR Src Div CharDec"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GChar: Char;

    local procedure ViaValueLeftCharDec(s: Char; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaVarLeftCharDec(var s: Char; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := s div o;
        exit(V);
    end;

    local procedure ViaValueRightCharDec(s: Char; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure ViaVarRightCharDec(var s: Char; o: Decimal): Variant
    var
        V: Variant;
    begin
        V := o div s;
        exit(V);
    end;

    local procedure CallChar(Value: Char): Char
    begin
        exit(Value);
    end;

    [Test]
    procedure Div_ParamVal_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 2;
        a := 7;
        V := ViaValueLeftCharDec(a, o);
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
        a: Char;
    begin
        o := 7;
        a := 2;
        V := ViaValueRightCharDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 2;
        a := 7;
        V := ViaVarLeftCharDec(a, o);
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
        a: Char;
    begin
        o := 7;
        a := 2;
        V := ViaVarRightCharDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 2;
        GChar := 7;
        V := GChar div o;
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
        GChar := 2;
        V := o div GChar;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 2;
        a := 7;
        V := CallChar(a) div o;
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
        a: Char;
    begin
        o := 7;
        a := 2;
        V := o div CallChar(a);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        arr: array[3] of Char;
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
        arr: array[3] of Char;
    begin
        o := 7;
        arr[2] := 2;
        V := o div arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightCharDec(a, o);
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
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightCharDec(a, o);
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
        o: Decimal;
        V: Variant;
    begin
        o := 7;
        GChar := 0;
        asserterror V := o div GChar;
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
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 7;
        a := 0;
        asserterror V := o div CallChar(a);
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
        o: Decimal;
        V: Variant;
        arr: array[3] of Char;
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
    procedure Div_ParamVal_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 2.5;
        a := 7;
        V := ViaValueLeftCharDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVal_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 7.5;
        a := 2;
        V := ViaValueRightCharDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 2.5;
        a := 7;
        V := ViaVarLeftCharDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Div_ParamVar_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 7.5;
        a := 2;
        V := ViaVarRightCharDec(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 2.5;
        GChar := 7;
        V := GChar div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Global_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
    begin
        o := 7.5;
        GChar := 2;
        V := o div GChar;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 2.5;
        a := 7;
        V := CallChar(a) div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Call_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        a: Char;
    begin
        o := 7.5;
        a := 2;
        V := o div CallChar(a);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_LeftFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        arr: array[3] of Char;
    begin
        o := 2.5;
        arr[2] := 7;
        V := arr[2] div o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|2|2');
        Observer.Verify();
    end;

    [Test]
    procedure Div_Array_RightFrac()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Decimal;
        V: Variant;
        arr: array[3] of Char;
    begin
        o := 7.5;
        arr[2] := 2;
        V := o div arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3|3');
        Observer.Verify();
    end;
}
