// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Array Transfer Other (99710), LT Array Transfer Impl (99711), LT Array Transfer Pub (99712)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// Transfers of an array parameter array[2, 2, 2, 2] of Integer whose caller passed an array of another shape: the callee hands the parameter on (to a second procedure, a by-value copy, a procedure of another codeunit, an interface method, an event, a procedure result, an element-wise copy into a local).
//   Callers: 2x2x2x2 (declared shape), 1x2x2x4 and 2x1x2x2. For every transfer and for an entry parameter by 'var' and by value, the text is ArrayLen(M) and every dimension in the receiving procedure, the element at the receiving parameter's last cell by ArrayLen and at its declared last cell,
//   then a write at the first cell and the value read back, then (after the return) the entry parameter's first cell and the caller's first cell and ArrayLen(caller). A write reaches the caller only when every hop is a 'var' parameter.
// BC versions: 27, 28, 29

codeunit 99717 "LT Array Transfer 4D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Integer;
        Other: Codeunit "LT Array Transfer Other";
        Pub: Codeunit "LT Array Transfer Pub";

    [Test]
    procedure Transfer_4D_EntryVar_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 1) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 1) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 1) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 2) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 2) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 2) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 3) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 3) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 3) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 4) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 4) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 4) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 5) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 5) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 5) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 6) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 6) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 6) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 7) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 7) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 7) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=1111 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 8) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 8) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 8) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=9000 | three first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=1111 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 9) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 9) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 9) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 10) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 10) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 10) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 11) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 11) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 11) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=9000 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 12) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 12) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 12) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 | all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 | all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 | all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryVar_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4V(A2x2x2x2, 13) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4V(A1x2x2x4, 13) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4V(A2x1x2x2, 13) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'copied | all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'copy IndexOutOfBounds | all=16 d1=2 d2=2 d3=2 d4=2 last=0 declared=0 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'copied | all=16 d1=2 d2=2 d3=2 d4=2 last=0 declared=0 written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 1) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 1) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 1) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 2) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 2) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 2) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 3) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 3) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 3) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 4) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 4) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 4) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 5) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 5) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 5) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 6) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 6) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 6) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 7) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 7) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 7) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=1111 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 8) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 8) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 8) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | mid first=9000 | three first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=1111 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=1111 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 9) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 9) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 9) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 10) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 10) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 10) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 11) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 11) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 11) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=9000 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=9000 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 12) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 12) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 12) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'all=16 d1=2 d2=2 d3=2 d4=2 | all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'all=16 d1=1 d2=2 d3=2 d4=4 | all=16 d1=1 d2=2 d3=2 d4=4 last=1224 declared=IndexOutOfBounds written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'all=8 d1=2 d2=1 d3=2 d4=2 | all=8 d1=2 d2=1 d3=2 d4=2 last=2122 declared=IndexOutOfBounds written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_4D_EntryValue_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A2x2x2x2: array[2, 2, 2, 2] of Integer;
        A1x2x2x4: array[1, 2, 2, 4] of Integer;
        A2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Fill4_2x2x2x2(A2x2x2x2);
        Observer.Observe('caller 2x2x2x2', E4B(A2x2x2x2, 13) + ' | caller first=' + Format(A2x2x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x2x2x2)));
        Fill4_1x2x2x4(A1x2x2x4);
        Observer.Observe('caller 1x2x2x4', E4B(A1x2x2x4, 13) + ' | caller first=' + Format(A1x2x2x4[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A1x2x2x4)));
        Fill4_2x1x2x2(A2x1x2x2);
        Observer.Observe('caller 2x1x2x2', E4B(A2x1x2x2, 13) + ' | caller first=' + Format(A2x1x2x2[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(A2x1x2x2)));
        Observer.Expect('caller 2x2x2x2', 'copied | all=16 d1=2 d2=2 d3=2 d4=2 last=2222 declared=2222 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 1x2x2x4', 'copy IndexOutOfBounds | all=16 d1=2 d2=2 d3=2 d4=2 last=0 declared=0 written=9000 | entry first=1111 all=16 | caller first=1111 all=16');
        Observer.Expect('caller 2x1x2x2', 'copied | all=16 d1=2 d2=2 d3=2 d4=2 last=0 declared=0 written=9000 | entry first=1111 all=8 | caller first=1111 all=8');
        Observer.Verify();
    end;

    local procedure Fill4_2x2x2x2(var A: array[2, 2, 2, 2] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 2 do
            for i2 := 1 to 2 do
                for i3 := 1 to 2 do
                    for i4 := 1 to 2 do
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

    local procedure Fill4_2x1x2x2(var A: array[2, 1, 2, 2] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
        for i1 := 1 to 2 do
            for i2 := 1 to 1 do
                for i3 := 1 to 2 do
                    for i4 := 1 to 2 do
                        A[i1, i2, i3, i4] := i1 * 1000 + i2 * 100 + i3 * 10 + i4;
    end;

    local procedure E4V(var M: array[2, 2, 2, 2] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap4DV(M);
            2:
                S := Snap4DB(M);
            3:
                S := Snap4OV(M);
            4:
                S := Snap4OB(M);
            5:
                S := Mid4VV(M);
            6:
                S := Mid4BV(M);
            7:
                S := Mid4VB(M);
            8:
                S := Mid4Three(M);
            9:
                S := Other.Snap4DV(M);
            10:
                S := ViaItf4(M);
            11:
                S := Pub.Raise4(M);
            12:
                S := ViaResult4(M);
            13:
                S := ViaCopy4(M);
        end;
        exit(S + ' | entry first=' + Format(M[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(M)));
    end;

    local procedure E4B(M: array[2, 2, 2, 2] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap4DV(M);
            2:
                S := Snap4DB(M);
            3:
                S := Snap4OV(M);
            4:
                S := Snap4OB(M);
            5:
                S := Mid4VV(M);
            6:
                S := Mid4BV(M);
            7:
                S := Mid4VB(M);
            8:
                S := Mid4Three(M);
            9:
                S := Other.Snap4DV(M);
            10:
                S := ViaItf4(M);
            11:
                S := Pub.Raise4(M);
            12:
                S := ViaResult4(M);
            13:
                S := ViaCopy4(M);
        end;
        exit(S + ' | entry first=' + Format(M[1, 1, 1, 1]) + ' all=' + Format(ArrayLen(M)));
    end;

    [TryFunction]
    local procedure TryGet4D(var M: array[2, 2, 2, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer)
    begin
        Got := M[i1, i2, i3, i4];
    end;

    local procedure Read4D(var M: array[2, 2, 2, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer): Text
    begin
        if TryGet4D(M, i1, i2, i3, i4) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap4DV(var M: array[2, 2, 2, 2] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' d4=' + Format(ArrayLen(M, 4));
        R += ' last=' + Read4D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3), ArrayLen(M, 4));
        R += ' declared=' + Read4D(M, 2, 2, 2, 2);
        M[1, 1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1, 1]);
        exit(R);
    end;

    local procedure Snap4DB(M: array[2, 2, 2, 2] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' d4=' + Format(ArrayLen(M, 4));
        R += ' last=' + Read4D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3), ArrayLen(M, 4));
        R += ' declared=' + Read4D(M, 2, 2, 2, 2);
        M[1, 1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1, 1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet4O(var M: array[4, 2, 1, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer)
    begin
        Got := M[i1, i2, i3, i4];
    end;

    local procedure Read4O(var M: array[4, 2, 1, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer): Text
    begin
        if TryGet4O(M, i1, i2, i3, i4) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap4OV(var M: array[4, 2, 1, 2] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' d4=' + Format(ArrayLen(M, 4));
        R += ' last=' + Read4O(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3), ArrayLen(M, 4));
        R += ' declared=' + Read4O(M, 4, 2, 1, 2);
        M[1, 1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1, 1]);
        exit(R);
    end;

    local procedure Snap4OB(M: array[4, 2, 1, 2] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' d4=' + Format(ArrayLen(M, 4));
        R += ' last=' + Read4O(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3), ArrayLen(M, 4));
        R += ' declared=' + Read4O(M, 4, 2, 1, 2);
        M[1, 1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1, 1]);
        exit(R);
    end;

    local procedure Mid4VV(var M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit(Snap4DV(M) + ' | mid first=' + Format(M[1, 1, 1, 1]));
    end;

    local procedure Mid4BV(M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit(Snap4DV(M) + ' | mid first=' + Format(M[1, 1, 1, 1]));
    end;

    local procedure Mid4VB(var M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit(Snap4DB(M) + ' | mid first=' + Format(M[1, 1, 1, 1]));
    end;

    local procedure Mid4Three(var M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit(Mid4BV(M) + ' | three first=' + Format(M[1, 1, 1, 1]));
    end;

    local procedure Ret4(var X: array[2, 2, 2, 2] of Integer) Result: array[2, 2, 2, 2] of Integer
    begin
        exit(X);
    end;

    local procedure ViaResult4(var M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit('all=' + Format(ArrayLen(Ret4(M))) + ' d1=' + Format(ArrayLen(Ret4(M), 1)) + ' d2=' + Format(ArrayLen(Ret4(M), 2)) + ' d3=' + Format(ArrayLen(Ret4(M), 3)) + ' d4=' + Format(ArrayLen(Ret4(M), 4)) + ' | ' + Snap4DB(Ret4(M)));
    end;

    local procedure ViaItf4(var M: array[2, 2, 2, 2] of Integer): Text
    var
        Impl: Codeunit "LT Array Transfer Impl";
        Itf: Interface "LT Array Transfer Itf";
    begin
        Itf := Impl;
        exit(Itf.Snap4V(M));
    end;

    [TryFunction]
    local procedure TryCopy4(var M: array[2, 2, 2, 2] of Integer; var L: array[2, 2, 2, 2] of Integer)
    var
        i1, i2, i3, i4: Integer;
    begin
            for i1 := 1 to ArrayLen(M, 1) do
                for i2 := 1 to ArrayLen(M, 2) do
                    for i3 := 1 to ArrayLen(M, 3) do
                        for i4 := 1 to ArrayLen(M, 4) do
                            L[i1, i2, i3, i4] := M[i1, i2, i3, i4];
    end;

    local procedure ViaCopy4(var M: array[2, 2, 2, 2] of Integer): Text
    var
        L: array[2, 2, 2, 2] of Integer;
        R: Text;
    begin
        if TryCopy4(M, L) then
            R := 'copied'
        else
            R := 'copy ' + GetLastErrorCode();
        exit(R + ' | ' + Snap4DV(L));
    end;

}
