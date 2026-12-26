// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-arraylen-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (ArrayLen with a dimension argument that has a side effect); pull request 10204.
// Order of evaluation of the arguments of ArrayLen(Array, Dimension) and of a procedure call, when the array argument is the result of a procedure and the dimension argument is a procedure call: both write a mark into a log.
//   The log shows which call runs, how often and in which order, also when one of the two raises an error and when the dimension is out of range.
// BC versions: 27, 28, 29
codeunit 99707 "LT Array Len Order"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Text;
        G1: array[3] of Integer;
        G2: array[3, 4] of Integer;

    [Test]
    procedure ArrayLenOrder_Result1D_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        R := ArrayLen(Res1(), Dim(1));
        Observer.Observe('value', Format(R));
        Observer.Observe('log', Log);
        Observer.Expect('value', '3');
        Observer.Expect('log', 'res1;dim1;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_Result2D_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        R := ArrayLen(Res2(), Dim(2));
        Observer.Observe('value', Format(R));
        Observer.Observe('log', Log);
        Observer.Expect('value', '4');
        Observer.Expect('log', 'res2;dim2;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_Result_ConstantDim_AndNoDim()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        R := ArrayLen(Res1(), 1);
        Observer.Observe('const dim', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(Res1());
        Observer.Observe('no dim', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(Res2(), 2);
        Observer.Observe('2d const dim', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(Res2());
        Observer.Observe('2d no dim', Format(R) + ' ' + Log);
        Observer.Expect('const dim', '3 res1;');
        Observer.Expect('no dim', '3 res1;');
        Observer.Expect('2d const dim', '4 res2;');
        Observer.Expect('2d no dim', '12 res2;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_Result_DimOutOfRange()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        asserterror R := ArrayLen(Res1(), Dim(2));
        Observer.ObserveError('1d');
        Observer.Observe('1d log', Log);
        Log := '';
        asserterror R := ArrayLen(Res2(), Dim(0));
        Observer.ObserveError('2d');
        Observer.Observe('2d log', Log);
        Observer.Expect('1d|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('1d|code', 'OutsidePermittedRange');
        Observer.Expect('1d log', 'res1;dim2;');
        Observer.Expect('2d|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('2d|code', 'OutsidePermittedRange');
        Observer.Expect('2d log', 'res2;dim0;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_DimRaises()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        asserterror R := ArrayLen(Res1(), DimErr());
        Observer.ObserveError('result array');
        Observer.Observe('result array log', Log);
        Log := '';
        asserterror R := ArrayLen(G1, DimErr());
        Observer.ObserveError('global array');
        Observer.Observe('global array log', Log);
        Observer.Expect('result array|text', 'dimension failed');
        Observer.Expect('result array|code', 'Dialog');
        Observer.Expect('result array log', 'res1;dimerr;');
        Observer.Expect('global array|text', 'dimension failed');
        Observer.Expect('global array|code', 'Dialog');
        Observer.Expect('global array log', 'dimerr;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_ResultRaises()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        asserterror R := ArrayLen(ResErr(), Dim(1));
        Observer.ObserveError('runtime dim');
        Observer.Observe('runtime dim log', Log);
        Log := '';
        asserterror R := ArrayLen(ResErr(), 1);
        Observer.ObserveError('constant dim');
        Observer.Observe('constant dim log', Log);
        Log := '';
        asserterror R := ArrayLen(ResErr());
        Observer.ObserveError('no dim');
        Observer.Observe('no dim log', Log);
        Observer.Expect('runtime dim|text', 'result failed');
        Observer.Expect('runtime dim|code', 'Dialog');
        Observer.Expect('runtime dim log', 'reserr;');
        Observer.Expect('constant dim|text', 'result failed');
        Observer.Expect('constant dim|code', 'Dialog');
        Observer.Expect('constant dim log', 'reserr;');
        Observer.Expect('no dim|text', 'result failed');
        Observer.Expect('no dim|code', 'Dialog');
        Observer.Expect('no dim log', 'reserr;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_VariableArrays_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        L1: array[3] of Integer;
        L2: array[3, 4] of Integer;
        R: Integer;
    begin
        Log := '';
        R := ArrayLen(L1, Dim(1));
        Observer.Observe('local 1d', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(L2, Dim(2));
        Observer.Observe('local 2d', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(G1, Dim(1));
        Observer.Observe('global 1d', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(G2, Dim(2));
        Observer.Observe('global 2d', Format(R) + ' ' + Log);
        Log := '';
        asserterror R := ArrayLen(L2, Dim(3));
        Observer.ObserveError('local 2d out of range');
        Observer.Observe('local 2d out of range log', Log);
        Observer.Expect('local 1d', '3 dim1;');
        Observer.Expect('local 2d', '4 dim2;');
        Observer.Expect('global 1d', '3 dim1;');
        Observer.Expect('global 2d', '4 dim2;');
        Observer.Expect('local 2d out of range|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('local 2d out of range|code', 'OutsidePermittedRange');
        Observer.Expect('local 2d out of range log', 'dim3;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_ParameterArrays_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        B: array[2, 2] of Integer;
    begin
        Log := '';
        Observer.Observe('var 4x3', Format(ParamVar(A)) + ' ' + Log);
        Log := '';
        Observer.Observe('value 4x3', Format(ParamValue(A)) + ' ' + Log);
        Log := '';
        Observer.Observe('var 2x2', Format(ParamVar(B)) + ' ' + Log);
        Log := '';
        Observer.Observe('value 2x2', Format(ParamValue(B)) + ' ' + Log);
        Log := '';
        asserterror ParamVarOut(A);
        Observer.ObserveError('var 4x3 out of range');
        Observer.Observe('var 4x3 out of range log', Log);
        Observer.Expect('var 4x3', '3 dim2;');
        Observer.Expect('value 4x3', '3 dim2;');
        Observer.Expect('var 2x2', '2 dim2;');
        Observer.Expect('value 2x2', '2 dim2;');
        Observer.Expect('var 4x3 out of range|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('var 4x3 out of range|code', 'OutsidePermittedRange');
        Observer.Expect('var 4x3 out of range log', 'dim3;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_ProcedureCallArguments()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        R := TakeArrayThenDim(Res1(), Dim(1));
        Observer.Observe('array then dim', Format(R) + ' ' + Log);
        Log := '';
        R := TakeDimThenArray(Dim(1), Res1());
        Observer.Observe('dim then array', Format(R) + ' ' + Log);
        Log := '';
        R := TakeArrayThenDim2(Res2(), Dim(2));
        Observer.Observe('2d array then dim', Format(R) + ' ' + Log);
        Log := '';
        R := TakeDimThenArray2(Dim(2), Res2());
        Observer.Observe('2d dim then array', Format(R) + ' ' + Log);
        Observer.Expect('array then dim', '3 res1;dim1;');
        Observer.Expect('dim then array', '3 dim1;res1;');
        Observer.Expect('2d array then dim', '4 res2;dim2;');
        Observer.Expect('2d dim then array', '4 dim2;res2;');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenOrder_InExpression()
    var
        Observer: Codeunit "Probe Observer";
        R: Integer;
    begin
        Log := '';
        R := Dim(1) + ArrayLen(Res1(), Dim(1));
        Observer.Observe('sum', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(Res1(), Dim(1)) + Dim(1);
        Observer.Observe('sum reversed', Format(R) + ' ' + Log);
        Log := '';
        R := ArrayLen(Res2(), ArrayLen(Res1(), Dim(1)) - 2);
        Observer.Observe('nested', Format(R) + ' ' + Log);
        Observer.Expect('sum', '4 dim1;res1;dim1;');
        Observer.Expect('sum reversed', '4 res1;dim1;dim1;');
        Observer.Expect('nested', '3 res2;res1;dim1;');
        Observer.Verify();
    end;

    local procedure Dim(V: Integer): Integer
    begin
        Log += 'dim' + Format(V) + ';';
        exit(V);
    end;

    local procedure DimErr(): Integer
    begin
        Log += 'dimerr;';
        Error('dimension failed');
    end;

    local procedure Res1() Result: array[3] of Integer
    begin
        Log += 'res1;';
        Result[1] := 1;
    end;

    local procedure Res2() Result: array[3, 4] of Integer
    begin
        Log += 'res2;';
        Result[1, 1] := 1;
    end;

    local procedure ResErr() Result: array[3] of Integer
    begin
        Log += 'reserr;';
        Error('result failed');
    end;

    local procedure ParamVar(var M: array[3, 4] of Integer): Integer
    begin
        exit(ArrayLen(M, Dim(2)));
    end;

    local procedure ParamValue(M: array[3, 4] of Integer): Integer
    begin
        exit(ArrayLen(M, Dim(2)));
    end;

    local procedure ParamVarOut(var M: array[3, 4] of Integer): Integer
    begin
        exit(ArrayLen(M, Dim(3)));
    end;

    local procedure TakeArrayThenDim(A: array[3] of Integer; D: Integer): Integer
    begin
        exit(ArrayLen(A, D));
    end;

    local procedure TakeDimThenArray(D: Integer; A: array[3] of Integer): Integer
    begin
        exit(ArrayLen(A, D));
    end;

    local procedure TakeArrayThenDim2(A: array[3, 4] of Integer; D: Integer): Integer
    begin
        exit(ArrayLen(A, D));
    end;

    local procedure TakeDimThenArray2(D: Integer; A: array[3, 4] of Integer): Integer
    begin
        exit(ArrayLen(A, D));
    end;
}
