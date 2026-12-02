// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 73925
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: "A chained index of a multi-dimensional array, and a row of one" (Page extension overload of a base page procedure ...): B := A[2] with B: array[3], ArrayLen(A[2])
// Facts: ArrayLen of a row and of the whole array, ArrayLen(A, 1) and ArrayLen(A, 2), a row assigned to a one-dimensional array of the row's length
// BC versions: 29 (27 and 28 by CI)
// Note for the lead: if a form does not compile on BC, drop that test (the failure to compile is the observation: a must-not-compile case).

codeunit 73925 "LT PnF Array Row Assign"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Array_ArrayLen_Dimensions()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
    begin
        Observer.Observe('len', Format(ArrayLen(A)));
        Observer.Observe('len_dim1', Format(ArrayLen(A, 1)));
        Observer.Observe('len_dim2', Format(ArrayLen(A, 2)));
        Observer.Expect('len', '12');
        Observer.Expect('len_dim1', '3');
        Observer.Expect('len_dim2', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Array_ArrayLen_Row()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3, 4] of Integer;
    begin
        Observer.Observe('len_row', Format(ArrayLen(A[2])));
        Observer.Expect('len_row', '4');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Values()
    var
        Observer: Codeunit "Probe Observer";
        A: array[7] of Integer;
        M: array[3, 4] of Integer;
        T: array[2, 3, 5] of Text;
        Single: array[1] of Boolean;
    begin
        Observer.Observe('1d', Format(ArrayLen(A)));
        Observer.Observe('2d total', Format(ArrayLen(M)));
        Observer.Observe('2d dim 1', Format(ArrayLen(M, 1)));
        Observer.Observe('2d dim 2', Format(ArrayLen(M, 2)));
        Observer.Observe('3d total', Format(ArrayLen(T)));
        Observer.Observe('3d dim 1', Format(ArrayLen(T, 1)));
        Observer.Observe('3d dim 2', Format(ArrayLen(T, 2)));
        Observer.Observe('3d dim 3', Format(ArrayLen(T, 3)));
        Observer.Observe('1d dim 1', Format(ArrayLen(A, 1)));
        Observer.Observe('single', Format(ArrayLen(Single)));
        asserterror Observer.Observe('dim 3 of 2d', Format(ArrayLen(M, 3)));
        Observer.ObserveError('dim 3 of 2d');
        asserterror Observer.Observe('dim 0', Format(ArrayLen(M, 0)));
        Observer.ObserveError('dim 0');
        Observer.Expect('1d', '7');
        Observer.Expect('2d total', '12');
        Observer.Expect('2d dim 1', '3');
        Observer.Expect('2d dim 2', '4');
        Observer.Expect('3d total', '30');
        Observer.Expect('3d dim 1', '2');
        Observer.Expect('3d dim 2', '3');
        Observer.Expect('3d dim 3', '5');
        Observer.Expect('1d dim 1', '7');
        Observer.Expect('single', '1');
        Observer.Expect('dim 3 of 2d|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 3. The permitted range is: from 1 to 2.');
        Observer.Expect('dim 3 of 2d|code', 'OutsidePermittedRange');
        Observer.Expect('dim 0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2.');
        Observer.Expect('dim 0|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;
}
