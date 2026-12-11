// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Related pins: ArrayParamIndex2D.al and ArrayParamIndex3D.al (array parameters indexed in the caller's coordinates), ArrayLenShapes.al and ArrayLenRuntimeDim.al (ArrayLen reports the caller's shape; runtime dimension argument).
// Context: al-runner PR 10204.
// This file: four-dimensional array parameters called with arrays of the declared shape and of other shapes (callers 2x2x2x2, 3x2x2x2 and 2x2x2x3), for var and by-value parameters.
//   Rank 4 behaves like rank 2 and 3: the callee indexes in the caller's bounds, a var parameter writes the caller's element, a by-value parameter writes its own copy.
codeunit 97955 "LT Array Param 4D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayParam_4D_Var_Caller3x2x2x2_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 2, 2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3x2x2x2(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll4V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryLenC4V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryLenRt4V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '2');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '2');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Var_Caller3x2x2x2_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 2, 2, 2] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill3x2x2x2(A);
        if TryRd4V(A, 1, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 2, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 2, 2, 2, 3, V) then
            Observer.Observe('read 2,2,2,3', Format(V))
        else
            Observer.Observe('read 2,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 3, 1, 1, 1, V) then
            Observer.Observe('read 3,1,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 3, 2, 2, 2, V) then
            Observer.Observe('read 3,2,2,2', Format(V))
        else
            Observer.Observe('read 3,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 1, 1, 1, 3, V) then
            Observer.Observe('read 1,1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,1,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 1, 2, 1, 1, V) then
            Observer.Observe('read 1,2,1,1', Format(V))
        else
            Observer.Observe('read 1,2,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 3, 2, 2, 3, V) then
            Observer.Observe('read 3,2,2,3', Format(V))
        else
            Observer.Observe('read 3,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 0, 1, 1, 1, V) then
            Observer.Observe('read 0,1,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 1, 1, 1, 0, V) then
            Observer.Observe('read 1,1,1,0', Format(V))
        else
            Observer.Observe('read 1,1,1,0', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4V(A, 4, 1, 1, 1, V) then
            Observer.Observe('read 4,1,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 1, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 2, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2,2', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 2, 2, 2, 3, 9000, V) then
            Observer.Observe('write 2,2,2,3', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 3, 1, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 3,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 3, 2, 2, 2, 9000, V) then
            Observer.Observe('write 3,2,2,2', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 1, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,1,3', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 1, 2, 1, 1, 9000, V) then
            Observer.Observe('write 1,2,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,2,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 3, 2, 2, 3, 9000, V) then
            Observer.Observe('write 3,2,2,3', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 0, 1, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 0,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 1, 1, 1, 0, 9000, V) then
            Observer.Observe('write 1,1,1,0', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,0', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4V(A, 4, 1, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 4,1,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1,1', '1111');
        Observer.Expect('read 2,2,2,2', '2222');
        Observer.Expect('read 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,1,1,1', '3111');
        Observer.Expect('read 3,2,2,2', '3222');
        Observer.Expect('read 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,2,1,1', '1211');
        Observer.Expect('read 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,1', 'back=9000 1,1,1,1=9000;');
        Observer.Expect('write 2,2,2,2', 'back=9000 2,2,2,2=9000;');
        Observer.Expect('write 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,1,1,1', 'back=9000 3,1,1,1=9000;');
        Observer.Expect('write 3,2,2,2', 'back=9000 3,2,2,2=9000;');
        Observer.Expect('write 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,2,1,1', 'back=9000 1,2,1,1=9000;');
        Observer.Expect('write 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Value_Caller3x2x2x2_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 2, 2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3x2x2x2(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll4B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryLenC4B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryLenRt4B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '2');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '2');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Value_Caller3x2x2x2_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 2, 2, 2] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill3x2x2x2(A);
        if TryRd4B(A, 1, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 2, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 2, 2, 2, 3, V) then
            Observer.Observe('read 2,2,2,3', Format(V))
        else
            Observer.Observe('read 2,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 3, 1, 1, 1, V) then
            Observer.Observe('read 3,1,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 3, 2, 2, 2, V) then
            Observer.Observe('read 3,2,2,2', Format(V))
        else
            Observer.Observe('read 3,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 1, 1, 1, 3, V) then
            Observer.Observe('read 1,1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,1,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 1, 2, 1, 1, V) then
            Observer.Observe('read 1,2,1,1', Format(V))
        else
            Observer.Observe('read 1,2,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 3, 2, 2, 3, V) then
            Observer.Observe('read 3,2,2,3', Format(V))
        else
            Observer.Observe('read 3,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 0, 1, 1, 1, V) then
            Observer.Observe('read 0,1,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 1, 1, 1, 0, V) then
            Observer.Observe('read 1,1,1,0', Format(V))
        else
            Observer.Observe('read 1,1,1,0', Fail(Texts));
        Fill3x2x2x2(A);
        if TryRd4B(A, 4, 1, 1, 1, V) then
            Observer.Observe('read 4,1,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 1, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 2, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2,2', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 2, 2, 2, 3, 9000, V) then
            Observer.Observe('write 2,2,2,3', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 3, 1, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 3,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 3, 2, 2, 2, 9000, V) then
            Observer.Observe('write 3,2,2,2', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,2', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 1, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,1,3', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 1, 2, 1, 1, 9000, V) then
            Observer.Observe('write 1,2,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,2,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 3, 2, 2, 3, 9000, V) then
            Observer.Observe('write 3,2,2,3', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,3', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 0, 1, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 0,1,1,1', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 1, 1, 1, 0, 9000, V) then
            Observer.Observe('write 1,1,1,0', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,0', Fail(Texts));
        Fill3x2x2x2(A);
        if TryWr4B(A, 4, 1, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1,1', 'back=' + Format(V) + ' ' + Diff3x2x2x2(A))
        else
            Observer.Observe('write 4,1,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1,1', '1111');
        Observer.Expect('read 2,2,2,2', '2222');
        Observer.Expect('read 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,1,1,1', '3111');
        Observer.Expect('read 3,2,2,2', '3222');
        Observer.Expect('read 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,2,1,1', '1211');
        Observer.Expect('read 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,1', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2,2', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,1,1,1', 'back=9000 unchanged');
        Observer.Expect('write 3,2,2,2', 'back=9000 unchanged');
        Observer.Expect('write 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,2,1,1', 'back=9000 unchanged');
        Observer.Expect('write 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Var_Caller2x2x2x3_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 3] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x2x2x3(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll4V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryLenC4V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryLenRt4V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '3');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '3');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Var_Caller2x2x2x3_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 3] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill2x2x2x3(A);
        if TryRd4V(A, 1, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 2, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 2, 2, 2, 3, V) then
            Observer.Observe('read 2,2,2,3', Format(V))
        else
            Observer.Observe('read 2,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 3, 1, 1, 1, V) then
            Observer.Observe('read 3,1,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 3, 2, 2, 2, V) then
            Observer.Observe('read 3,2,2,2', Format(V))
        else
            Observer.Observe('read 3,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 1, 1, 1, 3, V) then
            Observer.Observe('read 1,1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,1,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 1, 2, 1, 1, V) then
            Observer.Observe('read 1,2,1,1', Format(V))
        else
            Observer.Observe('read 1,2,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 3, 2, 2, 3, V) then
            Observer.Observe('read 3,2,2,3', Format(V))
        else
            Observer.Observe('read 3,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 0, 1, 1, 1, V) then
            Observer.Observe('read 0,1,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 1, 1, 1, 0, V) then
            Observer.Observe('read 1,1,1,0', Format(V))
        else
            Observer.Observe('read 1,1,1,0', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4V(A, 4, 1, 1, 1, V) then
            Observer.Observe('read 4,1,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 1, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 2, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 2,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 2, 2, 2, 3, 9000, V) then
            Observer.Observe('write 2,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 2,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 3, 1, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 3,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 3, 2, 2, 2, 9000, V) then
            Observer.Observe('write 3,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 3,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 1, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,1,3', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,1,1,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 1, 2, 1, 1, 9000, V) then
            Observer.Observe('write 1,2,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,2,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 3, 2, 2, 3, 9000, V) then
            Observer.Observe('write 3,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 3,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 0, 1, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 0,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 1, 1, 1, 0, 9000, V) then
            Observer.Observe('write 1,1,1,0', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,1,1,0', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4V(A, 4, 1, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 4,1,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1,1', '1111');
        Observer.Expect('read 2,2,2,2', '2222');
        Observer.Expect('read 2,2,2,3', '2223');
        Observer.Expect('read 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,3', '1113');
        Observer.Expect('read 1,2,1,1', '1211');
        Observer.Expect('read 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,1', 'back=9000 1,1,1,1=9000;');
        Observer.Expect('write 2,2,2,2', 'back=9000 2,2,2,2=9000;');
        Observer.Expect('write 2,2,2,3', 'back=9000 2,2,2,3=9000;');
        Observer.Expect('write 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,3', 'back=9000 1,1,1,3=9000;');
        Observer.Expect('write 1,2,1,1', 'back=9000 1,2,1,1=9000;');
        Observer.Expect('write 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Value_Caller2x2x2x3_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 3] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x2x2x3(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll4B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryLenC4B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryLenRt4B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '3');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '3');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Value_Caller2x2x2x3_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 3] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill2x2x2x3(A);
        if TryRd4B(A, 1, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 2, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 2, 2, 2, 3, V) then
            Observer.Observe('read 2,2,2,3', Format(V))
        else
            Observer.Observe('read 2,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 3, 1, 1, 1, V) then
            Observer.Observe('read 3,1,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 3, 2, 2, 2, V) then
            Observer.Observe('read 3,2,2,2', Format(V))
        else
            Observer.Observe('read 3,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 1, 1, 1, 3, V) then
            Observer.Observe('read 1,1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,1,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 1, 2, 1, 1, V) then
            Observer.Observe('read 1,2,1,1', Format(V))
        else
            Observer.Observe('read 1,2,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 3, 2, 2, 3, V) then
            Observer.Observe('read 3,2,2,3', Format(V))
        else
            Observer.Observe('read 3,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 0, 1, 1, 1, V) then
            Observer.Observe('read 0,1,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 1, 1, 1, 0, V) then
            Observer.Observe('read 1,1,1,0', Format(V))
        else
            Observer.Observe('read 1,1,1,0', Fail(Texts));
        Fill2x2x2x3(A);
        if TryRd4B(A, 4, 1, 1, 1, V) then
            Observer.Observe('read 4,1,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 1, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 2, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 2,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 2, 2, 2, 3, 9000, V) then
            Observer.Observe('write 2,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 2,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 3, 1, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 3,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 3, 2, 2, 2, 9000, V) then
            Observer.Observe('write 3,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 3,2,2,2', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 1, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,1,3', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,1,1,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 1, 2, 1, 1, 9000, V) then
            Observer.Observe('write 1,2,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,2,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 3, 2, 2, 3, 9000, V) then
            Observer.Observe('write 3,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 3,2,2,3', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 0, 1, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 0,1,1,1', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 1, 1, 1, 0, 9000, V) then
            Observer.Observe('write 1,1,1,0', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 1,1,1,0', Fail(Texts));
        Fill2x2x2x3(A);
        if TryWr4B(A, 4, 1, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x3(A))
        else
            Observer.Observe('write 4,1,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1,1', '1111');
        Observer.Expect('read 2,2,2,2', '2222');
        Observer.Expect('read 2,2,2,3', '2223');
        Observer.Expect('read 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,3', '1113');
        Observer.Expect('read 1,2,1,1', '1211');
        Observer.Expect('read 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,1', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2,2', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2,3', 'back=9000 unchanged');
        Observer.Expect('write 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,3', 'back=9000 unchanged');
        Observer.Expect('write 1,2,1,1', 'back=9000 unchanged');
        Observer.Expect('write 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Var_Caller2x2x2x2_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x2x2x2(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll4V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryLenC4V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryLenRt4V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '2');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '2');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Var_Caller2x2x2x2_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 2] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill2x2x2x2(A);
        if TryRd4V(A, 1, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 2, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 2, 2, 2, 3, V) then
            Observer.Observe('read 2,2,2,3', Format(V))
        else
            Observer.Observe('read 2,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 3, 1, 1, 1, V) then
            Observer.Observe('read 3,1,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 3, 2, 2, 2, V) then
            Observer.Observe('read 3,2,2,2', Format(V))
        else
            Observer.Observe('read 3,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 1, 1, 1, 3, V) then
            Observer.Observe('read 1,1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,1,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 1, 2, 1, 1, V) then
            Observer.Observe('read 1,2,1,1', Format(V))
        else
            Observer.Observe('read 1,2,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 3, 2, 2, 3, V) then
            Observer.Observe('read 3,2,2,3', Format(V))
        else
            Observer.Observe('read 3,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 0, 1, 1, 1, V) then
            Observer.Observe('read 0,1,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 1, 1, 1, 0, V) then
            Observer.Observe('read 1,1,1,0', Format(V))
        else
            Observer.Observe('read 1,1,1,0', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4V(A, 4, 1, 1, 1, V) then
            Observer.Observe('read 4,1,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 1, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 2, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 2, 2, 2, 3, 9000, V) then
            Observer.Observe('write 2,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 3, 1, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 3,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 3, 2, 2, 2, 9000, V) then
            Observer.Observe('write 3,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 1, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,1,3', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 1, 2, 1, 1, 9000, V) then
            Observer.Observe('write 1,2,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,2,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 3, 2, 2, 3, 9000, V) then
            Observer.Observe('write 3,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 0, 1, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 0,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 1, 1, 1, 0, 9000, V) then
            Observer.Observe('write 1,1,1,0', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,0', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4V(A, 4, 1, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 4,1,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1,1', '1111');
        Observer.Expect('read 2,2,2,2', '2222');
        Observer.Expect('read 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,2,1,1', '1211');
        Observer.Expect('read 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,1', 'back=9000 1,1,1,1=9000;');
        Observer.Expect('write 2,2,2,2', 'back=9000 2,2,2,2=9000;');
        Observer.Expect('write 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,2,1,1', 'back=9000 1,2,1,1=9000;');
        Observer.Expect('write 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Value_Caller2x2x2x2_Len()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2x2x2x2(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll4B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryLenC4B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryLenRt4B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '2');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '2');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayParam_4D_Value_Caller2x2x2x2_ReadWrite()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 2, 2] of Integer;
        V: Integer;
        Texts: Text;
    begin
        Fill2x2x2x2(A);
        if TryRd4B(A, 1, 1, 1, 1, V) then
            Observer.Observe('read 1,1,1,1', Format(V))
        else
            Observer.Observe('read 1,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 2, 2, 2, 2, V) then
            Observer.Observe('read 2,2,2,2', Format(V))
        else
            Observer.Observe('read 2,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 2, 2, 2, 3, V) then
            Observer.Observe('read 2,2,2,3', Format(V))
        else
            Observer.Observe('read 2,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 3, 1, 1, 1, V) then
            Observer.Observe('read 3,1,1,1', Format(V))
        else
            Observer.Observe('read 3,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 3, 2, 2, 2, V) then
            Observer.Observe('read 3,2,2,2', Format(V))
        else
            Observer.Observe('read 3,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 1, 1, 1, 3, V) then
            Observer.Observe('read 1,1,1,3', Format(V))
        else
            Observer.Observe('read 1,1,1,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 1, 2, 1, 1, V) then
            Observer.Observe('read 1,2,1,1', Format(V))
        else
            Observer.Observe('read 1,2,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 3, 2, 2, 3, V) then
            Observer.Observe('read 3,2,2,3', Format(V))
        else
            Observer.Observe('read 3,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 0, 1, 1, 1, V) then
            Observer.Observe('read 0,1,1,1', Format(V))
        else
            Observer.Observe('read 0,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 1, 1, 1, 0, V) then
            Observer.Observe('read 1,1,1,0', Format(V))
        else
            Observer.Observe('read 1,1,1,0', Fail(Texts));
        Fill2x2x2x2(A);
        if TryRd4B(A, 4, 1, 1, 1, V) then
            Observer.Observe('read 4,1,1,1', Format(V))
        else
            Observer.Observe('read 4,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 1, 1, 1, 1, 9000, V) then
            Observer.Observe('write 1,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 2, 2, 2, 2, 9000, V) then
            Observer.Observe('write 2,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 2, 2, 2, 3, 9000, V) then
            Observer.Observe('write 2,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 2,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 3, 1, 1, 1, 9000, V) then
            Observer.Observe('write 3,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 3,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 3, 2, 2, 2, 9000, V) then
            Observer.Observe('write 3,2,2,2', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,2', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 1, 1, 1, 3, 9000, V) then
            Observer.Observe('write 1,1,1,3', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 1, 2, 1, 1, 9000, V) then
            Observer.Observe('write 1,2,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,2,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 3, 2, 2, 3, 9000, V) then
            Observer.Observe('write 3,2,2,3', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 3,2,2,3', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 0, 1, 1, 1, 9000, V) then
            Observer.Observe('write 0,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 0,1,1,1', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 1, 1, 1, 0, 9000, V) then
            Observer.Observe('write 1,1,1,0', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 1,1,1,0', Fail(Texts));
        Fill2x2x2x2(A);
        if TryWr4B(A, 4, 1, 1, 1, 9000, V) then
            Observer.Observe('write 4,1,1,1', 'back=' + Format(V) + ' ' + Diff2x2x2x2(A))
        else
            Observer.Observe('write 4,1,1,1', Fail(Texts));
        Observer.Observe('error texts', Texts);
        Observer.Expect('read 1,1,1,1', '1111');
        Observer.Expect('read 2,2,2,2', '2222');
        Observer.Expect('read 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,2,1,1', '1211');
        Observer.Expect('read 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('read 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('read 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('read 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,1', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2,2', 'back=9000 unchanged');
        Observer.Expect('write 2,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 3,2,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,2,1,1', 'back=9000 unchanged');
        Observer.Expect('write 3,2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('write 0,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('write 1,1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('write 4,1,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    local procedure Fill3x2x2x2(var A: array[3, 2, 2, 2] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
        s: Integer;
    begin
        for p := 1 to 3 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    for s := 1 to 2 do
                        A[p, q, r, s] := 1000 * p + 100 * q + 10 * r + s;
    end;

    local procedure Diff3x2x2x2(var A: array[3, 2, 2, 2] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        s: Integer;
        Result: Text;
    begin
        for p := 1 to 3 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    for s := 1 to 2 do
                        if A[p, q, r, s] <> 1000 * p + 100 * q + 10 * r + s then
                            Result += Format(p) + ',' + Format(q) + ',' + Format(r) + ',' + Format(s) + '=' + Format(A[p, q, r, s]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill2x2x2x3(var A: array[2, 2, 2, 3] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
        s: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    for s := 1 to 3 do
                        A[p, q, r, s] := 1000 * p + 100 * q + 10 * r + s;
    end;

    local procedure Diff2x2x2x3(var A: array[2, 2, 2, 3] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        s: Integer;
        Result: Text;
    begin
        for p := 1 to 2 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    for s := 1 to 3 do
                        if A[p, q, r, s] <> 1000 * p + 100 * q + 10 * r + s then
                            Result += Format(p) + ',' + Format(q) + ',' + Format(r) + ',' + Format(s) + '=' + Format(A[p, q, r, s]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill2x2x2x2(var A: array[2, 2, 2, 2] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
        s: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    for s := 1 to 2 do
                        A[p, q, r, s] := 1000 * p + 100 * q + 10 * r + s;
    end;

    local procedure Diff2x2x2x2(var A: array[2, 2, 2, 2] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        s: Integer;
        Result: Text;
    begin
        for p := 1 to 2 do
            for q := 1 to 2 do
                for r := 1 to 2 do
                    for s := 1 to 2 do
                        if A[p, q, r, s] <> 1000 * p + 100 * q + 10 * r + s then
                            Result += Format(p) + ',' + Format(q) + ',' + Format(r) + ',' + Format(s) + '=' + Format(A[p, q, r, s]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    [TryFunction]
    local procedure TryLenRt4V(var M: array[2, 2, 2, 3] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC4V(var M: array[2, 2, 2, 3] of Integer; Which: Integer; var R: Integer)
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
            5:
                R := ArrayLen(M, 5);
        end;
    end;

    [TryFunction]
    local procedure TryLenAll4V(var M: array[2, 2, 2, 3] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryRd4V(var M: array[2, 2, 2, 3] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer; var V: Integer)
    begin
        V := M[i1, i2, i3, i4];
    end;

    [TryFunction]
    local procedure TryWr4V(var M: array[2, 2, 2, 3] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer; NewValue: Integer; var Back: Integer)
    begin
        M[i1, i2, i3, i4] := NewValue;
        Back := M[i1, i2, i3, i4];
    end;

    [TryFunction]
    local procedure TryLenRt4B(M: array[2, 2, 2, 3] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC4B(M: array[2, 2, 2, 3] of Integer; Which: Integer; var R: Integer)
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
            5:
                R := ArrayLen(M, 5);
        end;
    end;

    [TryFunction]
    local procedure TryLenAll4B(M: array[2, 2, 2, 3] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryRd4B(M: array[2, 2, 2, 3] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer; var V: Integer)
    begin
        V := M[i1, i2, i3, i4];
    end;

    [TryFunction]
    local procedure TryWr4B(M: array[2, 2, 2, 3] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer; NewValue: Integer; var Back: Integer)
    begin
        M[i1, i2, i3, i4] := NewValue;
        Back := M[i1, i2, i3, i4];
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
