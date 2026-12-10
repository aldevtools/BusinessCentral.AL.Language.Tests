// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Array Transfer Other (99710), LT Array Transfer Impl (99711), LT Array Transfer Pub (99712)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// Transfers of an array parameter array[3, 4] of Integer whose caller passed an array of another shape: the callee hands the parameter on (to a second procedure, a by-value copy, a procedure of another codeunit, an interface method, an event, a procedure result, an element-wise copy into a local).
//   Callers: 3x4 (declared shape), 4x3 and 2x2. For every transfer and for an entry parameter by 'var' and by value, the text is ArrayLen(M) and every dimension in the receiving procedure, the element at the receiving parameter's last cell by ArrayLen and at its declared last cell,
//   then a write at the first cell and the value read back, then (after the return) the entry parameter's first cell and the caller's first cell and ArrayLen(caller). A write reaches the caller only when every hop is a 'var' parameter.
// BC versions: 27, 28, 29

codeunit 99715 "LT Array Transfer 2D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Integer;
        Other: Codeunit "LT Array Transfer Other";
        Pub: Codeunit "LT Array Transfer Pub";

    [Test]
    procedure Transfer_2D_EntryVar_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 1) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 1) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 1) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=9000 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 2) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 2) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 2) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 3) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 3) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 3) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=9000 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 4) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 4) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 4) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 5) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 5) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 5) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=4 | caller first=9000 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 6) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 6) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 6) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 7) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 7) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 7) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=11 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 8) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 8) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 8) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=9000 | three first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=11 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 9) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 9) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 9) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=9000 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 10) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 10) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 10) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=9000 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 11) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 11) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 11) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=9000 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=9000 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 12) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 12) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 12) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 | all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 | all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 | all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryVar_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2V(A3x4, 13) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2V(A4x3, 13) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2V(A2x2, 13) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'copied | all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'copy IndexOutOfBounds | all=12 d1=3 d2=4 last=0 declared=0 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'copied | all=12 d1=3 d2=4 last=0 declared=0 written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 1) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 1) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 1) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 2) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 2) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 2) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 3) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 3) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 3) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 4) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 4) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 4) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 5) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 5) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 5) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 6) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 6) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 6) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 7) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 7) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 7) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=11 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 8) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 8) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 8) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | mid first=9000 | three first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=11 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=11 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 9) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 9) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 9) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 10) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 10) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 10) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 11) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 11) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 11) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=9000 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=9000 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 12) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 12) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 12) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'all=12 d1=3 d2=4 | all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'all=12 d1=4 d2=3 | all=12 d1=4 d2=3 last=43 declared=IndexOutOfBounds written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'all=4 d1=2 d2=2 | all=4 d1=2 d2=2 last=22 declared=IndexOutOfBounds written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_2D_EntryValue_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A3x4: array[3, 4] of Integer;
        A4x3: array[4, 3] of Integer;
        A2x2: array[2, 2] of Integer;
    begin
        Fill2_3x4(A3x4);
        Observer.Observe('caller 3x4', E2B(A3x4, 13) + ' | caller first=' + Format(A3x4[1, 1]) + ' all=' + Format(ArrayLen(A3x4)));
        Fill2_4x3(A4x3);
        Observer.Observe('caller 4x3', E2B(A4x3, 13) + ' | caller first=' + Format(A4x3[1, 1]) + ' all=' + Format(ArrayLen(A4x3)));
        Fill2_2x2(A2x2);
        Observer.Observe('caller 2x2', E2B(A2x2, 13) + ' | caller first=' + Format(A2x2[1, 1]) + ' all=' + Format(ArrayLen(A2x2)));
        Observer.Expect('caller 3x4', 'copied | all=12 d1=3 d2=4 last=34 declared=34 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 4x3', 'copy IndexOutOfBounds | all=12 d1=3 d2=4 last=0 declared=0 written=9000 | entry first=11 all=12 | caller first=11 all=12');
        Observer.Expect('caller 2x2', 'copied | all=12 d1=3 d2=4 last=0 declared=0 written=9000 | entry first=11 all=4 | caller first=11 all=4');
        Observer.Verify();
    end;

    local procedure Fill2_3x4(var A: array[3, 4] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 3 do
            for i2 := 1 to 4 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure Fill2_4x3(var A: array[4, 3] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 4 do
            for i2 := 1 to 3 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure Fill2_2x2(var A: array[2, 2] of Integer)
    var
        i1, i2: Integer;
    begin
        for i1 := 1 to 2 do
            for i2 := 1 to 2 do
                A[i1, i2] := i1 * 10 + i2;
    end;

    local procedure E2V(var M: array[3, 4] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap2DV(M);
            2:
                S := Snap2DB(M);
            3:
                S := Snap2OV(M);
            4:
                S := Snap2OB(M);
            5:
                S := Mid2VV(M);
            6:
                S := Mid2BV(M);
            7:
                S := Mid2VB(M);
            8:
                S := Mid2Three(M);
            9:
                S := Other.Snap2DV(M);
            10:
                S := ViaItf2(M);
            11:
                S := Pub.Raise2(M);
            12:
                S := ViaResult2(M);
            13:
                S := ViaCopy2(M);
        end;
        exit(S + ' | entry first=' + Format(M[1, 1]) + ' all=' + Format(ArrayLen(M)));
    end;

    local procedure E2B(M: array[3, 4] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap2DV(M);
            2:
                S := Snap2DB(M);
            3:
                S := Snap2OV(M);
            4:
                S := Snap2OB(M);
            5:
                S := Mid2VV(M);
            6:
                S := Mid2BV(M);
            7:
                S := Mid2VB(M);
            8:
                S := Mid2Three(M);
            9:
                S := Other.Snap2DV(M);
            10:
                S := ViaItf2(M);
            11:
                S := Pub.Raise2(M);
            12:
                S := ViaResult2(M);
            13:
                S := ViaCopy2(M);
        end;
        exit(S + ' | entry first=' + Format(M[1, 1]) + ' all=' + Format(ArrayLen(M)));
    end;

    [TryFunction]
    local procedure TryGet2D(var M: array[3, 4] of Integer; i1: Integer; i2: Integer)
    begin
        Got := M[i1, i2];
    end;

    local procedure Read2D(var M: array[3, 4] of Integer; i1: Integer; i2: Integer): Text
    begin
        if TryGet2D(M, i1, i2) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap2DV(var M: array[3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' last=' + Read2D(M, ArrayLen(M, 1), ArrayLen(M, 2));
        R += ' declared=' + Read2D(M, 3, 4);
        M[1, 1] := 9000;
        R += ' written=' + Format(M[1, 1]);
        exit(R);
    end;

    local procedure Snap2DB(M: array[3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' last=' + Read2D(M, ArrayLen(M, 1), ArrayLen(M, 2));
        R += ' declared=' + Read2D(M, 3, 4);
        M[1, 1] := 9000;
        R += ' written=' + Format(M[1, 1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet2O(var M: array[2, 6] of Integer; i1: Integer; i2: Integer)
    begin
        Got := M[i1, i2];
    end;

    local procedure Read2O(var M: array[2, 6] of Integer; i1: Integer; i2: Integer): Text
    begin
        if TryGet2O(M, i1, i2) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap2OV(var M: array[2, 6] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' last=' + Read2O(M, ArrayLen(M, 1), ArrayLen(M, 2));
        R += ' declared=' + Read2O(M, 2, 6);
        M[1, 1] := 9000;
        R += ' written=' + Format(M[1, 1]);
        exit(R);
    end;

    local procedure Snap2OB(M: array[2, 6] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' last=' + Read2O(M, ArrayLen(M, 1), ArrayLen(M, 2));
        R += ' declared=' + Read2O(M, 2, 6);
        M[1, 1] := 9000;
        R += ' written=' + Format(M[1, 1]);
        exit(R);
    end;

    local procedure Mid2VV(var M: array[3, 4] of Integer): Text
    begin
        exit(Snap2DV(M) + ' | mid first=' + Format(M[1, 1]));
    end;

    local procedure Mid2BV(M: array[3, 4] of Integer): Text
    begin
        exit(Snap2DV(M) + ' | mid first=' + Format(M[1, 1]));
    end;

    local procedure Mid2VB(var M: array[3, 4] of Integer): Text
    begin
        exit(Snap2DB(M) + ' | mid first=' + Format(M[1, 1]));
    end;

    local procedure Mid2Three(var M: array[3, 4] of Integer): Text
    begin
        exit(Mid2BV(M) + ' | three first=' + Format(M[1, 1]));
    end;

    local procedure Ret2(var X: array[3, 4] of Integer) Result: array[3, 4] of Integer
    begin
        exit(X);
    end;

    local procedure ViaResult2(var M: array[3, 4] of Integer): Text
    begin
        exit('all=' + Format(ArrayLen(Ret2(M))) + ' d1=' + Format(ArrayLen(Ret2(M), 1)) + ' d2=' + Format(ArrayLen(Ret2(M), 2)) + ' | ' + Snap2DB(Ret2(M)));
    end;

    local procedure ViaItf2(var M: array[3, 4] of Integer): Text
    var
        Impl: Codeunit "LT Array Transfer Impl";
        Itf: Interface "LT Array Transfer Itf";
    begin
        Itf := Impl;
        exit(Itf.Snap2V(M));
    end;

    [TryFunction]
    local procedure TryCopy2(var M: array[3, 4] of Integer; var L: array[3, 4] of Integer)
    var
        i1, i2: Integer;
    begin
            for i1 := 1 to ArrayLen(M, 1) do
                for i2 := 1 to ArrayLen(M, 2) do
                    L[i1, i2] := M[i1, i2];
    end;

    local procedure ViaCopy2(var M: array[3, 4] of Integer): Text
    var
        L: array[3, 4] of Integer;
        R: Text;
    begin
        if TryCopy2(M, L) then
            R := 'copied'
        else
            R := 'copy ' + GetLastErrorCode();
        exit(R + ' | ' + Snap2DV(L));
    end;

}
