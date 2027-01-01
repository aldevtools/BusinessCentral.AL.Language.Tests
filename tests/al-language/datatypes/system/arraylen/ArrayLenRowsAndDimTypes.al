// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-arraylen-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (rows of multi-dimensional arrays, dimension types not yet measured); pull request 10204.
// ArrayLen of a row of a multi-dimensional array (A[1] of a two-dimensional array, A[1] and A[1, 2] of a three-dimensional array) with no dimension, a constant dimension and a run-time dimension; rows of an array parameter whose caller passed another shape;
//   a row passed on to a one-dimensional array parameter (read and write); a Byte dimension; a Decimal dimension that holds a whole number outside the Integer range.
// BC versions: 27, 28, 29
codeunit 99708 "LT Array Len Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayLen_Row_LocalArrays()
    var
        Observer: Codeunit "Probe Observer";
        A2: array[3, 4] of Integer;
        A3: array[2, 3, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Observer.Observe('2d row all', Format(ArrayLen(A2[1])));
        Observer.Observe('2d row const d1', Format(ArrayLen(A2[1], 1)));
        for D := 0 to 2 do
            if TryRowDim2(A2, D, R) then
                Observer.Observe('2d row rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('2d row rt d' + Format(D));
        Observer.Observe('3d row all', Format(ArrayLen(A3[1])));
        Observer.Observe('3d row const d1', Format(ArrayLen(A3[1], 1)));
        Observer.Observe('3d row const d2', Format(ArrayLen(A3[1], 2)));
        for D := 0 to 3 do
            if TryRowDim3(A3, D, R) then
                Observer.Observe('3d row rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('3d row rt d' + Format(D));
        Observer.Observe('3d row 1,2 all', Format(ArrayLen(A3[1, 2])));
        for D := 0 to 2 do
            if TryRowRow3(A3, D, R) then
                Observer.Observe('3d row 1,2 rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('3d row 1,2 rt d' + Format(D));
        Observer.Expect('2d row all', '4');
        Observer.Expect('2d row const d1', '4');
        Observer.Expect('2d row rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('2d row rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('2d row rt d1', '4');
        Observer.Expect('2d row rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('2d row rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('3d row all', '12');
        Observer.Expect('3d row const d1', '3');
        Observer.Expect('3d row const d2', '4');
        Observer.Expect('3d row rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('3d row rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('3d row rt d1', '3');
        Observer.Expect('3d row rt d2', '4');
        Observer.Expect('3d row rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('3d row rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('3d row 1,2 all', '4');
        Observer.Expect('3d row 1,2 rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('3d row 1,2 rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('3d row 1,2 rt d1', '4');
        Observer.Expect('3d row 1,2 rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('3d row 1,2 rt d2|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Row_LocalArrays_RowIndexOutOfRange()
    var
        Observer: Codeunit "Probe Observer";
        A2: array[3, 4] of Integer;
        I: Integer;
        R: Integer;
    begin
        for I := 0 to 4 do
            if TryRowIndex2(A2, I, R) then
                Observer.Observe('row ' + Format(I), Format(R))
            else
                Observer.ObserveError('row ' + Format(I));
        Observer.Expect('row 0', '4');
        Observer.Expect('row 1', '4');
        Observer.Expect('row 2', '4');
        Observer.Expect('row 3', '4');
        Observer.Expect('row 4', '4');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Row_Parameter2D_Var()
    var
        Observer: Codeunit "Probe Observer";
        Same: array[3, 4] of Integer;
        Transposed: array[4, 3] of Integer;
        Flat: array[2, 6] of Integer;
        Small: array[2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Observer.Observe('3x4 all', RowsOfParamVar(Same));
        Observer.Observe('4x3 all', RowsOfParamVar(Transposed));
        Observer.Observe('2x6 all', RowsOfParamVar(Flat));
        Observer.Observe('2x2 all', RowsOfParamVar(Small));
        for D := 0 to 2 do begin
            if TryParamRowDimVar(Transposed, D, R) then
                Observer.Observe('4x3 rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('4x3 rt d' + Format(D));
            if TryParamRowDimVar(Small, D, R) then
                Observer.Observe('2x2 rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('2x2 rt d' + Format(D));
        end;
        Observer.Expect('3x4 all', 'm=12 row1=4/4 r0=4 r1=4 r2=4 r3=4 r4=4 r5=4');
        Observer.Expect('4x3 all', 'm=12 row1=3/3 r0=3 r1=3 r2=3 r3=3 r4=3 r5=3');
        Observer.Expect('2x6 all', 'm=12 row1=6/6 r0=6 r1=6 r2=6 r3=6 r4=6 r5=6');
        Observer.Expect('2x2 all', 'm=4 row1=2/2 r0=2 r1=2 r2=2 r3=2 r4=2 r5=2');
        Observer.Expect('4x3 rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('4x3 rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('2x2 rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('2x2 rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('4x3 rt d1', '3');
        Observer.Expect('2x2 rt d1', '2');
        Observer.Expect('4x3 rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('4x3 rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('2x2 rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('2x2 rt d2|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Row_Parameter2D_Value()
    var
        Observer: Codeunit "Probe Observer";
        Same: array[3, 4] of Integer;
        Transposed: array[4, 3] of Integer;
        Flat: array[2, 6] of Integer;
        Small: array[2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Observer.Observe('3x4 all', RowsOfParamValue(Same));
        Observer.Observe('4x3 all', RowsOfParamValue(Transposed));
        Observer.Observe('2x6 all', RowsOfParamValue(Flat));
        Observer.Observe('2x2 all', RowsOfParamValue(Small));
        for D := 0 to 2 do begin
            if TryParamRowDimValue(Transposed, D, R) then
                Observer.Observe('4x3 rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('4x3 rt d' + Format(D));
            if TryParamRowDimValue(Small, D, R) then
                Observer.Observe('2x2 rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('2x2 rt d' + Format(D));
        end;
        Observer.Expect('3x4 all', 'm=12 row1=4/4 r0=4 r1=4 r2=4 r3=4 r4=4 r5=4');
        Observer.Expect('4x3 all', 'm=12 row1=3/3 r0=3 r1=3 r2=3 r3=3 r4=3 r5=3');
        Observer.Expect('2x6 all', 'm=12 row1=6/6 r0=6 r1=6 r2=6 r3=6 r4=6 r5=6');
        Observer.Expect('2x2 all', 'm=4 row1=2/2 r0=2 r1=2 r2=2 r3=2 r4=2 r5=2');
        Observer.Expect('4x3 rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('4x3 rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('2x2 rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('2x2 rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('4x3 rt d1', '3');
        Observer.Expect('2x2 rt d1', '2');
        Observer.Expect('4x3 rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('4x3 rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('2x2 rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('2x2 rt d2|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Row_Parameter3D()
    var
        Observer: Codeunit "Probe Observer";
        Same: array[2, 3, 4] of Integer;
        Transposed: array[4, 3, 2] of Integer;
        Small: array[2, 2, 2] of Integer;
    begin
        Observer.Observe('2x3x4', RowsOfParam3Var(Same) + ' | ' + RowsOfParam3Value(Same));
        Observer.Observe('4x3x2', RowsOfParam3Var(Transposed) + ' | ' + RowsOfParam3Value(Transposed));
        Observer.Observe('2x2x2', RowsOfParam3Var(Small) + ' | ' + RowsOfParam3Value(Small));
        Observer.Expect('2x3x4', 'm=24 row1=12/3/4 row1,1=4/4 | m=24 row1=12/3/4 row1,1=4/4');
        Observer.Expect('4x3x2', 'm=24 row1=6/3/2 row1,1=2/2 | m=24 row1=6/3/2 row1,1=2/2');
        Observer.Expect('2x2x2', 'm=8 row1=4/2/2 row1,1=2/2 | m=8 row1=4/2/2 row1,1=2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Row_PassedToOneDimensionalParameter()
    var
        Observer: Codeunit "Probe Observer";
        Same: array[3, 4] of Integer;
        Transposed: array[4, 3] of Integer;
        Small: array[2, 2] of Integer;
        I: Integer;
        J: Integer;
    begin
        for I := 1 to 3 do
            for J := 1 to 4 do
                Same[I, J] := 10 * I + J;
        for I := 1 to 4 do
            for J := 1 to 3 do
                Transposed[I, J] := 10 * I + J;
        for I := 1 to 2 do
            for J := 1 to 2 do
                Small[I, J] := 10 * I + J;
        Observer.Observe('3x4 row 1 var', RowToVar(Same, 1));
        Observer.Observe('3x4 after', Format(Same[1, 1]) + ' ' + Format(Same[1, 4]) + ' ' + Format(Same[2, 1]));
        Observer.Observe('4x3 row 2 var', RowToVar(Transposed, 2));
        Observer.Observe('4x3 after', Format(Transposed[2, 1]) + ' ' + Format(Transposed[2, 3]) + ' ' + Format(Transposed[3, 1]));
        Observer.Observe('2x2 row 2 var', RowToVar(Small, 2));
        Observer.Observe('2x2 after', Format(Small[2, 1]) + ' ' + Format(Small[2, 2]));
        Observer.Observe('3x4 row 1 value', RowToValue(Same, 1));
        Observer.Observe('3x4 after value', Format(Same[1, 1]) + ' ' + Format(Same[1, 4]));
        Observer.Observe('4x3 row 2 value', RowToValue(Transposed, 2));
        Observer.Observe('2x2 row 2 value', RowToValue(Small, 2));
        Observer.Expect('3x4 row 1 var', 'len=4 first=11 written=9000');
        Observer.Expect('3x4 after', '9000 14 21');
        Observer.Expect('4x3 row 2 var', 'len=3 first=21 written=9000');
        Observer.Expect('4x3 after', '9000 23 31');
        Observer.Expect('2x2 row 2 var', 'len=2 first=21 written=9000');
        Observer.Expect('2x2 after', '9000 22');
        Observer.Expect('3x4 row 1 value', 'len=4 first=9000 written=9000');
        Observer.Expect('3x4 after value', '9000 14');
        Observer.Expect('4x3 row 2 value', 'len=3 first=9000 written=9000');
        Observer.Expect('2x2 row 2 value', 'len=2 first=9000 written=9000');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimensionType_Byte_1D()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        B: Byte;
        I: Integer;
        R: Integer;
    begin
        for I := 0 to 4 do begin
            B := I;
            if TryByte1(A, B, R) then
                Observer.Observe('byte ' + Format(I), Format(R))
            else
                Observer.ObserveError('byte ' + Format(I));
        end;
        Observer.Expect('byte 0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('byte 0|code', 'OutsidePermittedRange');
        Observer.Expect('byte 1', '3');
        Observer.Expect('byte 2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('byte 2|code', 'OutsidePermittedRange');
        Observer.Expect('byte 3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 1.');
        Observer.Expect('byte 3|code', 'OutsidePermittedRange');
        Observer.Expect('byte 4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 1.');
        Observer.Expect('byte 4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimensionType_Byte_2D()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        B: Byte;
        I: Integer;
        R: Integer;
    begin
        for I := 0 to 4 do begin
            B := I;
            if TryByte2(A, B, R) then
                Observer.Observe('byte ' + Format(I), Format(R))
            else
                Observer.ObserveError('byte ' + Format(I));
        end;
        B := 255;
        if TryByte2(A, B, R) then
            Observer.Observe('byte 255', Format(R))
        else
            Observer.ObserveError('byte 255');
        Observer.Expect('byte 0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('byte 0|code', 'OutsidePermittedRange');
        Observer.Expect('byte 1', '3');
        Observer.Expect('byte 2', '4');
        Observer.Expect('byte 3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('byte 3|code', 'OutsidePermittedRange');
        Observer.Expect('byte 4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 2.');
        Observer.Expect('byte 4|code', 'OutsidePermittedRange');
        Observer.Expect('byte 255|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 255. The permitted range is: from 1 to 2.');
        Observer.Expect('byte 255|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimensionType_Byte_3D()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        B: Byte;
        I: Integer;
        R: Integer;
    begin
        for I := 0 to 4 do begin
            B := I;
            if TryByte3(A, B, R) then
                Observer.Observe('byte ' + Format(I), Format(R))
            else
                Observer.ObserveError('byte ' + Format(I));
        end;
        Observer.Expect('byte 0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('byte 0|code', 'OutsidePermittedRange');
        Observer.Expect('byte 1', '2');
        Observer.Expect('byte 2', '3');
        Observer.Expect('byte 3', '4');
        Observer.Expect('byte 4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('byte 4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimensionType_Byte_Parameter()
    var
        Observer: Codeunit "Probe Observer";
        Transposed: array[4, 3] of Integer;
        B: Byte;
        I: Integer;
        R: Integer;
    begin
        for I := 0 to 3 do begin
            B := I;
            if TryByteParam(Transposed, B, R) then
                Observer.Observe('4x3 byte ' + Format(I), Format(R))
            else
                Observer.ObserveError('4x3 byte ' + Format(I));
        end;
        Observer.Expect('4x3 byte 0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('4x3 byte 0|code', 'OutsidePermittedRange');
        Observer.Expect('4x3 byte 1', '4');
        Observer.Expect('4x3 byte 2', '3');
        Observer.Expect('4x3 byte 3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('4x3 byte 3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimensionType_Decimal_OutsideIntegerRange()
    var
        Observer: Codeunit "Probe Observer";
        A2: array[3, 4] of Integer;
        V: Decimal;
        R: Integer;
    begin
        V := 2147483647;
        if TryDec2(A2, V, R) then
            Observer.Observe('2147483647', Format(R))
        else
            Observer.ObserveError('2147483647');
        V := 2147483648.0;
        if TryDec2(A2, V, R) then
            Observer.Observe('2147483648', Format(R))
        else
            Observer.ObserveError('2147483648');
        V := 3000000000.0;
        if TryDec2(A2, V, R) then
            Observer.Observe('3000000000', Format(R))
        else
            Observer.ObserveError('3000000000');
        V := -2147483649.0;
        if TryDec2(A2, V, R) then
            Observer.Observe('-2147483649', Format(R))
        else
            Observer.ObserveError('-2147483649');
        V := 10000000000.0;
        if TryDec2(A2, V, R) then
            Observer.Observe('1E10', Format(R))
        else
            Observer.ObserveError('1E10');
        V := 2;
        if TryDec2(A2, V, R) then
            Observer.Observe('2', Format(R))
        else
            Observer.ObserveError('2');
        Observer.Expect('2147483647|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2147483647. The permitted range is: from 1 to 2.');
        Observer.Expect('2147483647|code', 'OutsidePermittedRange');
        Observer.Expect('2147483648|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2147483648.0 to System.Int32.');
        Observer.Expect('2147483648|code', 'ConversionCast');
        Observer.Expect('3000000000|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('3000000000|code', 'ConversionCast');
        Observer.Expect('-2147483649|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -2147483649.0 to System.Int32.');
        Observer.Expect('-2147483649|code', 'ConversionCast');
        Observer.Expect('1E10|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 10000000000.0 to System.Int32.');
        Observer.Expect('1E10|code', 'ConversionCast');
        Observer.Expect('2', '4');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRowDim2(var A: array[3, 4] of Integer; D: Integer; var R: Integer)
    begin
        R := ArrayLen(A[1], D);
    end;

    [TryFunction]
    local procedure TryRowDim3(var A: array[2, 3, 4] of Integer; D: Integer; var R: Integer)
    begin
        R := ArrayLen(A[1], D);
    end;

    [TryFunction]
    local procedure TryRowRow3(var A: array[2, 3, 4] of Integer; D: Integer; var R: Integer)
    begin
        R := ArrayLen(A[1, 2], D);
    end;

    [TryFunction]
    local procedure TryRowIndex2(var A: array[3, 4] of Integer; I: Integer; var R: Integer)
    begin
        R := ArrayLen(A[I]);
    end;

    local procedure RowsOfParamVar(var M: array[3, 4] of Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        R := 'm=' + Format(ArrayLen(M)) + ' row1=' + Format(ArrayLen(M[1])) + '/' + Format(ArrayLen(M[1], 1));
        for I := 0 to 5 do
            R += ' ' + RowLen(M, I);
        exit(R);
    end;

    local procedure RowsOfParamValue(M: array[3, 4] of Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        R := 'm=' + Format(ArrayLen(M)) + ' row1=' + Format(ArrayLen(M[1])) + '/' + Format(ArrayLen(M[1], 1));
        for I := 0 to 5 do
            R += ' ' + RowLen(M, I);
        exit(R);
    end;

    local procedure RowLen(var M: array[3, 4] of Integer; I: Integer): Text
    begin
        if TryRowLen(M, I) then
            exit('r' + Format(I) + '=' + Format(Len));
        exit('r' + Format(I) + '=' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryRowLen(var M: array[3, 4] of Integer; I: Integer)
    begin
        Len := ArrayLen(M[I]);
    end;

    [TryFunction]
    local procedure TryParamRowDimVar(var M: array[3, 4] of Integer; D: Integer; var R: Integer)
    begin
        R := ArrayLen(M[1], D);
    end;

    [TryFunction]
    local procedure TryParamRowDimValue(M: array[3, 4] of Integer; D: Integer; var R: Integer)
    begin
        R := ArrayLen(M[1], D);
    end;

    local procedure RowsOfParam3Var(var M: array[2, 3, 4] of Integer): Text
    begin
        exit('m=' + Format(ArrayLen(M)) + ' row1=' + Format(ArrayLen(M[1])) + '/' + Format(ArrayLen(M[1], 1)) + '/' + Format(ArrayLen(M[1], 2)) + ' row1,1=' + Format(ArrayLen(M[1, 1])) + '/' + Format(ArrayLen(M[1, 1], 1)));
    end;

    local procedure RowsOfParam3Value(M: array[2, 3, 4] of Integer): Text
    begin
        exit('m=' + Format(ArrayLen(M)) + ' row1=' + Format(ArrayLen(M[1])) + '/' + Format(ArrayLen(M[1], 1)) + '/' + Format(ArrayLen(M[1], 2)) + ' row1,1=' + Format(ArrayLen(M[1, 1])) + '/' + Format(ArrayLen(M[1, 1], 1)));
    end;

    local procedure RowToVar(var M: array[3, 4] of Integer; Row: Integer): Text
    var
        R: Text;
    begin
        if TryRowCall(M, Row) then
            exit(OneResult);
        exit(GetLastErrorCode());
    end;

    local procedure RowToValue(M: array[3, 4] of Integer; Row: Integer): Text
    begin
        if TryRowCall(M, Row) then
            exit(OneResult);
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryRowCall(var M: array[3, 4] of Integer; Row: Integer)
    begin
        OneResult := TakeRow(M[Row]);
    end;

    local procedure TakeRow(var X: array[4] of Integer): Text
    var
        R: Text;
    begin
        R := 'len=' + Format(ArrayLen(X)) + ' first=' + Format(X[1]);
        X[1] := 9000;
        R += ' written=' + Format(X[1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryByte1(var A: array[3] of Integer; B: Byte; var R: Integer)
    begin
        R := ArrayLen(A, B);
    end;

    [TryFunction]
    local procedure TryByte2(var A: array[3, 4] of Integer; B: Byte; var R: Integer)
    begin
        R := ArrayLen(A, B);
    end;

    [TryFunction]
    local procedure TryByte3(var A: array[2, 3, 4] of Integer; B: Byte; var R: Integer)
    begin
        R := ArrayLen(A, B);
    end;

    [TryFunction]
    local procedure TryByteParam(var M: array[3, 4] of Integer; B: Byte; var R: Integer)
    begin
        R := ArrayLen(M, B);
    end;

    [TryFunction]
    local procedure TryDec2(var A: array[3, 4] of Integer; V: Decimal; var R: Integer)
    begin
        R := ArrayLen(A, V);
    end;

    var
        Len: Integer;
        OneResult: Text;
}
