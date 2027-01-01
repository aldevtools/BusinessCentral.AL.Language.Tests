// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-arraylen-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// ArrayLen(M) and ArrayLen(M, Dimension) on an array parameter, for the caller shapes that ArrayLenShapes.al, ArrayParamOtherCount.al, ArrayParam4D.al and ArrayLenRuntimeDim.al do not cover:
//   rank 1 (declared array[5]) called with array[1], array[3], array[5] and array[8]; rank 2 (declared array[3, 4]) with 1x1, 1x12, 12x1 and 6x2; rank 3 (declared array[2, 3, 4]) with 1x1x1, 24x1x1, 1x1x24, 2x2x6 and 3x4x2;
//   rank 4 (declared array[2, 2, 2, 2]) with 1x1x1x1, 16x1x1x1, 1x1x1x16, 4x4x1x1 and 1x2x2x4. Every shape for a 'var' parameter and for a by-value parameter.
//   Per shape: ArrayLen without a dimension, with the constant dimensions 0 to rank + 1 and with run-time dimensions -1 to rank + 1, then the element at the caller's last cell and the element at the declared last cell.
// BC versions: 27, 28, 29

codeunit 99705 "LT Array Len Param Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Integer;

    [Test]
    procedure ArrayLen_Param1D_Var_Caller1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_1(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1V(A, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1V(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Var_Caller3()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_3(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1V(A, 3) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1V(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '3');
        Observer.Expect('all', '3');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '3');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Var_Caller5()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_5(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1V(A, 5) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1V(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '5');
        Observer.Expect('all', '5');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '5');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '5');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '5');
        Observer.Expect('read declared last', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Var_Caller8()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_8(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1V(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1V(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1V(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1V(A, 8) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1V(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '8');
        Observer.Expect('all', '8');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '8');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '8');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '8');
        Observer.Expect('read declared last', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Value_Caller1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_1(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1B(A, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1B(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Value_Caller3()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_3(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1B(A, 3) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1B(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '3');
        Observer.Expect('all', '3');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '3');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Value_Caller5()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_5(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1B(A, 5) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1B(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '5');
        Observer.Expect('all', '5');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '5');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '5');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '5');
        Observer.Expect('read declared last', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param1D_Value_Caller8()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill1_8(A);
        Observer.Observe('caller all', Format(ArrayLen(A)));
        if TryLenAll1B(A, R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 2 do
            if TryLenC1B(A, D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 2 do
            if TryLenRt1B(A, D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        if TryRd1B(A, 8) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd1B(A, 5) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '8');
        Observer.Expect('all', '8');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '8');
        Observer.Expect('const d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('const d2|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '8');
        Observer.Expect('rt d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('rt d2|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '8');
        Observer.Expect('read declared last', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Var_Caller1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_1x1(A);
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
        if TryRd2V(A, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2V(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '11');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Var_Caller1x12()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 12] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_1x12(A);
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
        if TryRd2V(A, 1, 12) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2V(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '12');
        Observer.Expect('all', '12');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '12');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '12');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '22');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Var_Caller12x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[12, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_12x1(A);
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
        if TryRd2V(A, 12, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2V(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '12');
        Observer.Expect('all', '12');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '12');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '12');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '121');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Var_Caller6x2()
    var
        Observer: Codeunit "Probe Observer";
        A: array[6, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_6x2(A);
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
        if TryRd2V(A, 6, 2) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2V(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '12');
        Observer.Expect('all', '12');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '6');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '6');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '62');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_Caller1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_1x1(A);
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
        if TryRd2B(A, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2B(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '11');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_Caller1x12()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 12] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_1x12(A);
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
        if TryRd2B(A, 1, 12) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2B(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '12');
        Observer.Expect('all', '12');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '12');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '12');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '22');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_Caller12x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[12, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_12x1(A);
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
        if TryRd2B(A, 12, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2B(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '12');
        Observer.Expect('all', '12');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '12');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '12');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '121');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param2D_Value_Caller6x2()
    var
        Observer: Codeunit "Probe Observer";
        A: array[6, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill2_6x2(A);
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
        if TryRd2B(A, 6, 2) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd2B(A, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '12');
        Observer.Expect('all', '12');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '6');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('const d3|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '6');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('rt d3|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '62');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_Caller1x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_1x1x1(A);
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
        if TryRd3V(A, 1, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3V(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '111');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_Caller24x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[24, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_24x1x1(A);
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
        if TryRd3V(A, 24, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3V(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '24');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '24');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '2411');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_Caller1x1x24()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 24] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_1x1x24(A);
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
        if TryRd3V(A, 1, 1, 24) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3V(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '24');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '24');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '134');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_Caller2x2x6()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 6] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_2x2x6(A);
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
        if TryRd3V(A, 2, 2, 6) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3V(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '6');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '6');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '226');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Var_Caller3x4x2()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_3x4x2(A);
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
        if TryRd3V(A, 3, 4, 2) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3V(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '342');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Value_Caller1x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_1x1x1(A);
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
        if TryRd3B(A, 1, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3B(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '111');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Value_Caller24x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[24, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_24x1x1(A);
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
        if TryRd3B(A, 24, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3B(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '24');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '24');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '2411');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Value_Caller1x1x24()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 24] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_1x1x24(A);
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
        if TryRd3B(A, 1, 1, 24) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3B(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '24');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '24');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '134');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Value_Caller2x2x6()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 2, 6] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_2x2x6(A);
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
        if TryRd3B(A, 2, 2, 6) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3B(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '6');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '6');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '226');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param3D_Value_Caller3x4x2()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4, 2] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill3_3x4x2(A);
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
        if TryRd3B(A, 3, 4, 2) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd3B(A, 2, 3, 4) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '24');
        Observer.Expect('all', '24');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('const d4|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('rt d4|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '342');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Var_Caller1x1x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_1x1x1x1(A);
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
        if TryRd4V(A, 1, 1, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4V(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '1');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '1');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1111');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Var_Caller16x1x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[16, 1, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_16x1x1x1(A);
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
        if TryRd4V(A, 16, 1, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4V(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '16');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '1');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '16');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '1');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '16111');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Var_Caller1x1x1x16()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 1, 16] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_1x1x1x16(A);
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
        if TryRd4V(A, 1, 1, 1, 16) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4V(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '16');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '16');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1126');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Var_Caller4x4x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_4x4x1x1(A);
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
        if TryRd4V(A, 4, 4, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4V(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '1');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '1');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '4411');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Var_Caller1x2x2x4()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 2, 2, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_1x2x2x4(A);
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
        if TryRd4V(A, 1, 2, 2, 4) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4V(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '4');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '4');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1224');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Value_Caller1x1x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_1x1x1x1(A);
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
        if TryRd4B(A, 1, 1, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4B(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '1');
        Observer.Expect('all', '1');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '1');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '1');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1111');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Value_Caller16x1x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[16, 1, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_16x1x1x1(A);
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
        if TryRd4B(A, 16, 1, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4B(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '16');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '1');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '16');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '1');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '16111');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Value_Caller1x1x1x16()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 1, 1, 16] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_1x1x1x16(A);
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
        if TryRd4B(A, 1, 1, 1, 16) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4B(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '1');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '16');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '1');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '16');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1126');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Value_Caller4x4x1x1()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 4, 1, 1] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_4x4x1x1(A);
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
        if TryRd4B(A, 4, 4, 1, 1) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4B(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '4');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3', '1');
        Observer.Expect('const d4', '1');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '4');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3', '1');
        Observer.Expect('rt d4', '1');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '4411');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Param4D_Value_Caller1x2x2x4()
    var
        Observer: Codeunit "Probe Observer";
        A: array[1, 2, 2, 4] of Integer;
        D: Integer;
        R: Integer;
    begin
        Fill4_1x2x2x4(A);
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
        if TryRd4B(A, 1, 2, 2, 4) then
            Observer.Observe('read caller last', Format(Got))
        else
            Observer.ObserveError('read caller last');
        if TryRd4B(A, 2, 2, 2, 2) then
            Observer.Observe('read declared last', Format(Got))
        else
            Observer.ObserveError('read declared last');
        Observer.Expect('caller all', '16');
        Observer.Expect('all', '16');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '1');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '4');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '1');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '4');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Expect('read caller last', '1224');
        Observer.Expect('read declared last|text', 'Index out of bounds.');
        Observer.Expect('read declared last|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLenAll1V(var M: array[5] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryLenRt1V(var M: array[5] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC1V(var M: array[5] of Integer; Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(M, 0);
            1:
                R := ArrayLen(M, 1);
            2:
                R := ArrayLen(M, 2);
        end;
    end;

    [TryFunction]
    local procedure TryRd1V(var M: array[5] of Integer; i1: Integer)
    begin
        Got := M[i1];
    end;

    [TryFunction]
    local procedure TryLenAll1B(M: array[5] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryLenRt1B(M: array[5] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC1B(M: array[5] of Integer; Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(M, 0);
            1:
                R := ArrayLen(M, 1);
            2:
                R := ArrayLen(M, 2);
        end;
    end;

    [TryFunction]
    local procedure TryRd1B(M: array[5] of Integer; i1: Integer)
    begin
        Got := M[i1];
    end;

    [TryFunction]
    local procedure TryLenAll2V(var M: array[3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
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
    local procedure TryRd2V(var M: array[3, 4] of Integer; i1: Integer; i2: Integer)
    begin
        Got := M[i1, i2];
    end;

    [TryFunction]
    local procedure TryLenAll2B(M: array[3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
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
    local procedure TryRd2B(M: array[3, 4] of Integer; i1: Integer; i2: Integer)
    begin
        Got := M[i1, i2];
    end;

    [TryFunction]
    local procedure TryLenAll3V(var M: array[2, 3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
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
    local procedure TryRd3V(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer)
    begin
        Got := M[i1, i2, i3];
    end;

    [TryFunction]
    local procedure TryLenAll3B(M: array[2, 3, 4] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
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
    local procedure TryRd3B(M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer)
    begin
        Got := M[i1, i2, i3];
    end;

    [TryFunction]
    local procedure TryLenAll4V(var M: array[2, 2, 2, 2] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryLenRt4V(var M: array[2, 2, 2, 2] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC4V(var M: array[2, 2, 2, 2] of Integer; Which: Integer; var R: Integer)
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
    local procedure TryRd4V(var M: array[2, 2, 2, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer)
    begin
        Got := M[i1, i2, i3, i4];
    end;

    [TryFunction]
    local procedure TryLenAll4B(M: array[2, 2, 2, 2] of Integer; var R: Integer)
    begin
        R := ArrayLen(M);
    end;

    [TryFunction]
    local procedure TryLenRt4B(M: array[2, 2, 2, 2] of Integer; Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(M, Dim);
    end;

    [TryFunction]
    local procedure TryLenC4B(M: array[2, 2, 2, 2] of Integer; Which: Integer; var R: Integer)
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
    local procedure TryRd4B(M: array[2, 2, 2, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer)
    begin
        Got := M[i1, i2, i3, i4];
    end;

    local procedure Fill1_1(var A: array[1] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 1 do
            A[i1] := i1;
    end;

    local procedure Fill1_3(var A: array[3] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 3 do
            A[i1] := i1;
    end;

    local procedure Fill1_5(var A: array[5] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 5 do
            A[i1] := i1;
    end;

    local procedure Fill1_8(var A: array[8] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 8 do
            A[i1] := i1;
    end;

    local procedure Fill2_1x1(var A: array[1, 1] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 1 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure Fill2_1x12(var A: array[1, 12] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 12 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure Fill2_12x1(var A: array[12, 1] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 12 do
            for i2 := 1 to 1 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure Fill2_6x2(var A: array[6, 2] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 6 do
            for i2 := 1 to 2 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure Fill3_1x1x1(var A: array[1, 1, 1] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 1 do
                for i3 := 1 to 1 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill3_24x1x1(var A: array[24, 1, 1] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 24 do
            for i2 := 1 to 1 do
                for i3 := 1 to 1 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill3_1x1x24(var A: array[1, 1, 24] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 1 do
                for i3 := 1 to 24 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill3_2x2x6(var A: array[2, 2, 6] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 2 do
            for i2 := 1 to 2 do
                for i3 := 1 to 6 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill3_3x4x2(var A: array[3, 4, 2] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 3 do
            for i2 := 1 to 4 do
                for i3 := 1 to 2 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill4_1x1x1x1(var A: array[1, 1, 1, 1] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 1 do
                for i3 := 1 to 1 do
                    for i4 := 1 to 1 do
                        A[i1, i2, i3, i4] := i1 * 1000 + i2 * 100 + i3 * 10 + i4;
    end;

    local procedure Fill4_16x1x1x1(var A: array[16, 1, 1, 1] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 16 do
            for i2 := 1 to 1 do
                for i3 := 1 to 1 do
                    for i4 := 1 to 1 do
                        A[i1, i2, i3, i4] := i1 * 1000 + i2 * 100 + i3 * 10 + i4;
    end;

    local procedure Fill4_1x1x1x16(var A: array[1, 1, 1, 16] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 1 do
                for i3 := 1 to 1 do
                    for i4 := 1 to 16 do
                        A[i1, i2, i3, i4] := i1 * 1000 + i2 * 100 + i3 * 10 + i4;
    end;

    local procedure Fill4_4x4x1x1(var A: array[4, 4, 1, 1] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 4 do
            for i2 := 1 to 4 do
                for i3 := 1 to 1 do
                    for i4 := 1 to 1 do
                        A[i1, i2, i3, i4] := i1 * 1000 + i2 * 100 + i3 * 10 + i4;
    end;

    local procedure Fill4_1x2x2x4(var A: array[1, 2, 2, 4] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 1 do
            for i2 := 1 to 2 do
                for i3 := 1 to 2 do
                    for i4 := 1 to 4 do
                        A[i1, i2, i3, i4] := i1 * 1000 + i2 * 100 + i3 * 10 + i4;
    end;

}
