// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Indexing an array parameter whose caller passed an array of another shape (al-runner PR 10204; ArrayLenShapes.al shows that ArrayLen reports the caller's shape).
//   Inside the callee, M[i, j] uses the bounds of the array the CALLER passed, not the declared bounds of the parameter. A cell is addressed in the caller's coordinates:
//   with the caller array filled as A[i, j] = 100 * i + j, M[i, j] reads exactly that value for every i and j inside the caller's bounds and nothing else. An index
//   outside the caller's bounds (0, one past the last, or an index that is valid for the declared shape but not for the caller's) raises "Index out of bounds." with code IndexOutOfBounds.
//   A declared parameter array[3, 4] called with array[4, 3] therefore reads M[4, 1] and M[1, 3] and refuses M[1, 4]; called with array[2, 6] it reads M[2, 6] and refuses M[3, 1].
//   Writes: a 'var' parameter writes exactly the caller's element A[i, j] (the test sets 9000 and the caller's array changes only there); a by-value parameter writes its own copy, the
//   callee reads the written value back and the caller's array is unchanged. ArrayLen of the parameter after a write is still the caller's shape.
//   The probes below do this for every cell of the grid that covers the declared and the caller's bounds, the zero index and one step past it, for var and by-value parameters.
// This file: array[3, 4] parameters called with array[3, 4], array[4, 3] and array[2, 6].
//   CopyArray with a two-dimensional parameter compiles and raises ArrayDimension ("CopyArray: The source array must be one dimensional.") whatever the caller's shape. Assigning an array to an array
//   with := does not compile (must-not-compile case 4019). A two-dimensional parameter called with a one-dimensional or three-dimensional array does not compile (must-not-compile cases 4018 and 3962).
// BC versions: 27, 28, 29 (identical on all three)

codeunit 97918 "LT Array Param Index 2D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller3x4_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill3x4(A);
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryRd2V(A, i, j, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', '101');
        Observer.Expect('1,2', '102');
        Observer.Expect('1,3', '103');
        Observer.Expect('1,4', '104');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', '201');
        Observer.Expect('2,2', '202');
        Observer.Expect('2,3', '203');
        Observer.Expect('2,4', '204');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', '301');
        Observer.Expect('3,2', '302');
        Observer.Expect('3,3', '303');
        Observer.Expect('3,4', '304');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller3x4_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            Fill3x4(A);
            if TryWr2V(A, i, j, 9000, Back, L1, L2) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', 'back=9000 len=3x4 caller: 1,1=9000; callerlen=3x4');
        Observer.Expect('1,2', 'back=9000 len=3x4 caller: 1,2=9000; callerlen=3x4');
        Observer.Expect('1,3', 'back=9000 len=3x4 caller: 1,3=9000; callerlen=3x4');
        Observer.Expect('1,4', 'back=9000 len=3x4 caller: 1,4=9000; callerlen=3x4');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', 'back=9000 len=3x4 caller: 2,1=9000; callerlen=3x4');
        Observer.Expect('2,2', 'back=9000 len=3x4 caller: 2,2=9000; callerlen=3x4');
        Observer.Expect('2,3', 'back=9000 len=3x4 caller: 2,3=9000; callerlen=3x4');
        Observer.Expect('2,4', 'back=9000 len=3x4 caller: 2,4=9000; callerlen=3x4');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'back=9000 len=3x4 caller: 3,1=9000; callerlen=3x4');
        Observer.Expect('3,2', 'back=9000 len=3x4 caller: 3,2=9000; callerlen=3x4');
        Observer.Expect('3,3', 'back=9000 len=3x4 caller: 3,3=9000; callerlen=3x4');
        Observer.Expect('3,4', 'back=9000 len=3x4 caller: 3,4=9000; callerlen=3x4');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller3x4_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill3x4(A);
        foreach Cell in '1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryCp2V(A, i, j, L1, L2, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill3x4(A);
        if TryInto2V(A, L1, L2) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller4x3_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill4x3(A);
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryRd2V(A, i, j, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', '101');
        Observer.Expect('1,2', '102');
        Observer.Expect('1,3', '103');
        Observer.Expect('1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', '201');
        Observer.Expect('2,2', '202');
        Observer.Expect('2,3', '203');
        Observer.Expect('2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', '301');
        Observer.Expect('3,2', '302');
        Observer.Expect('3,3', '303');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', '401');
        Observer.Expect('4,2', '402');
        Observer.Expect('4,3', '403');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller4x3_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            Fill4x3(A);
            if TryWr2V(A, i, j, 9000, Back, L1, L2) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff4x3(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', 'back=9000 len=4x3 caller: 1,1=9000; callerlen=4x3');
        Observer.Expect('1,2', 'back=9000 len=4x3 caller: 1,2=9000; callerlen=4x3');
        Observer.Expect('1,3', 'back=9000 len=4x3 caller: 1,3=9000; callerlen=4x3');
        Observer.Expect('1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', 'back=9000 len=4x3 caller: 2,1=9000; callerlen=4x3');
        Observer.Expect('2,2', 'back=9000 len=4x3 caller: 2,2=9000; callerlen=4x3');
        Observer.Expect('2,3', 'back=9000 len=4x3 caller: 2,3=9000; callerlen=4x3');
        Observer.Expect('2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'back=9000 len=4x3 caller: 3,1=9000; callerlen=4x3');
        Observer.Expect('3,2', 'back=9000 len=4x3 caller: 3,2=9000; callerlen=4x3');
        Observer.Expect('3,3', 'back=9000 len=4x3 caller: 3,3=9000; callerlen=4x3');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'back=9000 len=4x3 caller: 4,1=9000; callerlen=4x3');
        Observer.Expect('4,2', 'back=9000 len=4x3 caller: 4,2=9000; callerlen=4x3');
        Observer.Expect('4,3', 'back=9000 len=4x3 caller: 4,3=9000; callerlen=4x3');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller4x3_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill4x3(A);
        foreach Cell in '1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryCp2V(A, i, j, L1, L2, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill4x3(A);
        if TryInto2V(A, L1, L2) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff4x3(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller2x6_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill2x6(A);
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryRd2V(A, i, j, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', '101');
        Observer.Expect('1,2', '102');
        Observer.Expect('1,3', '103');
        Observer.Expect('1,4', '104');
        Observer.Expect('1,5', '105');
        Observer.Expect('1,6', '106');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', '201');
        Observer.Expect('2,2', '202');
        Observer.Expect('2,3', '203');
        Observer.Expect('2,4', '204');
        Observer.Expect('2,5', '205');
        Observer.Expect('2,6', '206');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller2x6_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            Fill2x6(A);
            if TryWr2V(A, i, j, 9000, Back, L1, L2) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff2x6(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', 'back=9000 len=2x6 caller: 1,1=9000; callerlen=2x6');
        Observer.Expect('1,2', 'back=9000 len=2x6 caller: 1,2=9000; callerlen=2x6');
        Observer.Expect('1,3', 'back=9000 len=2x6 caller: 1,3=9000; callerlen=2x6');
        Observer.Expect('1,4', 'back=9000 len=2x6 caller: 1,4=9000; callerlen=2x6');
        Observer.Expect('1,5', 'back=9000 len=2x6 caller: 1,5=9000; callerlen=2x6');
        Observer.Expect('1,6', 'back=9000 len=2x6 caller: 1,6=9000; callerlen=2x6');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', 'back=9000 len=2x6 caller: 2,1=9000; callerlen=2x6');
        Observer.Expect('2,2', 'back=9000 len=2x6 caller: 2,2=9000; callerlen=2x6');
        Observer.Expect('2,3', 'back=9000 len=2x6 caller: 2,3=9000; callerlen=2x6');
        Observer.Expect('2,4', 'back=9000 len=2x6 caller: 2,4=9000; callerlen=2x6');
        Observer.Expect('2,5', 'back=9000 len=2x6 caller: 2,5=9000; callerlen=2x6');
        Observer.Expect('2,6', 'back=9000 len=2x6 caller: 2,6=9000; callerlen=2x6');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Var_Caller2x6_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill2x6(A);
        foreach Cell in '1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryCp2V(A, i, j, L1, L2, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill2x6(A);
        if TryInto2V(A, L1, L2) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff2x6(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller3x4_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill3x4(A);
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryRd2B(A, i, j, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', '101');
        Observer.Expect('1,2', '102');
        Observer.Expect('1,3', '103');
        Observer.Expect('1,4', '104');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', '201');
        Observer.Expect('2,2', '202');
        Observer.Expect('2,3', '203');
        Observer.Expect('2,4', '204');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', '301');
        Observer.Expect('3,2', '302');
        Observer.Expect('3,3', '303');
        Observer.Expect('3,4', '304');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller3x4_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            Fill3x4(A);
            if TryWr2B(A, i, j, 9000, Back, L1, L2) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('1,2', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('1,3', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('1,4', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('2,2', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('2,3', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('2,4', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('3,2', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('3,3', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('3,4', 'back=9000 len=3x4 caller: unchanged callerlen=3x4');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller3x4_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill3x4(A);
        foreach Cell in '1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryCp2B(A, i, j, L1, L2, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill3x4(A);
        if TryInto2B(A, L1, L2) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller4x3_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill4x3(A);
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryRd2B(A, i, j, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', '101');
        Observer.Expect('1,2', '102');
        Observer.Expect('1,3', '103');
        Observer.Expect('1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', '201');
        Observer.Expect('2,2', '202');
        Observer.Expect('2,3', '203');
        Observer.Expect('2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', '301');
        Observer.Expect('3,2', '302');
        Observer.Expect('3,3', '303');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', '401');
        Observer.Expect('4,2', '402');
        Observer.Expect('4,3', '403');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller4x3_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            Fill4x3(A);
            if TryWr2B(A, i, j, 9000, Back, L1, L2) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff4x3(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('1,2', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('1,3', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('1,6', 'ERR IndexOutOfBounds');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('2,2', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('2,3', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,5', 'ERR IndexOutOfBounds');
        Observer.Expect('2,6', 'ERR IndexOutOfBounds');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('3,2', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('3,3', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('4,2', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('4,3', 'back=9000 len=4x3 caller: unchanged callerlen=4x3');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller4x3_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill4x3(A);
        foreach Cell in '1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryCp2B(A, i, j, L1, L2, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill4x3(A);
        if TryInto2B(A, L1, L2) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff4x3(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller2x6_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill2x6(A);
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryRd2B(A, i, j, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', '101');
        Observer.Expect('1,2', '102');
        Observer.Expect('1,3', '103');
        Observer.Expect('1,4', '104');
        Observer.Expect('1,5', '105');
        Observer.Expect('1,6', '106');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', '201');
        Observer.Expect('2,2', '202');
        Observer.Expect('2,3', '203');
        Observer.Expect('2,4', '204');
        Observer.Expect('2,5', '205');
        Observer.Expect('2,6', '206');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller2x6_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        foreach Cell in '0,0;0,1;0,2;0,3;0,4;0,5;0,6;0,7;1,0;1,1;1,2;1,3;1,4;1,5;1,6;1,7;2,0;2,1;2,2;2,3;2,4;2,5;2,6;2,7;3,0;3,1;3,2;3,3;3,4;3,5;3,6;3,7;4,0;4,1;4,2;4,3;4,4;4,5;4,6;4,7;5,0;5,1;5,2;5,3;5,4;5,5;5,6;5,7'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            Fill2x6(A);
            if TryWr2B(A, i, j, 9000, Back, L1, L2) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff2x6(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0,0', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('0,2', 'ERR IndexOutOfBounds');
        Observer.Expect('0,3', 'ERR IndexOutOfBounds');
        Observer.Expect('0,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,5', 'ERR IndexOutOfBounds');
        Observer.Expect('0,6', 'ERR IndexOutOfBounds');
        Observer.Expect('0,7', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('1,2', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('1,3', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('1,4', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('1,5', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('1,6', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('1,7', 'ERR IndexOutOfBounds');
        Observer.Expect('2,0', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('2,2', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('2,3', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('2,4', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('2,5', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('2,6', 'back=9000 len=2x6 caller: unchanged callerlen=2x6');
        Observer.Expect('2,7', 'ERR IndexOutOfBounds');
        Observer.Expect('3,0', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,5', 'ERR IndexOutOfBounds');
        Observer.Expect('3,6', 'ERR IndexOutOfBounds');
        Observer.Expect('3,7', 'ERR IndexOutOfBounds');
        Observer.Expect('4,0', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,5', 'ERR IndexOutOfBounds');
        Observer.Expect('4,6', 'ERR IndexOutOfBounds');
        Observer.Expect('4,7', 'ERR IndexOutOfBounds');
        Observer.Expect('5,0', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,2', 'ERR IndexOutOfBounds');
        Observer.Expect('5,3', 'ERR IndexOutOfBounds');
        Observer.Expect('5,4', 'ERR IndexOutOfBounds');
        Observer.Expect('5,5', 'ERR IndexOutOfBounds');
        Observer.Expect('5,6', 'ERR IndexOutOfBounds');
        Observer.Expect('5,7', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param2D_Value_Caller2x6_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 6] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
    begin
        Fill2x6(A);
        foreach Cell in '1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            if TryCp2B(A, i, j, L1, L2, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill2x6(A);
        if TryInto2B(A, L1, L2) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + ' caller: ' + Diff2x6(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    local procedure Fill3x4(var A: array[3, 4] of Integer)
    var
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 3 do
            for q := 1 to 4 do
                A[p, q] := 100 * p + q;
    end;

    local procedure Diff3x4(var A: array[3, 4] of Integer): Text
    var
        p: Integer;
        q: Integer;
        Result: Text;
    begin
        for p := 1 to 3 do
            for q := 1 to 4 do
                if A[p, q] <> 100 * p + q then
                    Result += Format(p) + ',' + Format(q) + '=' + Format(A[p, q]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill4x3(var A: array[4, 3] of Integer)
    var
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 4 do
            for q := 1 to 3 do
                A[p, q] := 100 * p + q;
    end;

    local procedure Diff4x3(var A: array[4, 3] of Integer): Text
    var
        p: Integer;
        q: Integer;
        Result: Text;
    begin
        for p := 1 to 4 do
            for q := 1 to 3 do
                if A[p, q] <> 100 * p + q then
                    Result += Format(p) + ',' + Format(q) + '=' + Format(A[p, q]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill2x6(var A: array[2, 6] of Integer)
    var
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 6 do
                A[p, q] := 100 * p + q;
    end;

    local procedure Diff2x6(var A: array[2, 6] of Integer): Text
    var
        p: Integer;
        q: Integer;
        Result: Text;
    begin
        for p := 1 to 2 do
            for q := 1 to 6 do
                if A[p, q] <> 100 * p + q then
                    Result += Format(p) + ',' + Format(q) + '=' + Format(A[p, q]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRd2V(var M: array[3, 4] of Integer; i: Integer; j: Integer; var V: Integer)
    begin
        V := M[i, j];
    end;

    [TryFunction]
    local procedure TryWr2V(var M: array[3, 4] of Integer; i: Integer; j: Integer; NewValue: Integer; var Back: Integer; var L1: Integer; var L2: Integer)
    begin
        M[i, j] := NewValue;
        Back := M[i, j];
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
    end;

    [TryFunction]
    local procedure TryCp2V(var M: array[3, 4] of Integer; i: Integer; j: Integer; var L1: Integer; var L2: Integer; var V: Integer)
    var
        Dup: array[3, 4] of Integer;
    begin
        CopyArray(Dup, M, 1);
        V := Dup[i, j];
        L1 := ArrayLen(Dup, 1);
        L2 := ArrayLen(Dup, 2);
    end;

    [TryFunction]
    local procedure TryInto2V(var M: array[3, 4] of Integer; var L1: Integer; var L2: Integer)
    var
        Source: array[3, 4] of Integer;
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 3 do
            for q := 1 to 4 do
                Source[p, q] := 7000 + 100 * p + q;
        CopyArray(M, Source, 1);
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
    end;

    [TryFunction]
    local procedure TryRd2B(M: array[3, 4] of Integer; i: Integer; j: Integer; var V: Integer)
    begin
        V := M[i, j];
    end;

    [TryFunction]
    local procedure TryWr2B(M: array[3, 4] of Integer; i: Integer; j: Integer; NewValue: Integer; var Back: Integer; var L1: Integer; var L2: Integer)
    begin
        M[i, j] := NewValue;
        Back := M[i, j];
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
    end;

    [TryFunction]
    local procedure TryCp2B(M: array[3, 4] of Integer; i: Integer; j: Integer; var L1: Integer; var L2: Integer; var V: Integer)
    var
        Dup: array[3, 4] of Integer;
    begin
        CopyArray(Dup, M, 1);
        V := Dup[i, j];
        L1 := ArrayLen(Dup, 1);
        L2 := ArrayLen(Dup, 2);
    end;

    [TryFunction]
    local procedure TryInto2B(M: array[3, 4] of Integer; var L1: Integer; var L2: Integer)
    var
        Source: array[3, 4] of Integer;
        p: Integer;
        q: Integer;
    begin
        for p := 1 to 3 do
            for q := 1 to 4 do
                Source[p, q] := 7000 + 100 * p + q;
        CopyArray(M, Source, 1);
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
    end;

    local procedure Fail(var Observer: Codeunit "Probe Observer"; Cell: Text; var Texts: Text)
    begin
        Observer.Observe(Cell, 'ERR ' + GetLastErrorCode());
        if StrPos(Texts, GetLastErrorText()) = 0 then
            Texts += GetLastErrorText() + ' | ';
        ClearLastError();
    end;

    local procedure Ix(Cell: Text; Position: Integer): Integer
    var
        Parts: List of [Text];
        Result: Integer;
    begin
        Parts := Cell.Split(',');
        Evaluate(Result, Parts.Get(Position));
        exit(Result);
    end;
}
