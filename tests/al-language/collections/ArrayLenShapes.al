// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-arraylen-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// ArrayLen(Array, Dimension) with a runtime dimension, for the array shapes and dimension types that ArrayLenRuntimeDim.al does not cover (al-runner issue 10152).
// Array parameters: ArrayLen reports the shape of the array the CALLER passed, not the declared shape of the parameter. A 'var' or value parameter declared
//   array[3, 4] called with array[3, 4], array[4, 3] or array[2, 6] gives 3/4, 4/3 and 2/6 for dimensions 1 and 2; dimension 0 and 3 raise
//   "outside of the permitted range ... from 1 to 2". A constant dimension in the callee gives the same values and errors as a runtime dimension.
//   A parameter array[2, 3, 4] called with array[2, 3, 4] or array[4, 3, 2] behaves the same way (dimensions 1 to 3, 0 and 4 raise). A one-dimensional array
//   passed to a two-dimensional parameter does not compile (must-not-compile case 3962).
// Procedure results: a procedure that returns array[3] of Integer or array[3, 4] of Integer can be the array argument; runtime and constant dimensions
//   give the length (3; 3 and 4) or raise with the range of the returned array (1 to 1; 1 to 2).
// Dimension type: Integer, BigInteger, Char, Option and Enum values are taken as their integer value (an Enum gives AL0603, a warning). A BigInteger outside
//   the Integer range raises ConversionCast ("Overflow under conversion of System.Int64 value .. to System.Int32."). A Decimal is accepted only when it holds
//   a whole number (2 gives 4, 3 raises the range error); 2.5, 1.5, 3.5, 0.5, 2.4, 2.6 and -0.5 raise ConversionCast ("Overflow under conversion of
//   Microsoft.Dynamics.Nav.Runtime.Decimal18 value .. to System.Int32."), no rounding. The constant 2.0 gives 4 and 2.5 raises the same error. A Boolean or
//   a Text dimension does not compile (must-not-compile case 3961).
// BC versions: 27, 28, 29 (identical on all three)

enum 97953 "LT ArrayLen Dim Enum"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
    value(3; Three) { }
}

codeunit 97952 "LT ArrayLen Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayLen_Param2D_Var_SameShape()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVar2D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVar2D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVar2D(A, D)));
        D := 3;
        asserterror Observer.Observe('rt d3', Format(RtVar2D(A, D)));
        Observer.ObserveError('rt d3');
        asserterror Observer.Observe('const d0', Format(CVar2D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVar2D(A, 1)));
        Observer.Observe('const d2', Format(CVar2D(A, 2)));
        asserterror Observer.Observe('const d3', Format(CVar2D(A, 3)));
        Observer.ObserveError('const d3');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Var_Transposed()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVar2D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVar2D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVar2D(A, D)));
        D := 3;
        asserterror Observer.Observe('rt d3', Format(RtVar2D(A, D)));
        Observer.ObserveError('rt d3');
        asserterror Observer.Observe('const d0', Format(CVar2D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVar2D(A, 1)));
        Observer.Observe('const d2', Format(CVar2D(A, 2)));
        asserterror Observer.Observe('const d3', Format(CVar2D(A, 3)));
        Observer.ObserveError('const d3');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Var_Reshaped()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVar2D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVar2D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVar2D(A, D)));
        D := 3;
        asserterror Observer.Observe('rt d3', Format(RtVar2D(A, D)));
        Observer.ObserveError('rt d3');
        asserterror Observer.Observe('const d0', Format(CVar2D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVar2D(A, 1)));
        Observer.Observe('const d2', Format(CVar2D(A, 2)));
        asserterror Observer.Observe('const d3', Format(CVar2D(A, 3)));
        Observer.ObserveError('const d3');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '6');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '6');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_SameShape()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVal2D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVal2D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVal2D(A, D)));
        D := 3;
        asserterror Observer.Observe('rt d3', Format(RtVal2D(A, D)));
        Observer.ObserveError('rt d3');
        asserterror Observer.Observe('const d0', Format(CVal2D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVal2D(A, 1)));
        Observer.Observe('const d2', Format(CVal2D(A, 2)));
        asserterror Observer.Observe('const d3', Format(CVal2D(A, 3)));
        Observer.ObserveError('const d3');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_Transposed()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVal2D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVal2D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVal2D(A, D)));
        D := 3;
        asserterror Observer.Observe('rt d3', Format(RtVal2D(A, D)));
        Observer.ObserveError('rt d3');
        asserterror Observer.Observe('const d0', Format(CVal2D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVal2D(A, 1)));
        Observer.Observe('const d2', Format(CVal2D(A, 2)));
        asserterror Observer.Observe('const d3', Format(CVal2D(A, 3)));
        Observer.ObserveError('const d3');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_Reshaped()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVal2D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVal2D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVal2D(A, D)));
        D := 3;
        asserterror Observer.Observe('rt d3', Format(RtVal2D(A, D)));
        Observer.ObserveError('rt d3');
        asserterror Observer.Observe('const d0', Format(CVal2D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVal2D(A, 1)));
        Observer.Observe('const d2', Format(CVal2D(A, 2)));
        asserterror Observer.Observe('const d3', Format(CVal2D(A, 3)));
        Observer.ObserveError('const d3');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '6');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '6');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_SameShape()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVar3D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVar3D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVar3D(A, D)));
        D := 3;
        Observer.Observe('rt d3', Format(RtVar3D(A, D)));
        D := 4;
        asserterror Observer.Observe('rt d4', Format(RtVar3D(A, D)));
        Observer.ObserveError('rt d4');
        asserterror Observer.Observe('const d0', Format(CVar3D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVar3D(A, 1)));
        Observer.Observe('const d2', Format(CVar3D(A, 2)));
        Observer.Observe('const d3', Format(CVar3D(A, 3)));
        asserterror Observer.Observe('const d4', Format(CVar3D(A, 4)));
        Observer.ObserveError('const d4');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3', '4');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3', '4');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_Reshaped()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        D: Integer;
    begin
        D := 0;
        asserterror Observer.Observe('rt d0', Format(RtVar3D(A, D)));
        Observer.ObserveError('rt d0');
        D := 1;
        Observer.Observe('rt d1', Format(RtVar3D(A, D)));
        D := 2;
        Observer.Observe('rt d2', Format(RtVar3D(A, D)));
        D := 3;
        Observer.Observe('rt d3', Format(RtVar3D(A, D)));
        D := 4;
        asserterror Observer.Observe('rt d4', Format(RtVar3D(A, D)));
        Observer.ObserveError('rt d4');
        asserterror Observer.Observe('const d0', Format(CVar3D(A, 0)));
        Observer.ObserveError('const d0');
        Observer.Observe('const d1', Format(CVar3D(A, 1)));
        Observer.Observe('const d2', Format(CVar3D(A, 2)));
        Observer.Observe('const d3', Format(CVar3D(A, 3)));
        asserterror Observer.Observe('const d4', Format(CVar3D(A, 4)));
        Observer.ObserveError('const d4');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Result1D()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
    begin
        D := 1;
        Observer.Observe('rt d1', Format(ArrayLen(Res1(), D)));
        D := 2;
        asserterror Observer.Observe('rt d2', Format(ArrayLen(Res1(), D)));
        Observer.ObserveError('rt d2');
        D := 0;
        asserterror Observer.Observe('rt d0', Format(ArrayLen(Res1(), D)));
        Observer.ObserveError('rt d0');
        Observer.Observe('const d1', Format(ArrayLen(Res1(), 1)));
        asserterror Observer.Observe('const d2', Format(ArrayLen(Res1(), 2)));
        Observer.ObserveError('const d2');
        asserterror Observer.Observe('const d0', Format(ArrayLen(Res1(), 0)));
        Observer.ObserveError('const d0');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Result2D()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
    begin
        D := 1;
        Observer.Observe('rt d1', Format(ArrayLen(Res2(), D)));
        D := 2;
        Observer.Observe('rt d2', Format(ArrayLen(Res2(), D)));
        D := 0;
        asserterror Observer.Observe('rt d0', Format(ArrayLen(Res2(), D)));
        Observer.ObserveError('rt d0');
        Observer.Observe('const d1', Format(ArrayLen(Res2(), 1)));
        Observer.Observe('const d2', Format(ArrayLen(Res2(), 2)));
        asserterror Observer.Observe('const d0', Format(ArrayLen(Res2(), 0)));
        Observer.ObserveError('const d0');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimType_BigInteger()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        V: BigInteger;
    begin
        V := 0;
        asserterror Observer.Observe('v0', Format(ArrayLen(A, V)));
        Observer.ObserveError('v0');
        V := 1;
        Observer.Observe('v1', Format(ArrayLen(A, V)));
        V := 2;
        Observer.Observe('v2', Format(ArrayLen(A, V)));
        V := 3;
        asserterror Observer.Observe('v3', Format(ArrayLen(A, V)));
        Observer.ObserveError('v3');
        V := 4294967298L;
        asserterror Observer.Observe('v2^32+2', Format(ArrayLen(A, V)));
        Observer.ObserveError('v2^32+2');
        V := -4294967294L;
        asserterror Observer.Observe('v-2^32+2', Format(ArrayLen(A, V)));
        Observer.ObserveError('v-2^32+2');
        Observer.Observe('lit 2L', Format(ArrayLen(A, 2L)));
        Observer.Expect('v0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('v0|code', 'OutsidePermittedRange');
        Observer.Expect('v1', '3');
        Observer.Expect('v2', '4');
        Observer.Expect('v3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('v3|code', 'OutsidePermittedRange');
        Observer.Expect('v2^32+2|text', 'Overflow under conversion of System.Int64 value 4294967298 to System.Int32.');
        Observer.Expect('v2^32+2|code', 'ConversionCast');
        Observer.Expect('v-2^32+2|text', 'Overflow under conversion of System.Int64 value -4294967294 to System.Int32.');
        Observer.Expect('v-2^32+2|code', 'ConversionCast');
        Observer.Expect('lit 2L', '4');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimType_Char()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        V: Char;
    begin
        V := 0;
        asserterror Observer.Observe('v0', Format(ArrayLen(A, V)));
        Observer.ObserveError('v0');
        V := 1;
        Observer.Observe('v1', Format(ArrayLen(A, V)));
        V := 2;
        Observer.Observe('v2', Format(ArrayLen(A, V)));
        V := 3;
        asserterror Observer.Observe('v3', Format(ArrayLen(A, V)));
        Observer.ObserveError('v3');
        Observer.Expect('v0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('v0|code', 'OutsidePermittedRange');
        Observer.Expect('v1', '3');
        Observer.Expect('v2', '4');
        Observer.Expect('v3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('v3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimType_Option()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        V: Option Zero,One,Two,Three;
    begin
        V := V::Zero;
        asserterror Observer.Observe('Zero', Format(ArrayLen(A, V)));
        Observer.ObserveError('Zero');
        V := V::One;
        Observer.Observe('One', Format(ArrayLen(A, V)));
        V := V::Two;
        Observer.Observe('Two', Format(ArrayLen(A, V)));
        V := V::Three;
        asserterror Observer.Observe('Three', Format(ArrayLen(A, V)));
        Observer.ObserveError('Three');
        Observer.Expect('Zero|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('Zero|code', 'OutsidePermittedRange');
        Observer.Expect('One', '3');
        Observer.Expect('Two', '4');
        Observer.Expect('Three|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('Three|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimType_Enum()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        V: Enum "LT ArrayLen Dim Enum";
    begin
        V := V::Zero;
        asserterror Observer.Observe('Zero', Format(ArrayLen(A, V)));
        Observer.ObserveError('Zero');
        V := V::One;
        Observer.Observe('One', Format(ArrayLen(A, V)));
        V := V::Two;
        Observer.Observe('Two', Format(ArrayLen(A, V)));
        V := V::Three;
        asserterror Observer.Observe('Three', Format(ArrayLen(A, V)));
        Observer.ObserveError('Three');
        Observer.Observe('const Enum::Two', Format(ArrayLen(A, "LT ArrayLen Dim Enum"::Two)));
        Observer.Expect('Zero|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('Zero|code', 'OutsidePermittedRange');
        Observer.Expect('One', '3');
        Observer.Expect('Two', '4');
        Observer.Expect('Three|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('Three|code', 'OutsidePermittedRange');
        Observer.Expect('const Enum::Two', '4');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimType_Decimal()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        V: Decimal;
    begin
        V := 2;
        Observer.Observe('v2', Format(ArrayLen(A, V)));
        V := 2.5;
        asserterror Observer.Observe('v2.5', Format(ArrayLen(A, V)));
        Observer.ObserveError('v2.5');
        V := 3;
        asserterror Observer.Observe('v3', Format(ArrayLen(A, V)));
        Observer.ObserveError('v3');
        V := 1;
        Observer.Observe('v1', Format(ArrayLen(A, V)));
        V := 1.5;
        asserterror Observer.Observe('v1.5', Format(ArrayLen(A, V)));
        Observer.ObserveError('v1.5');
        V := 3.5;
        asserterror Observer.Observe('v3.5', Format(ArrayLen(A, V)));
        Observer.ObserveError('v3.5');
        V := 0.5;
        asserterror Observer.Observe('v0.5', Format(ArrayLen(A, V)));
        Observer.ObserveError('v0.5');
        V := 2.4;
        asserterror Observer.Observe('v2.4', Format(ArrayLen(A, V)));
        Observer.ObserveError('v2.4');
        V := 2.6;
        asserterror Observer.Observe('v2.6', Format(ArrayLen(A, V)));
        Observer.ObserveError('v2.6');
        V := -0.5;
        asserterror Observer.Observe('v-0.5', Format(ArrayLen(A, V)));
        Observer.ObserveError('v-0.5');
        Observer.Observe('const 2.0', Format(ArrayLen(A, 2.0)));
        asserterror Observer.Observe('const 2.5', Format(ArrayLen(A, 2.5)));
        Observer.ObserveError('const 2.5');
        asserterror Observer.Observe('const 1.5', Format(ArrayLen(A, 1.5)));
        Observer.ObserveError('const 1.5');
        Observer.Expect('v2', '4');
        Observer.Expect('v2.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('v2.5|code', 'ConversionCast');
        Observer.Expect('v3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('v3|code', 'OutsidePermittedRange');
        Observer.Expect('v1', '3');
        Observer.Expect('v1.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32.');
        Observer.Expect('v1.5|code', 'ConversionCast');
        Observer.Expect('v3.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('v3.5|code', 'ConversionCast');
        Observer.Expect('v0.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int32.');
        Observer.Expect('v0.5|code', 'ConversionCast');
        Observer.Expect('v2.4|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.4 to System.Int32.');
        Observer.Expect('v2.4|code', 'ConversionCast');
        Observer.Expect('v2.6|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.6 to System.Int32.');
        Observer.Expect('v2.6|code', 'ConversionCast');
        Observer.Expect('v-0.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -0.5 to System.Int32.');
        Observer.Expect('v-0.5|code', 'ConversionCast');
        Observer.Expect('const 2.0', '4');
        Observer.Expect('const 2.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('const 2.5|code', 'ConversionCast');
        Observer.Expect('const 1.5|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32.');
        Observer.Expect('const 1.5|code', 'ConversionCast');
        Observer.Verify();
    end;

    local procedure RtVar2D(var M: array[3, 4] of Integer; Dim: Integer): Integer
    begin
        exit(ArrayLen(M, Dim));
    end;

    local procedure RtVal2D(M: array[3, 4] of Integer; Dim: Integer): Integer
    begin
        exit(ArrayLen(M, Dim));
    end;

    local procedure CVar2D(var M: array[3, 4] of Integer; Which: Integer): Integer
    begin
        case Which of
            0:
                exit(ArrayLen(M, 0));
            1:
                exit(ArrayLen(M, 1));
            2:
                exit(ArrayLen(M, 2));
            3:
                exit(ArrayLen(M, 3));
        end;
    end;

    local procedure CVal2D(M: array[3, 4] of Integer; Which: Integer): Integer
    begin
        case Which of
            0:
                exit(ArrayLen(M, 0));
            1:
                exit(ArrayLen(M, 1));
            2:
                exit(ArrayLen(M, 2));
            3:
                exit(ArrayLen(M, 3));
        end;
    end;

    local procedure RtVar3D(var M: array[2, 3, 4] of Integer; Dim: Integer): Integer
    begin
        exit(ArrayLen(M, Dim));
    end;

    local procedure CVar3D(var M: array[2, 3, 4] of Integer; Which: Integer): Integer
    begin
        case Which of
            0:
                exit(ArrayLen(M, 0));
            1:
                exit(ArrayLen(M, 1));
            2:
                exit(ArrayLen(M, 2));
            3:
                exit(ArrayLen(M, 3));
            4:
                exit(ArrayLen(M, 4));
        end;
    end;

    local procedure Res1() Result: array[3] of Integer
    begin
    end;

    local procedure Res2() Result: array[3, 4] of Integer
    begin
    end;
}
