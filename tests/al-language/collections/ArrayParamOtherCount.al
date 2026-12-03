// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Related pins: ArrayParamIndex2D.al and ArrayParamIndex3D.al (array parameters indexed in the caller's coordinates), ArrayLenShapes.al and ArrayLenRuntimeDim.al (ArrayLen reports the caller's shape; runtime dimension argument).
// Context: al-runner PR 10204.
// This file: two-dimensional and three-dimensional array parameters called with arrays of another element count than declared (2D: caller 2x3 and 4x4; 3D: caller 2x2x2 and 3x3x4), for var and by-value parameters.
//   The callee indexes in the CALLER's bounds (reads, writes, ArrayLen, out-of-bounds errors), as pinned for the declared shapes in ArrayParamIndex2D.al and ArrayParamIndex3D.al.
codeunit 97954 "LT Array Param Other Count"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayParam_2D_Var_Caller2x3_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x3(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll2V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 3 do
            if TryLenC2V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 3 do
            if TryLenRt2V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '6');
        Observer.Expect('all', '6');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Var_Caller2x3_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        Fill2x3(A);
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                if TryRd2V(A, i, j, V) then
                    Row += Format(V)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | 101 | 102 | 103 | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | 201 | 202 | 203 | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Var_Caller2x3_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                Fill2x3(A);
                if TryWr2V(A, i, j, 9000, V) then
                    Row += 'back=' + Format(V) + ' ' + Diff2x3(A)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | back=9000 1,1=9000; | back=9000 1,2=9000; | back=9000 1,3=9000; | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | back=9000 2,1=9000; | back=9000 2,2=9000; | back=9000 2,3=9000; | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Value_Caller2x3_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x3(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll2B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 3 do
            if TryLenC2B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 3 do
            if TryLenRt2B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '6');
        Observer.Expect('all', '6');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Value_Caller2x3_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        Fill2x3(A);
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                if TryRd2B(A, i, j, V) then
                    Row += Format(V)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | 101 | 102 | 103 | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | 201 | 202 | 203 | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Value_Caller2x3_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                Fill2x3(A);
                if TryWr2B(A, i, j, 9000, V) then
                    Row += 'back=' + Format(V) + ' ' + Diff2x3(A)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Var_Caller4x4_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4x4(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll2V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 3 do
            if TryLenC2V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 3 do
            if TryLenRt2V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Var_Caller4x4_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        Fill4x4(A);
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                if TryRd2V(A, i, j, V) then
                    Row += Format(V)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | 101 | 102 | 103 | 104 | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | 201 | 202 | 203 | 204 | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | 301 | 302 | 303 | 304 | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | 401 | 402 | 403 | 404 | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Var_Caller4x4_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                Fill4x4(A);
                if TryWr2V(A, i, j, 9000, V) then
                    Row += 'back=' + Format(V) + ' ' + Diff4x4(A)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | back=9000 1,1=9000; | back=9000 1,2=9000; | back=9000 1,3=9000; | back=9000 1,4=9000; | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | back=9000 2,1=9000; | back=9000 2,2=9000; | back=9000 2,3=9000; | back=9000 2,4=9000; | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | back=9000 3,1=9000; | back=9000 3,2=9000; | back=9000 3,3=9000; | back=9000 3,4=9000; | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | back=9000 4,1=9000; | back=9000 4,2=9000; | back=9000 4,3=9000; | back=9000 4,4=9000; | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Value_Caller4x4_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4x4(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll2B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 3 do
            if TryLenC2B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 3 do
            if TryLenRt2B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Value_Caller4x4_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        Fill4x4(A);
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                if TryRd2B(A, i, j, V) then
                    Row += Format(V)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | 101 | 102 | 103 | 104 | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | 201 | 202 | 203 | 204 | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | 301 | 302 | 303 | 304 | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | 401 | 402 | 403 | 404 | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_2D_Value_Caller4x4_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4] of Integer;
        i: Integer;
        j: Integer;
        V: Integer;
        Row: Text;
        Texts: Text;
    begin
        for i := 0 to 5 do begin
            Row := '';
            for j := 0 to 5 do begin
                if j > 0 then
                    Row += ' | ';
                Fill4x4(A);
                if TryWr2B(A, i, j, 9000, V) then
                    Row += 'back=' + Format(V) + ' ' + Diff4x4(A)
                else
                    Row += Fail(Texts);
            end;
            Observer.Observe('row ' + Format(i), Row);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('row 0', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('row 1', 'ERR IndexOutOfBounds | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | ERR IndexOutOfBounds');
        Observer.Expect('row 2', 'ERR IndexOutOfBounds | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | ERR IndexOutOfBounds');
        Observer.Expect('row 3', 'ERR IndexOutOfBounds | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | ERR IndexOutOfBounds');
        Observer.Expect('row 4', 'ERR IndexOutOfBounds | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | back=9000 unchanged | ERR IndexOutOfBounds');
        Observer.Expect('row 5', 'ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds | ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Var_Caller2x2x2_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x2x2(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll3V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 4 do
            if TryLenC3V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 4 do
            if TryLenRt3V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '8');
        Observer.Expect('all', '8');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Var_Caller2x2x2_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill2x2x2(A);
        if TryRd3V(A, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 1, 2, 3, V) then
            Observer.Observe('read 1,2,3', Format(V))
        else
            Observer.Observe('read 1,2,3', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 2, 3, 4, V) then
            Observer.Observe('read 2,3,4', Format(V))
        else
            Observer.Observe('read 2,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 3, 1, 1, V) then
            Observer.Observe('read 3,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 3, 3, 4, V) then
            Observer.Observe('read 3,3,4', Format(V))
        else
            Observer.Observe('read 3,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 1, 1, 3, V) then
            Observer.Observe('read 1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,3', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 1, 3, 1, V) then
            Observer.Observe('read 1,3,1', Format(V))
        else
            Observer.Observe('read 1,3,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 0, 1, 1, V) then
            Observer.Observe('read 0,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3V(A, 4, 1, 1, V) then
            Observer.Observe('read 4,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 2,2,2', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 1, 2, 3, 9000, V) then
            Observer.Observe('write 1,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,2,3', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 2, 3, 4, 9000, V) then
            Observer.Observe('write 2,3,4', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 2,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 3, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 3,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 3, 3, 4, 9000, V) then
            Observer.Observe('write 3,3,4', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 3,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,3', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,1,3', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 1, 3, 1, 9000, V) then
            Observer.Observe('write 1,3,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,3,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 0, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 0,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3V(A, 4, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 4,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1', '111');
        Observer.Expect('read 2,2,2', '222');
        Observer.Expect('read 1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1', 'back=9000 1,1,1=9000;');
        Observer.Expect('write 2,2,2', 'back=9000 2,2,2=9000;');
        Observer.Expect('write 1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Value_Caller2x2x2_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x2x2(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll3B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 4 do
            if TryLenC3B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 4 do
            if TryLenRt3B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '8');
        Observer.Expect('all', '8');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Value_Caller2x2x2_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill2x2x2(A);
        if TryRd3B(A, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 1, 2, 3, V) then
            Observer.Observe('read 1,2,3', Format(V))
        else
            Observer.Observe('read 1,2,3', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 2, 3, 4, V) then
            Observer.Observe('read 2,3,4', Format(V))
        else
            Observer.Observe('read 2,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 3, 1, 1, V) then
            Observer.Observe('read 3,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 3, 3, 4, V) then
            Observer.Observe('read 3,3,4', Format(V))
        else
            Observer.Observe('read 3,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 1, 1, 3, V) then
            Observer.Observe('read 1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,3', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 1, 3, 1, V) then
            Observer.Observe('read 1,3,1', Format(V))
        else
            Observer.Observe('read 1,3,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 0, 1, 1, V) then
            Observer.Observe('read 0,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryRd3B(A, 4, 1, 1, V) then
            Observer.Observe('read 4,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 2,2,2', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 1, 2, 3, 9000, V) then
            Observer.Observe('write 1,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,2,3', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 2, 3, 4, 9000, V) then
            Observer.Observe('write 2,3,4', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 2,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 3, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 3,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 3, 3, 4, 9000, V) then
            Observer.Observe('write 3,3,4', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 3,3,4', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,3', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,1,3', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 1, 3, 1, 9000, V) then
            Observer.Observe('write 1,3,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 1,3,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 0, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 0,1,1', Fail(Texts));
        Fill2x2x2(A);
        if TryWr3B(A, 4, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2(A))
        else
            Observer.Observe('write 4,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1', '111');
        Observer.Expect('read 2,2,2', '222');
        Observer.Expect('read 1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2', 'back=9000 unchanged');
        Observer.Expect('write 1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Var_Caller3x3x4_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 3, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3x3x4(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll3V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 4 do
            if TryLenC3V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 4 do
            if TryLenRt3V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '36');
        Observer.Expect('all', '36');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3', '4');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3', '4');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Var_Caller3x3x4_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 3, 4] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill3x3x4(A);
        if TryRd3V(A, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 1, 2, 3, V) then
            Observer.Observe('read 1,2,3', Format(V))
        else
            Observer.Observe('read 1,2,3', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 2, 3, 4, V) then
            Observer.Observe('read 2,3,4', Format(V))
        else
            Observer.Observe('read 2,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 3, 1, 1, V) then
            Observer.Observe('read 3,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 3, 3, 4, V) then
            Observer.Observe('read 3,3,4', Format(V))
        else
            Observer.Observe('read 3,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 1, 1, 3, V) then
            Observer.Observe('read 1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,3', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 1, 3, 1, V) then
            Observer.Observe('read 1,3,1', Format(V))
        else
            Observer.Observe('read 1,3,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 0, 1, 1, V) then
            Observer.Observe('read 0,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3V(A, 4, 1, 1, V) then
            Observer.Observe('read 4,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 2,2,2', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 1, 2, 3, 9000, V) then
            Observer.Observe('write 1,2,3', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,2,3', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 2, 3, 4, 9000, V) then
            Observer.Observe('write 2,3,4', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 2,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 3, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 3,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 3, 3, 4, 9000, V) then
            Observer.Observe('write 3,3,4', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 3,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,3', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,1,3', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 1, 3, 1, 9000, V) then
            Observer.Observe('write 1,3,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,3,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 0, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 0,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3V(A, 4, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 4,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1', '111');
        Observer.Expect('read 2,2,2', '222');
        Observer.Expect('read 1,2,3', '123');
        Observer.Expect('read 2,3,4', '234');
        Observer.Expect('read 3,1,1', '311');
        Observer.Expect('read 3,3,4', '334');
        Observer.Expect('read 1,1,3', '113');
        Observer.Expect('read 1,3,1', '131');
        Observer.Expect('read 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1', 'back=9000 1,1,1=9000;');
        Observer.Expect('write 2,2,2', 'back=9000 2,2,2=9000;');
        Observer.Expect('write 1,2,3', 'back=9000 1,2,3=9000;');
        Observer.Expect('write 2,3,4', 'back=9000 2,3,4=9000;');
        Observer.Expect('write 3,1,1', 'back=9000 3,1,1=9000;');
        Observer.Expect('write 3,3,4', 'back=9000 3,3,4=9000;');
        Observer.Expect('write 1,1,3', 'back=9000 1,1,3=9000;');
        Observer.Expect('write 1,3,1', 'back=9000 1,3,1=9000;');
        Observer.Expect('write 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Value_Caller3x3x4_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 3, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3x3x4(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll3B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 4 do
            if TryLenC3B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 4 do
            if TryLenRt3B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '36');
        Observer.Expect('all', '36');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3', '4');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3', '4');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_3D_Value_Caller3x3x4_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 3, 4] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill3x3x4(A);
        if TryRd3B(A, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 1, 2, 3, V) then
            Observer.Observe('read 1,2,3', Format(V))
        else
            Observer.Observe('read 1,2,3', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 2, 3, 4, V) then
            Observer.Observe('read 2,3,4', Format(V))
        else
            Observer.Observe('read 2,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 3, 1, 1, V) then
            Observer.Observe('read 3,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 3, 3, 4, V) then
            Observer.Observe('read 3,3,4', Format(V))
        else
            Observer.Observe('read 3,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 1, 1, 3, V) then
            Observer.Observe('read 1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,3', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 1, 3, 1, V) then
            Observer.Observe('read 1,3,1', Format(V))
        else
            Observer.Observe('read 1,3,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 0, 1, 1, V) then
            Observer.Observe('read 0,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryRd3B(A, 4, 1, 1, V) then
            Observer.Observe('read 4,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 2,2,2', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 1, 2, 3, 9000, V) then
            Observer.Observe('write 1,2,3', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,2,3', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 2, 3, 4, 9000, V) then
            Observer.Observe('write 2,3,4', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 2,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 3, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 3,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 3, 3, 4, 9000, V) then
            Observer.Observe('write 3,3,4', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 3,3,4', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,3', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,1,3', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 1, 3, 1, 9000, V) then
            Observer.Observe('write 1,3,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 1,3,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 0, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 0,1,1', Fail(Texts));
        Fill3x3x4(A);
        if TryWr3B(A, 4, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1', 'back=' + Format(V) + ' ' + Diff3x3x4(A))
        else
            Observer.Observe('write 4,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1', '111');
        Observer.Expect('read 2,2,2', '222');
        Observer.Expect('read 1,2,3', '123');
        Observer.Expect('read 2,3,4', '234');
        Observer.Expect('read 3,1,1', '311');
        Observer.Expect('read 3,3,4', '334');
        Observer.Expect('read 1,1,3', '113');
        Observer.Expect('read 1,3,1', '131');
        Observer.Expect('read 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2', 'back=9000 unchanged');
        Observer.Expect('write 1,2,3', 'back=9000 unchanged');
        Observer.Expect('write 2,3,4', 'back=9000 unchanged');
        Observer.Expect('write 3,1,1', 'back=9000 unchanged');
        Observer.Expect('write 3,3,4', 'back=9000 unchanged');
        Observer.Expect('write 1,1,3', 'back=9000 unchanged');
        Observer.Expect('write 1,3,1', 'back=9000 unchanged');
        Observer.Expect('write 0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    local procedure Fill2x3(var A: array[2, 3] of Integer)
    var
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 3 do
                A[p, q] := 100 * p + q;
    end;

    local procedure Diff2x3(var A: array[2, 3] of Integer): Text
    var
        p: Integer;
        q: Integer;
        Result: Text;
    begin
        for p := 1 to 2 do
            for q := 1 to 3 do
                if A[p, q] <> 100 * p + q then
                    Result += Format(p) + ',' + Format(q) + '=' + Format(A[p, q]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill4x4(var A: array[4, 4] of Integer)
    var
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 4 do
            for q := 1 to 4 do
                A[p, q] := 100 * p + q;
    end;

    local procedure Diff4x4(var A: array[4, 4] of Integer): Text
    var
        p: Integer;
        q: Integer;
        Result: Text;
    begin
        for p := 1 to 4 do
            for q := 1 to 4 do
                if A[p, q] <> 100 * p + q then
                    Result += Format(p) + ',' + Format(q) + '=' + Format(A[p, q]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill2x2x2(var A: array[2, 2, 2] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    A[p, q, r] := 100 * p + 10 * q + r;
    end;

    local procedure Diff2x2x2(var A: array[2, 2, 2] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        Result: Text;
    begin
        for p := 1 to 2 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    if A[p, q, r] <> 100 * p + 10 * q + r then
                        Result += Format(p) + ',' + Format(q) + ',' + Format(r) + '=' + Format(A[p, q, r]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill3x3x4(var A: array[3, 3, 4] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
    begin
        for p := 1 to 3 do
            for q := 1 to 3 do
                for r := 1 to 4 do
                    A[p, q, r] := 100 * p + 10 * q + r;
    end;

    local procedure Diff3x3x4(var A: array[3, 3, 4] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        Result: Text;
    begin
        for p := 1 to 3 do
            for q := 1 to 3 do
                for r := 1 to 4 do
                    if A[p, q, r] <> 100 * p + 10 * q + r then
                        Result += Format(p) + ',' + Format(q) + ',' + Format(r) + '=' + Format(A[p, q, r]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    [TryFunction]
    local procedure TryLenRt2V(var M: array[3, 4] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC2V(var M: array[3, 4] of Integer; Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(M, 0);
            1:
                R := ArrayLen(M, 1);
            2:
                R := ArrayLen(M, 2);
            3:
                R := ArrayLen(M, 3);
        end;
    end;

    [TryFunction]
    local procedure TryLenAll2V(var M: array[3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryRd2V(var M: array[3, 4] of Integer; i1: Integer; i2: Integer; var V: Integer)
    begin
        V := M[i1, i2];
    end;

    [TryFunction]
    local procedure TryWr2V(var M: array[3, 4] of Integer; i1: Integer; i2: Integer; NewValue: Integer; var Back: Integer)
    begin
        M[i1, i2] := NewValue;
        Back := M[i1, i2];
    end;

    [TryFunction]
    local procedure TryLenRt2B(M: array[3, 4] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC2B(M: array[3, 4] of Integer; Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(M, 0);
            1:
                R := ArrayLen(M, 1);
            2:
                R := ArrayLen(M, 2);
            3:
                R := ArrayLen(M, 3);
        end;
    end;

    [TryFunction]
    local procedure TryLenAll2B(M: array[3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryRd2B(M: array[3, 4] of Integer; i1: Integer; i2: Integer; var V: Integer)
    begin
        V := M[i1, i2];
    end;

    [TryFunction]
    local procedure TryWr2B(M: array[3, 4] of Integer; i1: Integer; i2: Integer; NewValue: Integer; var Back: Integer)
    begin
        M[i1, i2] := NewValue;
        Back := M[i1, i2];
    end;

    [TryFunction]
    local procedure TryLenRt3V(var M: array[2, 3, 4] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC3V(var M: array[2, 3, 4] of Integer; Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(M, 0);
            1:
                R := ArrayLen(M, 1);
            2:
                R := ArrayLen(M, 2);
            3:
                R := ArrayLen(M, 3);
            4:
                R := ArrayLen(M, 4);
        end;
    end;

    [TryFunction]
    local procedure TryLenAll3V(var M: array[2, 3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryRd3V(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer; var V: Integer)
    begin
        V := M[i1, i2, i3];
    end;

    [TryFunction]
    local procedure TryWr3V(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer; NewValue: Integer; var Back: Integer)
    begin
        M[i1, i2, i3] := NewValue;
        Back := M[i1, i2, i3];
    end;

    [TryFunction]
    local procedure TryLenRt3B(M: array[2, 3, 4] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC3B(M: array[2, 3, 4] of Integer; Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(M, 0);
            1:
                R := ArrayLen(M, 1);
            2:
                R := ArrayLen(M, 2);
            3:
                R := ArrayLen(M, 3);
            4:
                R := ArrayLen(M, 4);
        end;
    end;

    [TryFunction]
    local procedure TryLenAll3B(M: array[2, 3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryRd3B(M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer; var V: Integer)
    begin
        V := M[i1, i2, i3];
    end;

    [TryFunction]
    local procedure TryWr3B(M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer; NewValue: Integer; var Back: Integer)
    begin
        M[i1, i2, i3] := NewValue;
        Back := M[i1, i2, i3];
    end;

    local procedure Fail(var Texts: Text): Text
    var
        Code: Text;
    begin
        Code := GetLastErrorCode();
        if StrPos(Texts, GetLastErrorText()) = 0 then
            Texts += GetLastErrorText() + ' | ';
        ClearLastError();
        exit('ERR ' + Code);
    end;
}
