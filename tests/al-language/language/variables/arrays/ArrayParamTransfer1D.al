// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Array Transfer Other (99710), LT Array Transfer Impl (99711), LT Array Transfer Pub (99712)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// Transfers of an array parameter array[5] of Integer whose caller passed an array of another shape: the callee hands the parameter on (to a second procedure, a by-value copy, a procedure of another codeunit, an interface method, an event, a procedure result, an element-wise copy into a local).
//   Callers: 5 (declared shape), 8 and 3. For every transfer and for an entry parameter by 'var' and by value, the text is ArrayLen(M) and every dimension in the receiving procedure, the element at the receiving parameter's last cell by ArrayLen and at its declared last cell,
//   then a write at the first cell and the value read back, then (after the return) the entry parameter's first cell and the caller's first cell and ArrayLen(caller). A write reaches the caller only when every hop is a 'var' parameter.
// BC versions: 27, 28, 29

codeunit 99714 "LT Array Transfer 1D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Integer;
        Other: Codeunit "LT Array Transfer Other";
        Pub: Codeunit "LT Array Transfer Pub";

    [Test]
    procedure Transfer_1D_EntryVar_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 1) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 1) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 1) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=9000 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=9000 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 2) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 2) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 2) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 3) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 3) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 3) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=3 written=9000 | entry first=9000 all=5 | caller first=9000 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=3 written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=3 written=9000 | entry first=9000 all=3 | caller first=9000 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 4) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 4) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 4) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=3 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=3 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=3 written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 5) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 5) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 5) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=9000 | entry first=9000 all=5 | caller first=9000 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=3 | caller first=9000 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 6) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 6) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 6) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 7) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 7) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 7) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=1 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=1 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=1 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 8) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 8) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 8) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=9000 | three first=1 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=9000 | three first=1 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=1 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 9) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 9) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 9) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=9000 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=9000 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 10) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 10) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 10) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=9000 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=9000 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 11) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 11) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 11) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=9000 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=9000 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=9000 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 12) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 12) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 12) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 | all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 | all=8 d1=8 last=8 declared=5 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 | all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryVar_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1V(A5, 13) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1V(A8, 13) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1V(A3, 13) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'copied | all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'copy IndexOutOfBounds | all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'copied | all=5 d1=5 last=0 declared=0 written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_01_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 1) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 1) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 1) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_02_SameValue()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 2) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 2) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 2) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_03_OtherDeclaredVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 3) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 3) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 3) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=3 written=9000 | entry first=9000 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=3 written=9000 | entry first=9000 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=3 written=9000 | entry first=9000 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_04_OtherDeclaredValue()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 4) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 4) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 4) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=3 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=3 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=3 written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_05_TwoHopsVarVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 5) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 5) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 5) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=9000 | entry first=9000 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=9000 | entry first=9000 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=9000 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_06_TwoHopsValueVar()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 6) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 6) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 6) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_07_TwoHopsVarValue()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 7) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 7) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 7) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=1 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=1 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=1 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_08_ThreeHops()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 8) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 8) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 8) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | mid first=9000 | three first=1 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | mid first=9000 | three first=1 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | mid first=9000 | three first=1 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_09_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 9) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 9) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 9) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_10_Interface()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 10) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 10) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 10) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_11_Event()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 11) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 11) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 11) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 last=5 declared=5 written=9000 | entry first=9000 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 last=8 declared=5 written=9000 | entry first=9000 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=9000 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_12_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 12) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 12) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 12) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'all=5 d1=5 | all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'all=8 d1=8 | all=8 d1=8 last=8 declared=5 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'all=3 d1=3 | all=3 d1=3 last=3 declared=IndexOutOfBounds written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    [Test]
    procedure Transfer_1D_EntryValue_13_ElementCopyToLocal()
    var
        Observer: Codeunit "Probe Observer";
        A5: array[5] of Integer;
        A8: array[8] of Integer;
        A3: array[3] of Integer;
    begin
        Fill1_5(A5);
        Observer.Observe('caller 5', E1B(A5, 13) + ' | caller first=' + Format(A5[1]) + ' all=' + Format(ArrayLen(A5)));
        Fill1_8(A8);
        Observer.Observe('caller 8', E1B(A8, 13) + ' | caller first=' + Format(A8[1]) + ' all=' + Format(ArrayLen(A8)));
        Fill1_3(A3);
        Observer.Observe('caller 3', E1B(A3, 13) + ' | caller first=' + Format(A3[1]) + ' all=' + Format(ArrayLen(A3)));
        Observer.Expect('caller 5', 'copied | all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=5 | caller first=1 all=5');
        Observer.Expect('caller 8', 'copy IndexOutOfBounds | all=5 d1=5 last=5 declared=5 written=9000 | entry first=1 all=8 | caller first=1 all=8');
        Observer.Expect('caller 3', 'copied | all=5 d1=5 last=0 declared=0 written=9000 | entry first=1 all=3 | caller first=1 all=3');
        Observer.Verify();
    end;

    local procedure Fill1_5(var A: array[5] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 5 do
            A[i1] := i1;
    end;

    local procedure Fill1_8(var A: array[8] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 8 do
            A[i1] := i1;
    end;

    local procedure Fill1_3(var A: array[3] of Integer)
    var
        i1: Integer;
    begin
        for i1 := 1 to 3 do
            A[i1] := i1;
    end;

    local procedure E1V(var M: array[5] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap1DV(M);
            2:
                S := Snap1DB(M);
            3:
                S := Snap1OV(M);
            4:
                S := Snap1OB(M);
            5:
                S := Mid1VV(M);
            6:
                S := Mid1BV(M);
            7:
                S := Mid1VB(M);
            8:
                S := Mid1Three(M);
            9:
                S := Other.Snap1DV(M);
            10:
                S := ViaItf1(M);
            11:
                S := Pub.Raise1(M);
            12:
                S := ViaResult1(M);
            13:
                S := ViaCopy1(M);
        end;
        exit(S + ' | entry first=' + Format(M[1]) + ' all=' + Format(ArrayLen(M)));
    end;

    local procedure E1B(M: array[5] of Integer; Chain: Integer): Text
    var
        S: Text;
    begin
        case Chain of
            1:
                S := Snap1DV(M);
            2:
                S := Snap1DB(M);
            3:
                S := Snap1OV(M);
            4:
                S := Snap1OB(M);
            5:
                S := Mid1VV(M);
            6:
                S := Mid1BV(M);
            7:
                S := Mid1VB(M);
            8:
                S := Mid1Three(M);
            9:
                S := Other.Snap1DV(M);
            10:
                S := ViaItf1(M);
            11:
                S := Pub.Raise1(M);
            12:
                S := ViaResult1(M);
            13:
                S := ViaCopy1(M);
        end;
        exit(S + ' | entry first=' + Format(M[1]) + ' all=' + Format(ArrayLen(M)));
    end;

    [TryFunction]
    local procedure TryGet1D(var M: array[5] of Integer; i1: Integer)
    begin
        Got := M[i1];
    end;

    local procedure Read1D(var M: array[5] of Integer; i1: Integer): Text
    begin
        if TryGet1D(M, i1) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap1DV(var M: array[5] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' last=' + Read1D(M, ArrayLen(M, 1));
        R += ' declared=' + Read1D(M, 5);
        M[1] := 9000;
        R += ' written=' + Format(M[1]);
        exit(R);
    end;

    local procedure Snap1DB(M: array[5] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' last=' + Read1D(M, ArrayLen(M, 1));
        R += ' declared=' + Read1D(M, 5);
        M[1] := 9000;
        R += ' written=' + Format(M[1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet1O(var M: array[3] of Integer; i1: Integer)
    begin
        Got := M[i1];
    end;

    local procedure Read1O(var M: array[3] of Integer; i1: Integer): Text
    begin
        if TryGet1O(M, i1) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    local procedure Snap1OV(var M: array[3] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' last=' + Read1O(M, ArrayLen(M, 1));
        R += ' declared=' + Read1O(M, 3);
        M[1] := 9000;
        R += ' written=' + Format(M[1]);
        exit(R);
    end;

    local procedure Snap1OB(M: array[3] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' last=' + Read1O(M, ArrayLen(M, 1));
        R += ' declared=' + Read1O(M, 3);
        M[1] := 9000;
        R += ' written=' + Format(M[1]);
        exit(R);
    end;

    local procedure Mid1VV(var M: array[5] of Integer): Text
    begin
        exit(Snap1DV(M) + ' | mid first=' + Format(M[1]));
    end;

    local procedure Mid1BV(M: array[5] of Integer): Text
    begin
        exit(Snap1DV(M) + ' | mid first=' + Format(M[1]));
    end;

    local procedure Mid1VB(var M: array[5] of Integer): Text
    begin
        exit(Snap1DB(M) + ' | mid first=' + Format(M[1]));
    end;

    local procedure Mid1Three(var M: array[5] of Integer): Text
    begin
        exit(Mid1BV(M) + ' | three first=' + Format(M[1]));
    end;

    local procedure Ret1(var X: array[5] of Integer) Result: array[5] of Integer
    begin
        exit(X);
    end;

    local procedure ViaResult1(var M: array[5] of Integer): Text
    begin
        exit('all=' + Format(ArrayLen(Ret1(M))) + ' d1=' + Format(ArrayLen(Ret1(M), 1)) + ' | ' + Snap1DB(Ret1(M)));
    end;

    local procedure ViaItf1(var M: array[5] of Integer): Text
    var
        Impl: Codeunit "LT Array Transfer Impl";
        Itf: Interface "LT Array Transfer Itf";
    begin
        Itf := Impl;
        exit(Itf.Snap1V(M));
    end;

    [TryFunction]
    local procedure TryCopy1(var M: array[5] of Integer; var L: array[5] of Integer)
    var
        i1: Integer;
    begin
            for i1 := 1 to ArrayLen(M, 1) do
                L[i1] := M[i1];
    end;

    local procedure ViaCopy1(var M: array[5] of Integer): Text
    var
        L: array[5] of Integer;
        R: Text;
    begin
        if TryCopy1(M, L) then
            R := 'copied'
        else
            R := 'copy ' + GetLastErrorCode();
        exit(R + ' | ' + Snap1DV(L));
    end;

}
