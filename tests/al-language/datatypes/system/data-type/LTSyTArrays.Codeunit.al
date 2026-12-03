// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copyarray-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// CopyArray, ArrayLen, CompressArray, arrays and multi-dimensional arrays, Clear and bounds errors.
// BC versions: 29 (27 and 28 by CI)

codeunit 72514 "LT SyT Arrays"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Array_Bounds()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        M: array[2, 2] of Integer;
        i: Integer;
    begin
        A[1] := 1;
        A[3] := 3;
        Observer.Observe('A[1]', Format(A[1]));
        Observer.Observe('A[2] default', Format(A[2]));
        Observer.Observe('A[3]', Format(A[3]));
        i := 4;
        asserterror A[i] := 1;
        Observer.ObserveError('write index 4');
        i := 0;
        asserterror A[i] := 1;
        Observer.ObserveError('write index 0');
        i := -1;
        asserterror A[i] := 1;
        Observer.ObserveError('write index -1');
        i := 4;
        asserterror Observer.Observe('x', Format(A[i]));
        Observer.ObserveError('read index 4');
        i := 0;
        asserterror Observer.Observe('x', Format(A[i]));
        Observer.ObserveError('read index 0');
        i := 3;
        asserterror M[i, 1] := 1;
        Observer.ObserveError('M[3,1]');
        asserterror M[1, i] := 1;
        Observer.ObserveError('M[1,3]');
        i := 0;
        asserterror M[1, i] := 1;
        Observer.ObserveError('M[1,0]');
        i := 2147483647;
        asserterror A[i] := 1;
        Observer.ObserveError('index maxint');
        Observer.Expect('A[1]', '1');
        Observer.Expect('A[2] default', '0');
        Observer.Expect('A[3]', '3');
        Observer.Expect('write index 4|text', 'Index out of bounds.');
        Observer.Expect('write index 4|code', 'IndexOutOfBounds');
        Observer.Expect('write index 0|text', 'Index out of bounds.');
        Observer.Expect('write index 0|code', 'IndexOutOfBounds');
        Observer.Expect('write index -1|text', 'Index out of bounds.');
        Observer.Expect('write index -1|code', 'IndexOutOfBounds');
        Observer.Expect('read index 4|text', 'Index out of bounds.');
        Observer.Expect('read index 4|code', 'IndexOutOfBounds');
        Observer.Expect('read index 0|text', 'Index out of bounds.');
        Observer.Expect('read index 0|code', 'IndexOutOfBounds');
        Observer.Expect('M[3,1]|text', 'Index out of bounds.');
        Observer.Expect('M[3,1]|code', 'IndexOutOfBounds');
        Observer.Expect('M[1,3]|text', 'Index out of bounds.');
        Observer.Expect('M[1,3]|code', 'IndexOutOfBounds');
        Observer.Expect('M[1,0]|text', 'Index out of bounds.');
        Observer.Expect('M[1,0]|code', 'IndexOutOfBounds');
        Observer.Expect('index maxint|text', 'Index out of bounds.');
        Observer.Expect('index maxint|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure Array_DifferentSizeAssignment()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Integer;
        B: array[3] of Integer;
    begin
        A[1] := 1;
        A[2] := 2;
        A[3] := 3;
        CopyArray(B, A, 1);
        A[1] := 100;
        Observer.Observe('B[1]', Format(B[1]));
        Observer.Observe('B[3]', Format(B[3]));
        Observer.Observe('A[1]', Format(A[1]));
        Observer.Expect('B[1]', '1');
        Observer.Expect('B[3]', '3');
        Observer.Expect('A[1]', '100');
        Observer.Verify();
    end;

    [Test]
    procedure Array_OfRecordsAndPassing()
    var
        Observer: Codeunit "Probe Observer";
        Tx: array[3] of Text;
    begin
        Tx[2] := 'mid';
        Observer.Observe('modified in proc', Modify(Tx));
        Observer.Observe('after proc', Tx[1] + '|' + Tx[2] + '|' + Tx[3]);
        Observer.Observe('modified var proc', ModifyVar(Tx));
        Observer.Observe('after var proc', Tx[1] + '|' + Tx[2] + '|' + Tx[3]);
        Observer.Expect('modified in proc', 'changed/mid');
        Observer.Expect('after proc', '|mid|');
        Observer.Expect('modified var proc', 'changed/mid');
        Observer.Expect('after var proc', 'changed|mid|');
        Observer.Verify();
    end;

    local procedure Modify(Values: array[3] of Text): Text
    begin
        Values[1] := 'changed';
        exit(Values[1] + '/' + Values[2]);
    end;

    local procedure ModifyVar(var Values: array[3] of Text): Text
    begin
        Values[1] := 'changed';
        exit(Values[1] + '/' + Values[2]);
    end;
}
