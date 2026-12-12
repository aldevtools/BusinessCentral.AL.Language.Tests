// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158); LT DMR Src (table 66218)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux). The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): the operand SOURCE of the types and states the other Sources files do not cover.
// Measured on BC 27.5, 28.5 and 29.0, the same on all three: the result type and value of each cell are the ones the same pair gives with local variables (files Div*.al, Mod*.al in this folder); the source never changes them.
// This file: the source operand is a Byte and the other operand a Integer local variable. The source is on the left (7, partner 2) and on the right (2, partner 7), from a table field (not for Byte and Char: no table field type, must-not-compile case 5306), a procedure parameter by value, a var parameter, a global variable, a procedure call result and an array element; the Variant V receives the result (type and value).
// Also per source: the source as a zero divisor on the right (asserterror: text and code of the error).
codeunit 66250 "LT DMR Src Mod ByteInt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GByte: Byte;

    local procedure ViaValueLeftByteInt(s: Byte; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s mod o;
        exit(V);
    end;

    local procedure ViaVarLeftByteInt(var s: Byte; o: Integer): Variant
    var
        V: Variant;
    begin
        V := s mod o;
        exit(V);
    end;

    local procedure ViaValueRightByteInt(s: Byte; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o mod s;
        exit(V);
    end;

    local procedure ViaVarRightByteInt(var s: Byte; o: Integer): Variant
    var
        V: Variant;
    begin
        V := o mod s;
        exit(V);
    end;

    local procedure CallByte(Value: Byte): Byte
    begin
        exit(Value);
    end;

    [Test]
    procedure Mod_ParamVal_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 2;
        a := 7;
        V := ViaValueLeftByteInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVal_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 7;
        a := 2;
        V := ViaValueRightByteInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVar_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 2;
        a := 7;
        V := ViaVarLeftByteInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVar_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 7;
        a := 2;
        V := ViaVarRightByteInt(a, o);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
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
        GByte := 7;
        V := GByte mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Global_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GByte := 2;
        V := o mod GByte;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Call_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 2;
        a := 7;
        V := CallByte(a) mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Call_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 7;
        a := 2;
        V := o mod CallByte(a);
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Array_Left()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Byte;
    begin
        o := 2;
        arr[2] := 7;
        V := arr[2] mod o;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Array_Right()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Byte;
    begin
        o := 7;
        arr[2] := 2;
        V := o mod arr[2];
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVal_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaValueRightByteInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ParamVar_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 7;
        a := 0;
        asserterror V := ViaVarRightByteInt(a, o);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Global_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
    begin
        o := 7;
        GByte := 0;
        asserterror V := o mod GByte;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Call_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        a: Byte;
    begin
        o := 7;
        a := 0;
        asserterror V := o mod CallByte(a);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Array_RightZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        o: Integer;
        V: Variant;
        arr: array[3] of Byte;
    begin
        o := 7;
        arr[2] := 0;
        asserterror V := o mod arr[2];
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;
}
