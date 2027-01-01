// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-arraylen-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 74603 "LT ClT Rec" (collections/Fixtures.al)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers; every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// ArrayLen(Array, Dimension) with a dimension that is not a constant (al-runner issue 10152): the dimension is a local, a
// parameter or an expression; dimensions 1..n give the length, -1, 0 and n+1 raise. 1-D, 2-D and 3-D local arrays of Integer,
// Text, Code and Record, global arrays, and a one-dimensional array parameter called with a smaller and a larger array.
// BC versions: 27, 28, 29

codeunit 97951 "LT ArrayLen Runtime Dim"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        G1: array[4] of Integer;
        G2: array[2, 5] of Code[10];

    [Test]
    procedure ArrayLen_LocalDim_Integer()
    var
        Observer: Codeunit "Probe Observer";
        I1: array[5] of Integer;
        I2: array[3, 4] of Integer;
        I3: array[2, 3, 4] of Integer;
        D: Integer;
    begin
        for D := -1 to 2 do
            if (D >= 1) and (D <= 1) then
                Observer.Observe('i1 d' + Format(D), Format(ArrayLen(I1, D)))
            else begin
                asserterror Observer.Observe('i1 d' + Format(D), Format(ArrayLen(I1, D)));
                Observer.ObserveError('i1 d' + Format(D));
            end;
        for D := -1 to 3 do
            if (D >= 1) and (D <= 2) then
                Observer.Observe('i2 d' + Format(D), Format(ArrayLen(I2, D)))
            else begin
                asserterror Observer.Observe('i2 d' + Format(D), Format(ArrayLen(I2, D)));
                Observer.ObserveError('i2 d' + Format(D));
            end;
        for D := -1 to 4 do
            if (D >= 1) and (D <= 3) then
                Observer.Observe('i3 d' + Format(D), Format(ArrayLen(I3, D)))
            else begin
                asserterror Observer.Observe('i3 d' + Format(D), Format(ArrayLen(I3, D)));
                Observer.ObserveError('i3 d' + Format(D));
            end;
        Observer.Expect('i1 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('i1 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('i1 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('i1 d0|code', 'OutsidePermittedRange');
        Observer.Expect('i1 d1', '5');
        Observer.Expect('i1 d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('i1 d2|code', 'OutsidePermittedRange');
        Observer.Expect('i2 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('i2 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('i2 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('i2 d0|code', 'OutsidePermittedRange');
        Observer.Expect('i2 d1', '3');
        Observer.Expect('i2 d2', '4');
        Observer.Expect('i2 d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('i2 d3|code', 'OutsidePermittedRange');
        Observer.Expect('i3 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('i3 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('i3 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('i3 d0|code', 'OutsidePermittedRange');
        Observer.Expect('i3 d1', '2');
        Observer.Expect('i3 d2', '3');
        Observer.Expect('i3 d3', '4');
        Observer.Expect('i3 d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('i3 d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_LocalDim_Text()
    var
        Observer: Codeunit "Probe Observer";
        T1: array[6] of Text[10];
        T2: array[2, 7] of Text[10];
        T3: array[2, 2, 3] of Text[10];
        D: Integer;
    begin
        for D := -1 to 2 do
            if (D >= 1) and (D <= 1) then
                Observer.Observe('t1 d' + Format(D), Format(ArrayLen(T1, D)))
            else begin
                asserterror Observer.Observe('t1 d' + Format(D), Format(ArrayLen(T1, D)));
                Observer.ObserveError('t1 d' + Format(D));
            end;
        for D := -1 to 3 do
            if (D >= 1) and (D <= 2) then
                Observer.Observe('t2 d' + Format(D), Format(ArrayLen(T2, D)))
            else begin
                asserterror Observer.Observe('t2 d' + Format(D), Format(ArrayLen(T2, D)));
                Observer.ObserveError('t2 d' + Format(D));
            end;
        for D := -1 to 4 do
            if (D >= 1) and (D <= 3) then
                Observer.Observe('t3 d' + Format(D), Format(ArrayLen(T3, D)))
            else begin
                asserterror Observer.Observe('t3 d' + Format(D), Format(ArrayLen(T3, D)));
                Observer.ObserveError('t3 d' + Format(D));
            end;
        Observer.Expect('t1 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('t1 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('t1 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('t1 d0|code', 'OutsidePermittedRange');
        Observer.Expect('t1 d1', '6');
        Observer.Expect('t1 d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('t1 d2|code', 'OutsidePermittedRange');
        Observer.Expect('t2 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('t2 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('t2 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('t2 d0|code', 'OutsidePermittedRange');
        Observer.Expect('t2 d1', '2');
        Observer.Expect('t2 d2', '7');
        Observer.Expect('t2 d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('t2 d3|code', 'OutsidePermittedRange');
        Observer.Expect('t3 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('t3 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('t3 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('t3 d0|code', 'OutsidePermittedRange');
        Observer.Expect('t3 d1', '2');
        Observer.Expect('t3 d2', '2');
        Observer.Expect('t3 d3', '3');
        Observer.Expect('t3 d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('t3 d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_LocalDim_Code()
    var
        Observer: Codeunit "Probe Observer";
        C1: array[4] of Code[20];
        C2: array[5, 2] of Code[20];
        C3: array[3, 1, 2] of Code[20];
        D: Integer;
    begin
        for D := -1 to 2 do
            if (D >= 1) and (D <= 1) then
                Observer.Observe('c1 d' + Format(D), Format(ArrayLen(C1, D)))
            else begin
                asserterror Observer.Observe('c1 d' + Format(D), Format(ArrayLen(C1, D)));
                Observer.ObserveError('c1 d' + Format(D));
            end;
        for D := -1 to 3 do
            if (D >= 1) and (D <= 2) then
                Observer.Observe('c2 d' + Format(D), Format(ArrayLen(C2, D)))
            else begin
                asserterror Observer.Observe('c2 d' + Format(D), Format(ArrayLen(C2, D)));
                Observer.ObserveError('c2 d' + Format(D));
            end;
        for D := -1 to 4 do
            if (D >= 1) and (D <= 3) then
                Observer.Observe('c3 d' + Format(D), Format(ArrayLen(C3, D)))
            else begin
                asserterror Observer.Observe('c3 d' + Format(D), Format(ArrayLen(C3, D)));
                Observer.ObserveError('c3 d' + Format(D));
            end;
        Observer.Expect('c1 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('c1 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('c1 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('c1 d0|code', 'OutsidePermittedRange');
        Observer.Expect('c1 d1', '4');
        Observer.Expect('c1 d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('c1 d2|code', 'OutsidePermittedRange');
        Observer.Expect('c2 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('c2 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('c2 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('c2 d0|code', 'OutsidePermittedRange');
        Observer.Expect('c2 d1', '5');
        Observer.Expect('c2 d2', '2');
        Observer.Expect('c2 d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('c2 d3|code', 'OutsidePermittedRange');
        Observer.Expect('c3 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('c3 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('c3 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('c3 d0|code', 'OutsidePermittedRange');
        Observer.Expect('c3 d1', '3');
        Observer.Expect('c3 d2', '1');
        Observer.Expect('c3 d3', '2');
        Observer.Expect('c3 d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('c3 d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_LocalDim_Record()
    var
        Observer: Codeunit "Probe Observer";
        R1: array[3] of Record "LT ClT Rec";
        R2: array[2, 3] of Record "LT ClT Rec";
        R3: array[2, 2, 2] of Record "LT ClT Rec";
        D: Integer;
    begin
        for D := -1 to 2 do
            if (D >= 1) and (D <= 1) then
                Observer.Observe('r1 d' + Format(D), Format(ArrayLen(R1, D)))
            else begin
                asserterror Observer.Observe('r1 d' + Format(D), Format(ArrayLen(R1, D)));
                Observer.ObserveError('r1 d' + Format(D));
            end;
        for D := -1 to 3 do
            if (D >= 1) and (D <= 2) then
                Observer.Observe('r2 d' + Format(D), Format(ArrayLen(R2, D)))
            else begin
                asserterror Observer.Observe('r2 d' + Format(D), Format(ArrayLen(R2, D)));
                Observer.ObserveError('r2 d' + Format(D));
            end;
        for D := -1 to 4 do
            if (D >= 1) and (D <= 3) then
                Observer.Observe('r3 d' + Format(D), Format(ArrayLen(R3, D)))
            else begin
                asserterror Observer.Observe('r3 d' + Format(D), Format(ArrayLen(R3, D)));
                Observer.ObserveError('r3 d' + Format(D));
            end;
        Observer.Expect('r1 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 1.');
        Observer.Expect('r1 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('r1 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('r1 d0|code', 'OutsidePermittedRange');
        Observer.Expect('r1 d1', '3');
        Observer.Expect('r1 d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('r1 d2|code', 'OutsidePermittedRange');
        Observer.Expect('r2 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('r2 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('r2 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('r2 d0|code', 'OutsidePermittedRange');
        Observer.Expect('r2 d1', '2');
        Observer.Expect('r2 d2', '3');
        Observer.Expect('r2 d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('r2 d3|code', 'OutsidePermittedRange');
        Observer.Expect('r3 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('r3 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('r3 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('r3 d0|code', 'OutsidePermittedRange');
        Observer.Expect('r3 d1', '2');
        Observer.Expect('r3 d2', '2');
        Observer.Expect('r3 d3', '2');
        Observer.Expect('r3 d4|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('r3 d4|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimForms()
    var
        Observer: Codeunit "Probe Observer";
        A1: array[5] of Integer;
        A2: array[3, 4] of Integer;
        A3: array[2, 3, 4] of Text;
        D: Integer;
    begin
        // the dimension as a parameter
        Observer.Observe('param 2d d1', Format(LenParam(1)));
        Observer.Observe('param 2d d2', Format(LenParam(2)));
        asserterror Observer.Observe('param 2d d3', Format(LenParam(3)));
        Observer.ObserveError('param 2d d3');
        asserterror Observer.Observe('param 2d d0', Format(LenParam(0)));
        Observer.ObserveError('param 2d d0');
        // the array and the dimension as parameters
        Observer.Observe('array param d2', Format(LenOfArray(A2, 2)));
        asserterror Observer.Observe('array param d3', Format(LenOfArray(A2, 3)));
        Observer.ObserveError('array param d3');
        // the dimension as an expression
        D := 1;
        Observer.Observe('expr d+1', Format(ArrayLen(A2, D + 1)));
        Observer.Observe('expr 3d d+2', Format(ArrayLen(A3, D + 2)));
        Observer.Observe('expr arraylen', Format(ArrayLen(A3, ArrayLen(A1) - 3)));
        Observer.Observe('expr abs', Format(ArrayLen(A3, Abs(-3))));
        asserterror Observer.Observe('expr d+2', Format(ArrayLen(A2, D + 2)));
        Observer.ObserveError('expr d+2');
        asserterror Observer.Observe('expr d-2', Format(ArrayLen(A2, D - 2)));
        Observer.ObserveError('expr d-2');
        // a 1-D array with a dimension that is not a constant
        D := 1;
        Observer.Observe('1d d1', Format(ArrayLen(A1, D)));
        D := 2;
        asserterror Observer.Observe('1d d2', Format(ArrayLen(A1, D)));
        Observer.ObserveError('1d d2');
        // far out of range
        D := 100;
        asserterror Observer.Observe('2d d100', Format(ArrayLen(A2, D)));
        Observer.ObserveError('2d d100');
        D := -2147483647;
        asserterror Observer.Observe('2d dmin', Format(ArrayLen(A2, D)));
        Observer.ObserveError('2d dmin');
        Observer.Expect('param 2d d1', '3');
        Observer.Expect('param 2d d2', '4');
        Observer.Expect('param 2d d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('param 2d d3|code', 'OutsidePermittedRange');
        Observer.Expect('param 2d d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('param 2d d0|code', 'OutsidePermittedRange');
        Observer.Expect('array param d2', '4');
        Observer.Expect('array param d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('array param d3|code', 'OutsidePermittedRange');
        Observer.Expect('expr d+1', '4');
        Observer.Expect('expr 3d d+2', '4');
        Observer.Expect('expr arraylen', '3');
        Observer.Expect('expr abs', '4');
        Observer.Expect('expr d+2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('expr d+2|code', 'OutsidePermittedRange');
        Observer.Expect('expr d-2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('expr d-2|code', 'OutsidePermittedRange');
        Observer.Expect('1d d1', '5');
        Observer.Expect('1d d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('1d d2|code', 'OutsidePermittedRange');
        Observer.Expect('2d d100|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 100. The permitted range is: from 1 to 2.');
        Observer.Expect('2d d100|code', 'OutsidePermittedRange');
        Observer.Expect('2d dmin|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -2147483647. The permitted range is: from 1 to 2.');
        Observer.Expect('2d dmin|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_DimError_Uncaught()
    var
        A2: array[3, 4] of Integer;
        D: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        // the issue's repro: the error is not caught by asserterror in the same statement
        D := 3;
        asserterror Error('V:[%1]', ArrayLen(A2, D));
        Observer.ObserveError('repro d3');
        D := 2;
        asserterror Error('V:[%1]', ArrayLen(A2, D));
        Observer.ObserveError('repro d2');
        Observer.Expect('repro d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('repro d3|code', 'OutsidePermittedRange');
        Observer.Expect('repro d2|text', 'V:[4]');
        Observer.Expect('repro d2|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_GlobalDim()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
    begin
        for D := -1 to 3 do
            if (D >= 1) and (D <= 2) then
                Observer.Observe('g2 d' + Format(D), Format(ArrayLen(G2, D)))
            else begin
                asserterror Observer.Observe('g2 d' + Format(D), Format(ArrayLen(G2, D)));
                Observer.ObserveError('g2 d' + Format(D));
            end;
        D := 1;
        Observer.Observe('g1 d1', Format(ArrayLen(G1, D)));
        D := 2;
        asserterror Observer.Observe('g1 d2', Format(ArrayLen(G1, D)));
        Observer.ObserveError('g1 d2');
        Observer.Expect('g2 d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2.');
        Observer.Expect('g2 d-1|code', 'OutsidePermittedRange');
        Observer.Expect('g2 d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('g2 d0|code', 'OutsidePermittedRange');
        Observer.Expect('g2 d1', '2');
        Observer.Expect('g2 d2', '5');
        Observer.Expect('g2 d3|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('g2 d3|code', 'OutsidePermittedRange');
        Observer.Expect('g1 d1', '4');
        Observer.Expect('g1 d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('g1 d2|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_OneDimParam_SmallerArgument()
    var
        Observer: Codeunit "Probe Observer";
        Small: array[2] of Integer;
        Large: array[5] of Integer;
    begin
        // a parameter declared array[3] takes the caller's array
        Observer.Observe('var small d1', Format(LenOfOneDim(Small, 1)));
        Observer.Observe('var large d1', Format(LenOfOneDim(Large, 1)));
        Observer.Observe('value small d1', Format(LenOfOneDimValue(Small, 1)));
        asserterror Observer.Observe('var small d2', Format(LenOfOneDim(Small, 2)));
        Observer.ObserveError('var small d2');
        asserterror Observer.Observe('value large d0', Format(LenOfOneDimValue(Large, 0)));
        Observer.ObserveError('value large d0');
        Observer.Expect('var small d1', '2');
        Observer.Expect('var large d1', '5');
        Observer.Expect('value small d1', '2');
        Observer.Expect('var small d2|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 1.');
        Observer.Expect('var small d2|code', 'OutsidePermittedRange');
        Observer.Expect('value large d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 1.');
        Observer.Expect('value large d0|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    local procedure LenOfOneDim(var A: array[3] of Integer; Dim: Integer): Integer
    begin
        exit(ArrayLen(A, Dim));
    end;

    local procedure LenOfOneDimValue(A: array[3] of Integer; Dim: Integer): Integer
    begin
        exit(ArrayLen(A, Dim));
    end;

    local procedure LenParam(Dim: Integer): Integer
    var
        M: array[3, 4] of Integer;
    begin
        exit(ArrayLen(M, Dim));
    end;

    local procedure LenOfArray(var M: array[3, 4] of Integer; Dim: Integer): Integer
    begin
        exit(ArrayLen(M, Dim));
    end;
}
