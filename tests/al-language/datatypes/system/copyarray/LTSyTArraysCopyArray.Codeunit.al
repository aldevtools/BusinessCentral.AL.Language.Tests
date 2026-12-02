// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copyarray-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// CopyArray, ArrayLen, CompressArray, arrays and multi-dimensional arrays, Clear and bounds errors.
// BC versions: 29 (27 and 28 by CI)

codeunit 56227 "LT SyT Arrays CopyArray"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CopyArray_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Src: array[5] of Integer;
        Dst: array[5] of Integer;
        Small: array[2] of Integer;
        i: Integer;
        Joined: Text;
    begin
        for i := 1 to 5 do
            Src[i] := i * 10;
        CopyArray(Dst, Src, 1);
        for i := 1 to 5 do
            Joined += Format(Dst[i]) + ',';
        Observer.Observe('full', Joined);
        Clear(Dst);
        asserterror CopyArray(Dst, Src, 3);
        Observer.ObserveError('af30');
        Joined := '';
        for i := 1 to 5 do
            Joined += Format(Dst[i]) + ',';
        Observer.Observe('from 3', Joined);
        Clear(Dst);
        asserterror CopyArray(Dst, Src, 2, 2);
        Observer.ObserveError('af37');
        Joined := '';
        for i := 1 to 5 do
            Joined += Format(Dst[i]) + ',';
        Observer.Observe('from 2 count 2', Joined);
        Clear(Dst);
        asserterror CopyArray(Dst, Src, 1, 0);
        Observer.ObserveError('af44');
        Joined := '';
        for i := 1 to 5 do
            Joined += Format(Dst[i]) + ',';
        Observer.Observe('count 0', Joined);
        CopyArray(Small, Src, 1, 2);
        Observer.Observe('small', Format(Small[1]) + ',' + Format(Small[2]));
        asserterror CopyArray(Small, Src, 1);
        Observer.ObserveError('into smaller');
        asserterror CopyArray(Dst, Src, 6);
        Observer.ObserveError('from 6');
        asserterror CopyArray(Dst, Src, 0);
        Observer.ObserveError('from 0');
        asserterror CopyArray(Dst, Src, 1, 6);
        Observer.ObserveError('count 6');
        asserterror CopyArray(Dst, Src, 1, -1);
        Observer.ObserveError('count -1');
        asserterror CopyArray(Dst, Src, 5, 2);
        Observer.ObserveError('from 5 count 2');
        Observer.Expect('full', '10,20,30,40,50,');
        Observer.Expect('af30|text', 'CopyArray: The length parameter 3 does not match the length of the destination array 5.');
        Observer.Expect('af30|code', 'ArrayLengthMismatch');
        Observer.Expect('from 3', '0,0,0,0,0,');
        Observer.Expect('af37|text', 'CopyArray: The length parameter 2 does not match the length of the destination array 5.');
        Observer.Expect('af37|code', 'ArrayLengthMismatch');
        Observer.Expect('from 2 count 2', '0,0,0,0,0,');
        Observer.Expect('af44|text', 'CopyArray: The length parameter 0 does not match the length of the destination array 5.');
        Observer.Expect('af44|code', 'ArrayLengthMismatch');
        Observer.Expect('count 0', '0,0,0,0,0,');
        Observer.Expect('small', '10,20');
        Observer.Expect('into smaller|text', 'CopyArray: The length parameter 5 does not match the length of the destination array 2.');
        Observer.Expect('into smaller|code', 'ArrayLengthMismatch');
        Observer.Expect('from 6|text', 'CopyArray: The length parameter 0 does not match the length of the destination array 5.');
        Observer.Expect('from 6|code', 'ArrayLengthMismatch');
        Observer.Expect('from 0|text', 'CopyArray: The length parameter 6 does not match the length of the destination array 5.');
        Observer.Expect('from 0|code', 'ArrayLengthMismatch');
        Observer.Expect('count 6|text', 'CopyArray: The length parameter 6 does not match the length of the destination array 5.');
        Observer.Expect('count 6|code', 'ArrayLengthMismatch');
        Observer.Expect('count -1|text', 'CopyArray: The length parameter -1 does not match the length of the destination array 5.');
        Observer.Expect('count -1|code', 'ArrayLengthMismatch');
        Observer.Expect('from 5 count 2|text', 'CopyArray: The length parameter 2 does not match the length of the destination array 5.');
        Observer.Expect('from 5 count 2|code', 'ArrayLengthMismatch');
        Observer.Verify();
    end;

    [Test]
    procedure CopyArray_Texts()
    var
        Observer: Codeunit "Probe Observer";
        Src: array[3] of Text;
        Dst: array[3] of Text;
        Code3: array[3] of Code[3];
    begin
        Src[1] := 'a';
        Src[2] := 'b';
        Src[3] := 'c';
        asserterror CopyArray(Dst, Src, 2);
        Observer.ObserveError('af76');
        Observer.Observe('dst1', Dst[1]);
        Observer.Observe('dst2', Dst[2]);
        Observer.Observe('dst3', Dst[3]);
        Code3[1] := 'xyz';
        Observer.Observe('code', Code3[1]);
        asserterror Code3[1] := 'toolong';
        Observer.ObserveError('code overflow');
        Observer.Expect('af76|text', 'CopyArray: The length parameter 2 does not match the length of the destination array 3.');
        Observer.Expect('af76|code', 'ArrayLengthMismatch');
        Observer.Expect('dst1', '');
        Observer.Expect('dst2', '');
        Observer.Expect('dst3', '');
        Observer.Expect('code', 'XYZ');
        Observer.Expect('code overflow|text', 'The length of the string is 7, but it must be less than or equal to 3 characters. Value: toolong');
        Observer.Expect('code overflow|code', 'StringLengthExceeded');
        Observer.Verify();
    end;
}
