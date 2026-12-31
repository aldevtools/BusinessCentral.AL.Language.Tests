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
// This file: array[2, 3, 4] parameters called with array[2, 3, 4] and array[4, 3, 2]. The grid is the in-range cells of the union of both shapes (1 to 4 in every dimension) plus six cells with one index at 0 or 5.
//   CopyArray with a three-dimensional parameter raises ArrayDimension ("CopyArray: The source array must be one dimensional.") whatever the caller's shape.
// BC versions: 27, 28, 29 (identical on all three)

codeunit 97919 "LT Array Param Index 3D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayIdx_Param3D_Var_Caller2x3x4_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill2x3x4(A);
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryRd3V(A, i, j, k, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', '111');
        Observer.Expect('1,1,2', '112');
        Observer.Expect('1,1,3', '113');
        Observer.Expect('1,1,4', '114');
        Observer.Expect('1,2,1', '121');
        Observer.Expect('1,2,2', '122');
        Observer.Expect('1,2,3', '123');
        Observer.Expect('1,2,4', '124');
        Observer.Expect('1,3,1', '131');
        Observer.Expect('1,3,2', '132');
        Observer.Expect('1,3,3', '133');
        Observer.Expect('1,3,4', '134');
        Observer.Expect('2,1,1', '211');
        Observer.Expect('2,1,2', '212');
        Observer.Expect('2,1,3', '213');
        Observer.Expect('2,1,4', '214');
        Observer.Expect('2,2,1', '221');
        Observer.Expect('2,2,2', '222');
        Observer.Expect('2,2,3', '223');
        Observer.Expect('2,2,4', '224');
        Observer.Expect('2,3,1', '231');
        Observer.Expect('2,3,2', '232');
        Observer.Expect('2,3,3', '233');
        Observer.Expect('2,3,4', '234');
        Observer.Expect('3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Var_Caller2x3x4_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            Fill2x3x4(A);
            if TryWr3V(A, i, j, k, 9000, Back, L1, L2, L3) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff2x3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'back=9000 len=2x3x4 caller: 1,1,1=9000; callerlen=2x3x4');
        Observer.Expect('1,1,2', 'back=9000 len=2x3x4 caller: 1,1,2=9000; callerlen=2x3x4');
        Observer.Expect('1,1,3', 'back=9000 len=2x3x4 caller: 1,1,3=9000; callerlen=2x3x4');
        Observer.Expect('1,1,4', 'back=9000 len=2x3x4 caller: 1,1,4=9000; callerlen=2x3x4');
        Observer.Expect('1,2,1', 'back=9000 len=2x3x4 caller: 1,2,1=9000; callerlen=2x3x4');
        Observer.Expect('1,2,2', 'back=9000 len=2x3x4 caller: 1,2,2=9000; callerlen=2x3x4');
        Observer.Expect('1,2,3', 'back=9000 len=2x3x4 caller: 1,2,3=9000; callerlen=2x3x4');
        Observer.Expect('1,2,4', 'back=9000 len=2x3x4 caller: 1,2,4=9000; callerlen=2x3x4');
        Observer.Expect('1,3,1', 'back=9000 len=2x3x4 caller: 1,3,1=9000; callerlen=2x3x4');
        Observer.Expect('1,3,2', 'back=9000 len=2x3x4 caller: 1,3,2=9000; callerlen=2x3x4');
        Observer.Expect('1,3,3', 'back=9000 len=2x3x4 caller: 1,3,3=9000; callerlen=2x3x4');
        Observer.Expect('1,3,4', 'back=9000 len=2x3x4 caller: 1,3,4=9000; callerlen=2x3x4');
        Observer.Expect('2,1,1', 'back=9000 len=2x3x4 caller: 2,1,1=9000; callerlen=2x3x4');
        Observer.Expect('2,1,2', 'back=9000 len=2x3x4 caller: 2,1,2=9000; callerlen=2x3x4');
        Observer.Expect('2,1,3', 'back=9000 len=2x3x4 caller: 2,1,3=9000; callerlen=2x3x4');
        Observer.Expect('2,1,4', 'back=9000 len=2x3x4 caller: 2,1,4=9000; callerlen=2x3x4');
        Observer.Expect('2,2,1', 'back=9000 len=2x3x4 caller: 2,2,1=9000; callerlen=2x3x4');
        Observer.Expect('2,2,2', 'back=9000 len=2x3x4 caller: 2,2,2=9000; callerlen=2x3x4');
        Observer.Expect('2,2,3', 'back=9000 len=2x3x4 caller: 2,2,3=9000; callerlen=2x3x4');
        Observer.Expect('2,2,4', 'back=9000 len=2x3x4 caller: 2,2,4=9000; callerlen=2x3x4');
        Observer.Expect('2,3,1', 'back=9000 len=2x3x4 caller: 2,3,1=9000; callerlen=2x3x4');
        Observer.Expect('2,3,2', 'back=9000 len=2x3x4 caller: 2,3,2=9000; callerlen=2x3x4');
        Observer.Expect('2,3,3', 'back=9000 len=2x3x4 caller: 2,3,3=9000; callerlen=2x3x4');
        Observer.Expect('2,3,4', 'back=9000 len=2x3x4 caller: 2,3,4=9000; callerlen=2x3x4');
        Observer.Expect('3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;




    [Test]
    procedure ArrayIdx_Param3D_Var_Caller2x3x4_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill2x3x4(A);
        foreach Cell in '1,1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryCp3V(A, i, j, k, L1, L2, L3, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill2x3x4(A);
        if TryInto3V(A, L1, L2, L3) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff2x3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Var_Caller4x3x2_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill4x3x2(A);
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryRd3V(A, i, j, k, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', '111');
        Observer.Expect('1,1,2', '112');
        Observer.Expect('1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,1', '121');
        Observer.Expect('1,2,2', '122');
        Observer.Expect('1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,1', '131');
        Observer.Expect('1,3,2', '132');
        Observer.Expect('1,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,1', '211');
        Observer.Expect('2,1,2', '212');
        Observer.Expect('2,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,1', '221');
        Observer.Expect('2,2,2', '222');
        Observer.Expect('2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,1', '231');
        Observer.Expect('2,3,2', '232');
        Observer.Expect('2,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,1', '311');
        Observer.Expect('3,1,2', '312');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', '321');
        Observer.Expect('3,2,2', '322');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', '331');
        Observer.Expect('3,3,2', '332');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', '411');
        Observer.Expect('4,1,2', '412');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', '421');
        Observer.Expect('4,2,2', '422');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', '431');
        Observer.Expect('4,3,2', '432');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Var_Caller4x3x2_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            Fill4x3x2(A);
            if TryWr3V(A, i, j, k, 9000, Back, L1, L2, L3) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff4x3x2(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'back=9000 len=4x3x2 caller: 1,1,1=9000; callerlen=4x3x2');
        Observer.Expect('1,1,2', 'back=9000 len=4x3x2 caller: 1,1,2=9000; callerlen=4x3x2');
        Observer.Expect('1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,1', 'back=9000 len=4x3x2 caller: 1,2,1=9000; callerlen=4x3x2');
        Observer.Expect('1,2,2', 'back=9000 len=4x3x2 caller: 1,2,2=9000; callerlen=4x3x2');
        Observer.Expect('1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,1', 'back=9000 len=4x3x2 caller: 1,3,1=9000; callerlen=4x3x2');
        Observer.Expect('1,3,2', 'back=9000 len=4x3x2 caller: 1,3,2=9000; callerlen=4x3x2');
        Observer.Expect('1,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,1', 'back=9000 len=4x3x2 caller: 2,1,1=9000; callerlen=4x3x2');
        Observer.Expect('2,1,2', 'back=9000 len=4x3x2 caller: 2,1,2=9000; callerlen=4x3x2');
        Observer.Expect('2,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,1', 'back=9000 len=4x3x2 caller: 2,2,1=9000; callerlen=4x3x2');
        Observer.Expect('2,2,2', 'back=9000 len=4x3x2 caller: 2,2,2=9000; callerlen=4x3x2');
        Observer.Expect('2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,1', 'back=9000 len=4x3x2 caller: 2,3,1=9000; callerlen=4x3x2');
        Observer.Expect('2,3,2', 'back=9000 len=4x3x2 caller: 2,3,2=9000; callerlen=4x3x2');
        Observer.Expect('2,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,1', 'back=9000 len=4x3x2 caller: 3,1,1=9000; callerlen=4x3x2');
        Observer.Expect('3,1,2', 'back=9000 len=4x3x2 caller: 3,1,2=9000; callerlen=4x3x2');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', 'back=9000 len=4x3x2 caller: 3,2,1=9000; callerlen=4x3x2');
        Observer.Expect('3,2,2', 'back=9000 len=4x3x2 caller: 3,2,2=9000; callerlen=4x3x2');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', 'back=9000 len=4x3x2 caller: 3,3,1=9000; callerlen=4x3x2');
        Observer.Expect('3,3,2', 'back=9000 len=4x3x2 caller: 3,3,2=9000; callerlen=4x3x2');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', 'back=9000 len=4x3x2 caller: 4,1,1=9000; callerlen=4x3x2');
        Observer.Expect('4,1,2', 'back=9000 len=4x3x2 caller: 4,1,2=9000; callerlen=4x3x2');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', 'back=9000 len=4x3x2 caller: 4,2,1=9000; callerlen=4x3x2');
        Observer.Expect('4,2,2', 'back=9000 len=4x3x2 caller: 4,2,2=9000; callerlen=4x3x2');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', 'back=9000 len=4x3x2 caller: 4,3,1=9000; callerlen=4x3x2');
        Observer.Expect('4,3,2', 'back=9000 len=4x3x2 caller: 4,3,2=9000; callerlen=4x3x2');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;




    [Test]
    procedure ArrayIdx_Param3D_Var_Caller4x3x2_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill4x3x2(A);
        foreach Cell in '1,1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryCp3V(A, i, j, k, L1, L2, L3, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill4x3x2(A);
        if TryInto3V(A, L1, L2, L3) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff4x3x2(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Value_Caller2x3x4_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill2x3x4(A);
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryRd3B(A, i, j, k, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', '111');
        Observer.Expect('1,1,2', '112');
        Observer.Expect('1,1,3', '113');
        Observer.Expect('1,1,4', '114');
        Observer.Expect('1,2,1', '121');
        Observer.Expect('1,2,2', '122');
        Observer.Expect('1,2,3', '123');
        Observer.Expect('1,2,4', '124');
        Observer.Expect('1,3,1', '131');
        Observer.Expect('1,3,2', '132');
        Observer.Expect('1,3,3', '133');
        Observer.Expect('1,3,4', '134');
        Observer.Expect('2,1,1', '211');
        Observer.Expect('2,1,2', '212');
        Observer.Expect('2,1,3', '213');
        Observer.Expect('2,1,4', '214');
        Observer.Expect('2,2,1', '221');
        Observer.Expect('2,2,2', '222');
        Observer.Expect('2,2,3', '223');
        Observer.Expect('2,2,4', '224');
        Observer.Expect('2,3,1', '231');
        Observer.Expect('2,3,2', '232');
        Observer.Expect('2,3,3', '233');
        Observer.Expect('2,3,4', '234');
        Observer.Expect('3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Value_Caller2x3x4_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            Fill2x3x4(A);
            if TryWr3B(A, i, j, k, 9000, Back, L1, L2, L3) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff2x3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,1,2', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,1,3', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,1,4', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,2,1', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,2,2', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,2,3', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,2,4', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,3,1', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,3,2', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,3,3', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('1,3,4', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,1,1', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,1,2', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,1,3', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,1,4', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,2,1', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,2,2', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,2,3', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,2,4', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,3,1', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,3,2', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,3,3', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('2,3,4', 'back=9000 len=2x3x4 caller: unchanged callerlen=2x3x4');
        Observer.Expect('3,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,2', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;




    [Test]
    procedure ArrayIdx_Param3D_Value_Caller2x3x4_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2, 3, 4] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill2x3x4(A);
        foreach Cell in '1,1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryCp3B(A, i, j, k, L1, L2, L3, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill2x3x4(A);
        if TryInto3B(A, L1, L2, L3) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff2x3x4(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Value_Caller4x3x2_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill4x3x2(A);
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryRd3B(A, i, j, k, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', '111');
        Observer.Expect('1,1,2', '112');
        Observer.Expect('1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,1', '121');
        Observer.Expect('1,2,2', '122');
        Observer.Expect('1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,1', '131');
        Observer.Expect('1,3,2', '132');
        Observer.Expect('1,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,1', '211');
        Observer.Expect('2,1,2', '212');
        Observer.Expect('2,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,1', '221');
        Observer.Expect('2,2,2', '222');
        Observer.Expect('2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,1', '231');
        Observer.Expect('2,3,2', '232');
        Observer.Expect('2,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,1', '311');
        Observer.Expect('3,1,2', '312');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', '321');
        Observer.Expect('3,2,2', '322');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', '331');
        Observer.Expect('3,3,2', '332');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', '411');
        Observer.Expect('4,1,2', '412');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', '421');
        Observer.Expect('4,2,2', '422');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', '431');
        Observer.Expect('4,3,2', '432');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param3D_Value_Caller4x3x2_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        foreach Cell in '1,1,1;1,1,2;1,1,3;1,1,4;1,2,1;1,2,2;1,2,3;1,2,4;1,3,1;1,3,2;1,3,3;1,3,4;2,1,1;2,1,2;2,1,3;2,1,4;2,2,1;2,2,2;2,2,3;2,2,4;2,3,1;2,3,2;2,3,3;2,3,4;3,1,1;3,1,2;3,1,3;3,1,4;3,2,1;3,2,2;3,2,3;3,2,4;3,3,1;3,3,2;3,3,3;3,3,4;4,1,1;4,1,2;4,1,3;4,1,4;4,2,1;4,2,2;4,2,3;4,2,4;4,3,1;4,3,2;4,3,3;4,3,4;0,1,1;5,1,1;1,0,1;1,4,1;1,1,0;1,1,5'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            Fill4x3x2(A);
            if TryWr3B(A, i, j, k, 9000, Back, L1, L2, L3) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff4x3x2(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('1,1,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('1,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('1,2,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('1,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('1,3,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('1,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('1,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('2,1,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('2,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('2,2,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('2,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('2,3,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('2,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('2,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('3,1,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('3,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('3,2,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('3,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('3,3,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('3,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('3,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('4,1,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('4,1,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,1,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('4,2,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('4,2,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,2,4', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,1', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('4,3,2', 'back=9000 len=4x3x2 caller: unchanged callerlen=4x3x2');
        Observer.Expect('4,3,3', 'ERR IndexOutOfBounds');
        Observer.Expect('4,3,4', 'ERR IndexOutOfBounds');
        Observer.Expect('0,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('5,1,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,0,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,4,1', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,0', 'ERR IndexOutOfBounds');
        Observer.Expect('1,1,5', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;




    [Test]
    procedure ArrayIdx_Param3D_Value_Caller4x3x2_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[4, 3, 2] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
        L2: Integer;
        L3: Integer;
    begin
        Fill4x3x2(A);
        foreach Cell in '1,1,1'.Split(';') do begin
            i := Ix(Cell, 1);
            j := Ix(Cell, 2);
            k := Ix(Cell, 3);
            if TryCp3B(A, i, j, k, L1, L2, L3, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill4x3x2(A);
        if TryInto3B(A, L1, L2, L3) then
            Observer.Observe('into', 'len=' + Format(L1) + 'x' + Format(L2) + 'x' + Format(L3) + ' caller: ' + Diff4x3x2(A) + ' callerlen=' + Format(ArrayLen(A, 1)) + 'x' + Format(ArrayLen(A, 2)) + 'x' + Format(ArrayLen(A, 3)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1,1,1', 'ERR ArrayDimension');
        Observer.Expect('into', 'ERR ArrayDimension');
        Observer.Expect('error texts', 'CopyArray: The source array must be one dimensional. | ');
        Observer.Verify();
    end;

    local procedure Fill2x3x4(var A: array[2, 3, 4] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 3 do
                for r := 1 to 4 do
                    A[p, q, r] := 100 * p + 10 * q + r;
    end;

    local procedure Diff2x3x4(var A: array[2, 3, 4] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        Result: Text;
    begin
        for p := 1 to 2 do
            for q := 1 to 3 do
                for r := 1 to 4 do
                    if A[p, q, r] <> 100 * p + 10 * q + r then
                        Result += Format(p) + ',' + Format(q) + ',' + Format(r) + '=' + Format(A[p, q, r]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill4x3x2(var A: array[4, 3, 2] of Integer)
    var
        p: Integer;
        q: Integer;
        r: Integer;
    begin
        for p := 1 to 4 do
            for q := 1 to 3 do
                for r := 1 to 2 do
                    A[p, q, r] := 100 * p + 10 * q + r;
    end;

    local procedure Diff4x3x2(var A: array[4, 3, 2] of Integer): Text
    var
        p: Integer;
        q: Integer;
        r: Integer;
        Result: Text;
    begin
        for p := 1 to 4 do
            for q := 1 to 3 do
                for r := 1 to 2 do
                    if A[p, q, r] <> 100 * p + 10 * q + r then
                        Result += Format(p) + ',' + Format(q) + ',' + Format(r) + '=' + Format(A[p, q, r]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRd3V(var M: array[2, 3, 4] of Integer; i: Integer; j: Integer; k: Integer; var V: Integer)
    begin
        V := M[i, j, k];
    end;

    [TryFunction]
    local procedure TryWr3V(var M: array[2, 3, 4] of Integer; i: Integer; j: Integer; k: Integer; NewValue: Integer; var Back: Integer; var L1: Integer; var L2: Integer; var L3: Integer)
    begin
        M[i, j, k] := NewValue;
        Back := M[i, j, k];
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
        L3 := ArrayLen(M, 3);
    end;

    [TryFunction]
    local procedure TryCp3V(var M: array[2, 3, 4] of Integer; i: Integer; j: Integer; k: Integer; var L1: Integer; var L2: Integer; var L3: Integer; var V: Integer)
    var
        Dup: array[2, 3, 4] of Integer;
    begin
        CopyArray(Dup, M, 1);
        V := Dup[i, j, k];
        L1 := ArrayLen(Dup, 1);
        L2 := ArrayLen(Dup, 2);
        L3 := ArrayLen(Dup, 3);
    end;

    [TryFunction]
    local procedure TryInto3V(var M: array[2, 3, 4] of Integer; var L1: Integer; var L2: Integer; var L3: Integer)
    var
        Source: array[2, 3, 4] of Integer;
        p: Integer;
        q: Integer;
        r: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 3 do
                for r := 1 to 4 do
                    Source[p, q, r] := 7000 + 100 * p + 10 * q + r;
        CopyArray(M, Source, 1);
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
        L3 := ArrayLen(M, 3);
    end;

    [TryFunction]
    local procedure TryRd3B(M: array[2, 3, 4] of Integer; i: Integer; j: Integer; k: Integer; var V: Integer)
    begin
        V := M[i, j, k];
    end;

    [TryFunction]
    local procedure TryWr3B(M: array[2, 3, 4] of Integer; i: Integer; j: Integer; k: Integer; NewValue: Integer; var Back: Integer; var L1: Integer; var L2: Integer; var L3: Integer)
    begin
        M[i, j, k] := NewValue;
        Back := M[i, j, k];
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
        L3 := ArrayLen(M, 3);
    end;

    [TryFunction]
    local procedure TryCp3B(M: array[2, 3, 4] of Integer; i: Integer; j: Integer; k: Integer; var L1: Integer; var L2: Integer; var L3: Integer; var V: Integer)
    var
        Dup: array[2, 3, 4] of Integer;
    begin
        CopyArray(Dup, M, 1);
        V := Dup[i, j, k];
        L1 := ArrayLen(Dup, 1);
        L2 := ArrayLen(Dup, 2);
        L3 := ArrayLen(Dup, 3);
    end;

    [TryFunction]
    local procedure TryInto3B(M: array[2, 3, 4] of Integer; var L1: Integer; var L2: Integer; var L3: Integer)
    var
        Source: array[2, 3, 4] of Integer;
        p: Integer;
        q: Integer;
        r: Integer;
    begin
        for p := 1 to 2 do
            for q := 1 to 3 do
                for r := 1 to 4 do
                    Source[p, q, r] := 7000 + 100 * p + 10 * q + r;
        CopyArray(M, Source, 1);
        L1 := ArrayLen(M, 1);
        L2 := ArrayLen(M, 2);
        L3 := ArrayLen(M, 3);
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
