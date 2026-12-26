// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Array Transfer Other (99710), LT Array Transfer Impl (99711), LT Array Transfer Pub (99712)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// Transfers of an array parameter array[2, 3, 4] of Integer whose caller passed an array of another shape: the callee hands the parameter on (to a second procedure, a by-value copy, a procedure of another codeunit, an interface method, an event, a procedure result, an element-wise copy into a local).
//   Callers: 2x3x4 (declared shape), 4x3x2 and 2x2x2. For every transfer and for an entry parameter by 'var' and by value, the text is ArrayLen(M) and every dimension in the receiving procedure, the element at the receiving parameter's last cell by ArrayLen and at its declared last cell,
//   then a write at the first cell and the value read back, then (after the return) the entry parameter's first cell and the caller's first cell and ArrayLen(caller). A write reaches the caller only when every hop is a 'var' parameter.
// BC versions: 27, 28, 29

codeunit 99716 "LT Array Transfer 3D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Integer;
        Other: Codeunit "LT Array Transfer Other";
        Pub: Codeunit "LT Array Transfer Pub";

    [Test]
    procedure Transfer_3D_EntryVar_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 1) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 1) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 1) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 2) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 2) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 2) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 3) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 3) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 3) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 4) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 4) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 4) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 5) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 5) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 5) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 6) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 6) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 6) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 7) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 7) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 7) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=111 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 8) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 8) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 8) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=9000 | three first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=111 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 9) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 9) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 9) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 10) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 10) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 10) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 11) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 11) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 11) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=9000 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 12) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 12) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 12) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 | all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 | all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 | all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryVar_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3V(A2x3x4, 13) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3V(A4x3x2, 13) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3V(A2x2x2, 13) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'copied | all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'copy IndexOutOfBounds | all=24 d1=2 d2=3 d3=4 last=0 declared=0 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'copied | all=24 d1=2 d2=3 d3=4 last=0 declared=0 written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 1) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 1) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 1) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 2) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 2) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 2) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 3) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 3) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 3) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 4) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 4) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 4) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 5) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 5) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 5) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 6) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 6) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 6) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 7) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 7) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 7) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=111 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 8) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 8) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 8) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | mid first=9000 | three first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=111 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=111 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 9) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 9) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 9) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 10) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 10) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 10) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 11) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 11) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 11) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=9000 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 12) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 12) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 12) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'all=24 d1=2 d2=3 d3=4 | all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'all=24 d1=4 d2=3 d3=2 | all=24 d1=4 d2=3 d3=2 last=432 declared=IndexOutOfBounds written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'all=8 d1=2 d2=2 d3=2 | all=8 d1=2 d2=2 d3=2 last=222 declared=IndexOutOfBounds written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_3D_EntryValue_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A2x3x4: array[2, 3, 4] of Integer;
        A4x3x2: array[4, 3, 2] of Integer;
        A2x2x2: array[2, 2, 2] of Integer;
    begin
        Fill3_2x3x4(A2x3x4);
        Observer.Observe('caller 2x3x4', E3B(A2x3x4, 13) + ' | caller first=' + Format(A2x3x4[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x3x4)));
        Fill3_4x3x2(A4x3x2);
        Observer.Observe('caller 4x3x2', E3B(A4x3x2, 13) + ' | caller first=' + Format(A4x3x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A4x3x2)));
        Fill3_2x2x2(A2x2x2);
        Observer.Observe('caller 2x2x2', E3B(A2x2x2, 13) + ' | caller first=' + Format(A2x2x2[1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2)));
        Observer.Expect('caller 2x3x4', 'copied | all=24 d1=2 d2=3 d3=4 last=234 declared=234 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 4x3x2', 'copy IndexOutOfBounds | all=24 d1=2 d2=3 d3=4 last=0 declared=0 written=9000 | entry first=111 all=24 | caller first=111 all=24');
        Observer.Expect('caller 2x2x2', 'copied | all=24 d1=2 d2=3 d3=4 last=0 declared=0 written=9000 | entry first=111 all=8 | caller first=111 all=8');
        Observer.Verify();
    end;

    local procedure Fill3_2x3x4(var A: array[2, 3, 4] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 2 do
            for i2 := 1 to 3 do
                for i3 := 1 to 4 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill3_4x3x2(var A: array[4, 3, 2] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 4 do
            for i2 := 1 to 3 do
                for i3 := 1 to 2 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure Fill3_2x2x2(var A: array[2, 2, 2] of Integer)
    var
        i1, i2, i3: Integer;
    begin
        for i1 := 1 to 2 do
            for i2 := 1 to 2 do
                for i3 := 1 to 2 do
                    A[i1, i2, i3] := i1 * 100 + i2 * 10 + i3;
    end;

    local procedure E3V(var M: array[2, 3, 4] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap3DV(M);
            2:
                S := Snap3DB(M);
            3:
                S := Snap3OV(M);
            4:
                S := Snap3OB(M);
            5:
                S := Mid3VV(M);
            6:
                S := Mid3BV(M);
            7:
                S := Mid3VB(M);
            8:
                S := Mid3Three(M);
            9:
                S := Other.Snap3DV(M);
            10:
                S := ViaItf3(M);
            11:
                S := Pub.Raise3(M);
            12:
                S := ViaResult3(M);
            13:
                S := ViaCopy3(M);
        end;
        exit(S + ' | entry first=' + Format(M[1, 1, 1]) + ' all=' + Format(ArrayLen(M)));
    end;

    local procedure E3B(M: array[2, 3, 4] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap3DV(M);
            2:
                S := Snap3DB(M);
            3:
                S := Snap3OV(M);
            4:
                S := Snap3OB(M);
            5:
                S := Mid3VV(M);
            6:
                S := Mid3BV(M);
            7:
                S := Mid3VB(M);
            8:
                S := Mid3Three(M);
            9:
                S := Other.Snap3DV(M);
            10:
                S := ViaItf3(M);
            11:
                S := Pub.Raise3(M);
            12:
                S := ViaResult3(M);
            13:
                S := ViaCopy3(M);
        end;
        exit(S + ' | entry first=' + Format(M[1, 1, 1]) + ' all=' + Format(ArrayLen(M)));
    end;

    [TryFunction]
    local procedure TryGet3D(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer)
    begin
        Got := M[i1, i2, i3];
    end;

    local procedure Read3D(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer): Text
    begin
        if TryGet3D(M, i1, i2, i3) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap3DV(var M: array[2, 3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' last=' + Read3D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3));
        R += ' declared=' + Read3D(M, 2, 3, 4);
        M[1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1]);
        exit(R);
    end;

    local procedure Snap3DB(M: array[2, 3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' last=' + Read3D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3));
        R += ' declared=' + Read3D(M, 2, 3, 4);
        M[1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet3O(var M: array[3, 2, 4] of Integer; i1: Integer; i2: Integer; i3: Integer)
    begin
        Got := M[i1, i2, i3];
    end;

    local procedure Read3O(var M: array[3, 2, 4] of Integer; i1: Integer; i2: Integer; i3: Integer): Text
    begin
        if TryGet3O(M, i1, i2, i3) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap3OV(var M: array[3, 2, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' last=' + Read3O(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3));
        R += ' declared=' + Read3O(M, 3, 2, 4);
        M[1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1]);
        exit(R);
    end;

    local procedure Snap3OB(M: array[3, 2, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' last=' + Read3O(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3));
        R += ' declared=' + Read3O(M, 3, 2, 4);
        M[1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1]);
        exit(R);
    end;

    local procedure Mid3VV(var M: array[2, 3, 4] of Integer): Text
    begin
        exit(Snap3DV(M) + ' | mid first=' + Format(M[1, 1, 1]));
    end;

    local procedure Mid3BV(M: array[2, 3, 4] of Integer): Text
    begin
        exit(Snap3DV(M) + ' | mid first=' + Format(M[1, 1, 1]));
    end;

    local procedure Mid3VB(var M: array[2, 3, 4] of Integer): Text
    begin
        exit(Snap3DB(M) + ' | mid first=' + Format(M[1, 1, 1]));
    end;

    local procedure Mid3Three(var M: array[2, 3, 4] of Integer): Text
    begin
        exit(Mid3BV(M) + ' | three first=' + Format(M[1, 1, 1]));
    end;

    local procedure Ret3(var X: array[2, 3, 4] of Integer) Result: array[2, 3, 4] of Integer
    begin
        exit(X);
    end;

    local procedure ViaResult3(var M: array[2, 3, 4] of Integer): Text
    begin
        exit('all=' + Format(ArrayLen(Ret3(M))) + ' d1=' + Format(ArrayLen(Ret3(M), 1)) + ' d2=' + Format(ArrayLen(Ret3(M), 2)) + ' d3=' + Format(ArrayLen(Ret3(M), 3)) + ' | ' + Snap3DB(Ret3(M)));
    end;

    local procedure ViaItf3(var M: array[2, 3, 4] of Integer): Text
    var
        Impl: Codeunit "LT Array Transfer Impl";
        Itf: Interface "LT Array Transfer Itf";
    begin
        Itf := Impl;
        exit(Itf.Snap3V(M));
    end;

    [TryFunction]
    local procedure TryCopy3(var M: array[2, 3, 4] of Integer; var L: array[2, 3, 4] of Integer)
    var
        i1, i2, i3: Integer;
    begin
            for i1 := 1 to ArrayLen(M, 1) do
                for i2 := 1 to ArrayLen(M, 2) do
                    for i3 := 1 to ArrayLen(M, 3) do
                        L[i1, i2, i3] := M[i1, i2, i3];
    end;

    local procedure ViaCopy3(var M: array[2, 3, 4] of Integer): Text
    var
        L: array[2, 3, 4] of Integer;
        R: Text;
    begin
        if TryCopy3(M, L) then
            R := 'copied'
        else
            R := 'copy ' + GetLastErrorCode();
        exit(R + ' | ' + Snap3DV(L));
    end;

}
