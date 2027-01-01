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
// This file: array[5] parameters called with array[5], array[3] and array[8].
//   CopyArray(Local, M, 1) and CopyArray(M, Local, 1) between a local array[5] and the parameter see the caller's length: they work when the caller passed array[5] (a var parameter
//   then changes the caller's array, a by-value parameter does not) and raise ArrayLengthMismatch ("CopyArray: The length parameter 3 does not match the length of the destination array 5." and the reverse, 8 and 5)
//   for the other callers. A one-dimensional parameter called with a two-dimensional array does not compile (must-not-compile case 4018).
// BC versions: 27, 28, 29 (identical on all three)

codeunit 97917 "LT Array Param Index 1D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller5_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill5(A);
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryRd1V(A, i, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('3', '3');
        Observer.Expect('4', '4');
        Observer.Expect('5', '5');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller5_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            Fill5(A);
            if TryWr1V(A, i, 9000, Back, L1) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + ' caller: ' + Diff5(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', 'back=9000 len=5 caller: 1=9000; callerlen=5');
        Observer.Expect('2', 'back=9000 len=5 caller: 2=9000; callerlen=5');
        Observer.Expect('3', 'back=9000 len=5 caller: 3=9000; callerlen=5');
        Observer.Expect('4', 'back=9000 len=5 caller: 4=9000; callerlen=5');
        Observer.Expect('5', 'back=9000 len=5 caller: 5=9000; callerlen=5');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller5_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill5(A);
        foreach Cell in '1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryCp1V(A, i, L1, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill5(A);
        if TryInto1V(A, L1) then
            Observer.Observe('into', 'len=' + Format(L1) + ' caller: ' + Diff5(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1', '1 copylen=5');
        Observer.Expect('2', '2 copylen=5');
        Observer.Expect('3', '3 copylen=5');
        Observer.Expect('4', '4 copylen=5');
        Observer.Expect('5', '5 copylen=5');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('into', 'len=5 caller: 1=7001;2=7002;3=7003;4=7004;5=7005; callerlen=5');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller3_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill3(A);
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryRd1V(A, i, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('3', '3');
        Observer.Expect('4', 'ERR IndexOutOfBounds');
        Observer.Expect('5', 'ERR IndexOutOfBounds');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller3_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            Fill3(A);
            if TryWr1V(A, i, 9000, Back, L1) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + ' caller: ' + Diff3(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', 'back=9000 len=3 caller: 1=9000; callerlen=3');
        Observer.Expect('2', 'back=9000 len=3 caller: 2=9000; callerlen=3');
        Observer.Expect('3', 'back=9000 len=3 caller: 3=9000; callerlen=3');
        Observer.Expect('4', 'ERR IndexOutOfBounds');
        Observer.Expect('5', 'ERR IndexOutOfBounds');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller3_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill3(A);
        foreach Cell in '1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryCp1V(A, i, L1, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill3(A);
        if TryInto1V(A, L1) then
            Observer.Observe('into', 'len=' + Format(L1) + ' caller: ' + Diff3(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1', 'ERR ArrayLengthMismatch');
        Observer.Expect('2', 'ERR ArrayLengthMismatch');
        Observer.Expect('3', 'ERR ArrayLengthMismatch');
        Observer.Expect('4', 'ERR ArrayLengthMismatch');
        Observer.Expect('5', 'ERR ArrayLengthMismatch');
        Observer.Expect('6', 'ERR ArrayLengthMismatch');
        Observer.Expect('7', 'ERR ArrayLengthMismatch');
        Observer.Expect('8', 'ERR ArrayLengthMismatch');
        Observer.Expect('9', 'ERR ArrayLengthMismatch');
        Observer.Expect('into', 'ERR ArrayLengthMismatch');
        Observer.Expect('error texts', 'CopyArray: The length parameter 3 does not match the length of the destination array 5. | CopyArray: The length parameter 5 does not match the length of the destination array 3. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller8_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill8(A);
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryRd1V(A, i, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('3', '3');
        Observer.Expect('4', '4');
        Observer.Expect('5', '5');
        Observer.Expect('6', '6');
        Observer.Expect('7', '7');
        Observer.Expect('8', '8');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller8_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            Fill8(A);
            if TryWr1V(A, i, 9000, Back, L1) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + ' caller: ' + Diff8(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', 'back=9000 len=8 caller: 1=9000; callerlen=8');
        Observer.Expect('2', 'back=9000 len=8 caller: 2=9000; callerlen=8');
        Observer.Expect('3', 'back=9000 len=8 caller: 3=9000; callerlen=8');
        Observer.Expect('4', 'back=9000 len=8 caller: 4=9000; callerlen=8');
        Observer.Expect('5', 'back=9000 len=8 caller: 5=9000; callerlen=8');
        Observer.Expect('6', 'back=9000 len=8 caller: 6=9000; callerlen=8');
        Observer.Expect('7', 'back=9000 len=8 caller: 7=9000; callerlen=8');
        Observer.Expect('8', 'back=9000 len=8 caller: 8=9000; callerlen=8');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Var_Caller8_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill8(A);
        foreach Cell in '1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryCp1V(A, i, L1, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill8(A);
        if TryInto1V(A, L1) then
            Observer.Observe('into', 'len=' + Format(L1) + ' caller: ' + Diff8(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1', 'ERR ArrayLengthMismatch');
        Observer.Expect('2', 'ERR ArrayLengthMismatch');
        Observer.Expect('3', 'ERR ArrayLengthMismatch');
        Observer.Expect('4', 'ERR ArrayLengthMismatch');
        Observer.Expect('5', 'ERR ArrayLengthMismatch');
        Observer.Expect('6', 'ERR ArrayLengthMismatch');
        Observer.Expect('7', 'ERR ArrayLengthMismatch');
        Observer.Expect('8', 'ERR ArrayLengthMismatch');
        Observer.Expect('9', 'ERR ArrayLengthMismatch');
        Observer.Expect('into', 'ERR ArrayLengthMismatch');
        Observer.Expect('error texts', 'CopyArray: The length parameter 8 does not match the length of the destination array 5. | CopyArray: The length parameter 5 does not match the length of the destination array 8. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller5_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill5(A);
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryRd1B(A, i, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('3', '3');
        Observer.Expect('4', '4');
        Observer.Expect('5', '5');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller5_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            Fill5(A);
            if TryWr1B(A, i, 9000, Back, L1) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + ' caller: ' + Diff5(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', 'back=9000 len=5 caller: unchanged callerlen=5');
        Observer.Expect('2', 'back=9000 len=5 caller: unchanged callerlen=5');
        Observer.Expect('3', 'back=9000 len=5 caller: unchanged callerlen=5');
        Observer.Expect('4', 'back=9000 len=5 caller: unchanged callerlen=5');
        Observer.Expect('5', 'back=9000 len=5 caller: unchanged callerlen=5');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller5_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[5] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill5(A);
        foreach Cell in '1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryCp1B(A, i, L1, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill5(A);
        if TryInto1B(A, L1) then
            Observer.Observe('into', 'len=' + Format(L1) + ' caller: ' + Diff5(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1', '1 copylen=5');
        Observer.Expect('2', '2 copylen=5');
        Observer.Expect('3', '3 copylen=5');
        Observer.Expect('4', '4 copylen=5');
        Observer.Expect('5', '5 copylen=5');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('into', 'len=5 caller: unchanged callerlen=5');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller3_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill3(A);
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryRd1B(A, i, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('3', '3');
        Observer.Expect('4', 'ERR IndexOutOfBounds');
        Observer.Expect('5', 'ERR IndexOutOfBounds');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller3_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            Fill3(A);
            if TryWr1B(A, i, 9000, Back, L1) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + ' caller: ' + Diff3(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', 'back=9000 len=3 caller: unchanged callerlen=3');
        Observer.Expect('2', 'back=9000 len=3 caller: unchanged callerlen=3');
        Observer.Expect('3', 'back=9000 len=3 caller: unchanged callerlen=3');
        Observer.Expect('4', 'ERR IndexOutOfBounds');
        Observer.Expect('5', 'ERR IndexOutOfBounds');
        Observer.Expect('6', 'ERR IndexOutOfBounds');
        Observer.Expect('7', 'ERR IndexOutOfBounds');
        Observer.Expect('8', 'ERR IndexOutOfBounds');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller3_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill3(A);
        foreach Cell in '1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryCp1B(A, i, L1, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill3(A);
        if TryInto1B(A, L1) then
            Observer.Observe('into', 'len=' + Format(L1) + ' caller: ' + Diff3(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1', 'ERR ArrayLengthMismatch');
        Observer.Expect('2', 'ERR ArrayLengthMismatch');
        Observer.Expect('3', 'ERR ArrayLengthMismatch');
        Observer.Expect('4', 'ERR ArrayLengthMismatch');
        Observer.Expect('5', 'ERR ArrayLengthMismatch');
        Observer.Expect('6', 'ERR ArrayLengthMismatch');
        Observer.Expect('7', 'ERR ArrayLengthMismatch');
        Observer.Expect('8', 'ERR ArrayLengthMismatch');
        Observer.Expect('9', 'ERR ArrayLengthMismatch');
        Observer.Expect('into', 'ERR ArrayLengthMismatch');
        Observer.Expect('error texts', 'CopyArray: The length parameter 3 does not match the length of the destination array 5. | CopyArray: The length parameter 5 does not match the length of the destination array 3. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller8_Reads()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill8(A);
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryRd1B(A, i, V) then
                Observer.Observe(Cell, Format(V))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('3', '3');
        Observer.Expect('4', '4');
        Observer.Expect('5', '5');
        Observer.Expect('6', '6');
        Observer.Expect('7', '7');
        Observer.Expect('8', '8');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller8_Writes()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        foreach Cell in '0;1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            Fill8(A);
            if TryWr1B(A, i, 9000, Back, L1) then
                Observer.Observe(Cell, 'back=' + Format(Back) + ' len=' + Format(L1) + ' caller: ' + Diff8(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
            else
                Fail(Observer, Cell, Texts);
        end;
        Observer.Observe('error texts', Texts);
        Observer.Expect('0', 'ERR IndexOutOfBounds');
        Observer.Expect('1', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('2', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('3', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('4', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('5', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('6', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('7', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('8', 'back=9000 len=8 caller: unchanged callerlen=8');
        Observer.Expect('9', 'ERR IndexOutOfBounds');
        Observer.Expect('error texts', 'Index out of bounds. | ');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIdx_Param1D_Value_Caller8_Copies()
    var
        Observer: Codeunit "Probe Observer";
        A: array[8] of Integer;
        Cell: Text;
        Texts: Text;
        i: Integer;
        j: Integer;
        k: Integer;
        V: Integer;
        Back: Integer;
        L1: Integer;
    begin
        Fill8(A);
        foreach Cell in '1;2;3;4;5;6;7;8;9'.Split(';') do begin
            i := Ix(Cell, 1);
            if TryCp1B(A, i, L1, V) then
                Observer.Observe(Cell, Format(V) + ' copylen=' + Format(L1))
            else
                Fail(Observer, Cell, Texts);
        end;
        Fill8(A);
        if TryInto1B(A, L1) then
            Observer.Observe('into', 'len=' + Format(L1) + ' caller: ' + Diff8(A) + ' callerlen=' + Format(ArrayLen(A, 1)))
        else
            Fail(Observer, 'into', Texts);
        Observer.Observe('error texts', Texts);
        Observer.Expect('1', 'ERR ArrayLengthMismatch');
        Observer.Expect('2', 'ERR ArrayLengthMismatch');
        Observer.Expect('3', 'ERR ArrayLengthMismatch');
        Observer.Expect('4', 'ERR ArrayLengthMismatch');
        Observer.Expect('5', 'ERR ArrayLengthMismatch');
        Observer.Expect('6', 'ERR ArrayLengthMismatch');
        Observer.Expect('7', 'ERR ArrayLengthMismatch');
        Observer.Expect('8', 'ERR ArrayLengthMismatch');
        Observer.Expect('9', 'ERR ArrayLengthMismatch');
        Observer.Expect('into', 'ERR ArrayLengthMismatch');
        Observer.Expect('error texts', 'CopyArray: The length parameter 8 does not match the length of the destination array 5. | CopyArray: The length parameter 5 does not match the length of the destination array 8. | ');
        Observer.Verify();
    end;

    local procedure Fill5(var A: array[5] of Integer)
    var
        p: Integer;
    begin
        for p := 1 to 5 do
            A[p] := p;
    end;

    local procedure Diff5(var A: array[5] of Integer): Text
    var
        p: Integer;
        Result: Text;
    begin
        for p := 1 to 5 do
            if A[p] <> p then
                Result += Format(p) + '=' + Format(A[p]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill3(var A: array[3] of Integer)
    var
        p: Integer;
    begin
        for p := 1 to 3 do
            A[p] := p;
    end;

    local procedure Diff3(var A: array[3] of Integer): Text
    var
        p: Integer;
        Result: Text;
    begin
        for p := 1 to 3 do
            if A[p] <> p then
                Result += Format(p) + '=' + Format(A[p]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    local procedure Fill8(var A: array[8] of Integer)
    var
        p: Integer;
    begin
        for p := 1 to 8 do
            A[p] := p;
    end;

    local procedure Diff8(var A: array[8] of Integer): Text
    var
        p: Integer;
        Result: Text;
    begin
        for p := 1 to 8 do
            if A[p] <> p then
                Result += Format(p) + '=' + Format(A[p]) + ';';
        if Result = '' then
            exit('unchanged');
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRd1V(var M: array[5] of Integer; i: Integer; var V: Integer)
    begin
        V := M[i];
    end;

    [TryFunction]
    local procedure TryWr1V(var M: array[5] of Integer; i: Integer; NewValue: Integer; var Back: Integer; var L1: Integer)
    begin
        M[i] := NewValue;
        Back := M[i];
        L1 := ArrayLen(M, 1);
    end;

    [TryFunction]
    local procedure TryCp1V(var M: array[5] of Integer; i: Integer; var L1: Integer; var V: Integer)
    var
        Dup: array[5] of Integer;
    begin
        CopyArray(Dup, M, 1);
        V := Dup[i];
        L1 := ArrayLen(Dup, 1);
    end;

    [TryFunction]
    local procedure TryInto1V(var M: array[5] of Integer; var L1: Integer)
    var
        Source: array[5] of Integer;
        p: Integer;
    begin
        for p := 1 to 5 do
            Source[p] := 7000 + p;
        CopyArray(M, Source, 1);
        L1 := ArrayLen(M, 1);
    end;

    [TryFunction]
    local procedure TryRd1B(M: array[5] of Integer; i: Integer; var V: Integer)
    begin
        V := M[i];
    end;

    [TryFunction]
    local procedure TryWr1B(M: array[5] of Integer; i: Integer; NewValue: Integer; var Back: Integer; var L1: Integer)
    begin
        M[i] := NewValue;
        Back := M[i];
        L1 := ArrayLen(M, 1);
    end;

    [TryFunction]
    local procedure TryCp1B(M: array[5] of Integer; i: Integer; var L1: Integer; var V: Integer)
    var
        Dup: array[5] of Integer;
    begin
        CopyArray(Dup, M, 1);
        V := Dup[i];
        L1 := ArrayLen(Dup, 1);
    end;

    [TryFunction]
    local procedure TryInto1B(M: array[5] of Integer; var L1: Integer)
    var
        Source: array[5] of Integer;
        p: Integer;
    begin
        for p := 1 to 5 do
            Source[p] := 7000 + p;
        CopyArray(M, Source, 1);
        L1 := ArrayLen(M, 1);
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
