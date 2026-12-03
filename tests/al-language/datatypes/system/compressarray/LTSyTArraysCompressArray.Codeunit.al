// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copyarray-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// CopyArray, ArrayLen, CompressArray, arrays and multi-dimensional arrays, Clear and bounds errors.
// BC versions: 29 (27 and 28 by CI)

codeunit 56228 "LT SyT Arrays CompressArray"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CompressArray_Texts()
    var
        Observer: Codeunit "Probe Observer";
        T: array[6] of Text;
        i: Integer;
        Joined: Text;
    begin
        T[1] := 'a';
        T[2] := '';
        T[3] := 'b';
        T[4] := '';
        T[5] := '';
        T[6] := 'c';
        CompressArray(T);
        for i := 1 to 6 do
            Joined += '[' + T[i] + ']';
        Observer.Observe('compressed', Joined);
        Observer.Observe('len', Format(ArrayLen(T)));
        Clear(T);
        CompressArray(T);
        Joined := '';
        for i := 1 to 6 do
            Joined += '[' + T[i] + ']';
        Observer.Observe('all empty', Joined);
        T[6] := 'z';
        CompressArray(T);
        Observer.Observe('last moved first', T[1] + '|' + T[6]);
        T[1] := 'p';
        T[2] := 'q';
        T[3] := 'r';
        T[4] := 's';
        T[5] := 't';
        T[6] := 'u';
        CompressArray(T);
        Joined := '';
        for i := 1 to 6 do
            Joined += '[' + T[i] + ']';
        Observer.Observe('full unchanged', Joined);
        Observer.Expect('compressed', '[a][b][c][][][]');
        Observer.Expect('len', '6');
        Observer.Expect('all empty', '[][][][][][]');
        Observer.Expect('last moved first', 'z|');
        Observer.Expect('full unchanged', '[p][q][r][s][t][u]');
        Observer.Verify();
    end;
}
