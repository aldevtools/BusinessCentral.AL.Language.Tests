// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope (Cloud). TestPage.
// local object: the step after TestPage.Last() on page "LAL Part Fn" and the row count of the list decide the answer, the current row and the calls
// Fixtures used: Probe Observer (codeunit 69160); own objects of the LAL after-last matrix file (table 53687, log codeunit 53641, list pages);
//   log codeunit 53670 of this group of files
// Probe (al-runtime-rs issue 6924). Each test opens the page (OpenView, 19, 20, 21, 39, 40, 41 and 61 rows), calls Last() and then the steps in its name:
//   None (no further step), Last, Prev, Next, First, E (Editable()), GkFirst, GkMid and GkLast (GoToKey to row 1, row N div 2, row N), GrMid
//   (GoToRecord to row N div 2), FindFirstMiss, FindNextMiss and FindPrevMiss (FindFirstField, FindNextField and FindPreviousField of Id with the
//   text of N div 2; a text matches no row of the Integer field, so these measure a search without a match).
//   The observation 'cell' is, per call: the call, its answer, the current row (@) and the log of the calls the page made
//   (R OnAfterGetRecord, C OnAfterGetCurrRecord, F column function, P and Q part triggers, F(..) and N(..) find triggers), with the entry count in front.
//   A block that repeats with every row number one higher is written once as {block}xTIMES. The log of the first Last() is kept only in the None tests.
// The table of what these cells pin is at the top of LastOnLongListStepsPlain.al.
// Cells asserted elsewhere and not repeated here: see LastOnLongListStepsAfterLast.al and LastOnLongListAfterLastMatrix.al in this folder.
// Not measured: more than 61 rows, a search that finds a row, a page without OnAfterGetCurrRecord or without row triggers, a second key, sorting,
//   filters, OnNewRecord, steps after a table write, an editable list with a part, routes other than OpenView and OpenEdit.
// Result: measured on BC 28.5; 27.5 and 29.0 are measured by the CI run of these files.
// CLAIM: After Last() on a list, a further step reads only what the step itself needs: a second Last() and Next() read no row of a read-only list, Previous() and First() read their destination row, GoToKey, GoToRecord and a search without a match walk row by row.
// BC versions: 27, 28, 29

codeunit 53663 "LAL Steps PartFn"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";
        Rows: Integer;

    [Test]
    procedure PartFn_19Rows_View_None()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_Last()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | L Yes @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | P Yes @18 7:R18;R18;F18;C18;F18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | N No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkN Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Ff No @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Fn No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Fp No @19 131:R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | P Yes @18 7:R18;R18;F18;C18;F18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | N No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9 | P Yes @8 7:R8;R8;F8;C8;F8;P8;Q8');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9 | N Yes @10 7:R10;R10;F10;C10;F10;P10;Q10');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9 | P Yes @8 7:R8;R8;F8;C8;F8;P8;Q8');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9 | N Yes @10 7:R10;R10;F10;C10;F10;P10;Q10');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 63:{R1;R1;F1;C1;F1;P1;Q1}x9 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_19Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | L Yes @19 0: | P Yes @18 7:R18;R18;F18;C18;F18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_None()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 7:R20;R20;F20;C20;F20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_Last()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | N No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkN Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Ff No @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fn No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fp No @20 138:R19;R19;F19;C19;F19;P19;Q19;R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | N No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | P Yes @9 7:R9;R9;F9;C9;F9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | N Yes @11 7:R11;R11;F11;C11;F11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | P Yes @9 7:R9;R9;F9;C9;F9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | N Yes @11 7:R11;R11;F11;C11;F11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_20Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 0: | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_None()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 9:R20;R21;F21;R21;F21;C21;F21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_Last()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | L Yes @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | P Yes @20 7:R20;R20;F20;C20;F20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | N No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkN Yes @21 147:{R1;R1;F1;C1;F1;P1;Q1}x21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Ff No @21 147:{R1;R1;F1;C1;F1;P1;Q1}x21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Fn No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Fp No @21 145:R20;R20;F20;C20;F20;P20;Q20;R19;R19;F19;C19;F19;P19;Q19;R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R21;R21;F21;C21;F21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | P Yes @20 7:R20;R20;F20;C20;F20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | N No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | P Yes @9 7:R9;R9;F9;C9;F9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | N Yes @11 7:R11;R11;F11;C11;F11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | P Yes @9 7:R9;R9;F9;C9;F9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | N Yes @11 7:R11;R11;F11;C11;F11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 70:{R1;R1;F1;C1;F1;P1;Q1}x10 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_21Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | L Yes @21 0: | P Yes @20 7:R20;R20;F20;C20;F20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_None()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 45:R20;{R21;F21}x19;R39;F39;C39;F39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_Last()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | L Yes @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | P Yes @38 7:R38;R38;F38;C38;F38;P38;Q38');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | N No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkN Yes @39 273:{R1;R1;F1;C1;F1;P1;Q1}x39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Ff No @39 273:{R1;R1;F1;C1;F1;P1;Q1}x39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Fn No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Fp No @39 271:R38;R38;F38;C38;F38;P38;Q38;R37;R37;F37;C37;F37;P37;Q37;R36;R36;F36;C36;F36;P36;Q36;R35;R35;F35;C35;F35;P35;Q35;R34;R34;F34;C34;F34;P34;Q34;R33;R33;F33;C33;F33;P33;Q33;R32;R32;F32;C32;F32;P32;Q32;R31;R31;F31;C31;F31;P31;Q31;R30;R30;F30;C30;F30;P30;Q30;R29;R29;F29;C29;F29;P29;Q29;R28;R28;F28;C28;F28;P28;Q28;R27;R27;F27;C27;F27;P27;Q27;R26;R26;F26;C26;F26;P26;Q26;R25;R25;F25;C25;F25;P25;Q25;R24;R24;F24;C24;F24;P24;Q24;R23;R23;F23;C23;F23;P23;Q23;R22;R22;F22;C22;F22;P22;Q22;R21;R21;F21;C21;F21;P21;Q21;R20;R20;F20;C20;F20;P20;Q20;R19;R19;F19;C19;F19;P19;Q19;R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | P Yes @38 7:R38;R38;F38;C38;F38;P38;Q38');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | N No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19 | P Yes @18 7:R18;R18;F18;C18;F18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19 | N Yes @20 7:R20;R20;F20;C20;F20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19 | P Yes @18 7:R18;R18;F18;C18;F18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19 | N Yes @20 7:R20;R20;F20;C20;F20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 133:{R1;R1;F1;C1;F1;P1;Q1}x19 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_39Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | L Yes @39 0: | P Yes @38 7:R38;R38;F38;C38;F38;P38;Q38');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_None()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 47:R20;{R21;F21}x20;R40;F40;C40;F40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_Last()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | L Yes @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | P Yes @39 7:R39;R39;F39;C39;F39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | N No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkN Yes @40 280:{R1;R1;F1;C1;F1;P1;Q1}x40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Ff No @40 280:{R1;R1;F1;C1;F1;P1;Q1}x40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Fn No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Fp No @40 278:R39;R39;F39;C39;F39;P39;Q39;R38;R38;F38;C38;F38;P38;Q38;R37;R37;F37;C37;F37;P37;Q37;R36;R36;F36;C36;F36;P36;Q36;R35;R35;F35;C35;F35;P35;Q35;R34;R34;F34;C34;F34;P34;Q34;R33;R33;F33;C33;F33;P33;Q33;R32;R32;F32;C32;F32;P32;Q32;R31;R31;F31;C31;F31;P31;Q31;R30;R30;F30;C30;F30;P30;Q30;R29;R29;F29;C29;F29;P29;Q29;R28;R28;F28;C28;F28;P28;Q28;R27;R27;F27;C27;F27;P27;Q27;R26;R26;F26;C26;F26;P26;Q26;R25;R25;F25;C25;F25;P25;Q25;R24;R24;F24;C24;F24;P24;Q24;R23;R23;F23;C23;F23;P23;Q23;R22;R22;F22;C22;F22;P22;Q22;R21;R21;F21;C21;F21;P21;Q21;R20;R20;F20;C20;F20;P20;Q20;R19;R19;F19;C19;F19;P19;Q19;R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | P Yes @39 7:R39;R39;F39;C39;F39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | N No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | N Yes @21 7:R21;R21;F21;C21;F21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | N Yes @21 7:R21;R21;F21;C21;F21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_40Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | L Yes @40 0: | P Yes @39 7:R39;R39;F39;C39;F39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | P Yes @40 7:R40;R40;F40;C40;F40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | N No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkN Yes @41 287:{R1;R1;F1;C1;F1;P1;Q1}x41');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Ff No @41 287:{R1;R1;F1;C1;F1;P1;Q1}x41');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fn No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fp No @41 285:R40;R40;F40;C40;F40;P40;Q40;R39;R39;F39;C39;F39;P39;Q39;R38;R38;F38;C38;F38;P38;Q38;R37;R37;F37;C37;F37;P37;Q37;R36;R36;F36;C36;F36;P36;Q36;R35;R35;F35;C35;F35;P35;Q35;R34;R34;F34;C34;F34;P34;Q34;R33;R33;F33;C33;F33;P33;Q33;R32;R32;F32;C32;F32;P32;Q32;R31;R31;F31;C31;F31;P31;Q31;R30;R30;F30;C30;F30;P30;Q30;R29;R29;F29;C29;F29;P29;Q29;R28;R28;F28;C28;F28;P28;Q28;R27;R27;F27;C27;F27;P27;Q27;R26;R26;F26;C26;F26;P26;Q26;R25;R25;F25;C25;F25;P25;Q25;R24;R24;F24;C24;F24;P24;Q24;R23;R23;F23;C23;F23;P23;Q23;R22;R22;F22;C22;F22;P22;Q22;R21;R21;F21;C21;F21;P21;Q21;R20;R20;F20;C20;F20;P20;Q20;R19;R19;F19;C19;F19;P19;Q19;R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | P Yes @40 7:R40;R40;F40;C40;F40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | N No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | N Yes @21 7:R21;R21;F21;C21;F21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | P Yes @19 7:R19;R19;F19;C19;F19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | N Yes @21 7:R21;R21;F21;C21;F21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 140:{R1;R1;F1;C1;F1;P1;Q1}x20 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_41Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | L Yes @41 0: | P Yes @40 7:R40;R40;F40;C40;F40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_None()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 89:R20;{R21;F21}x41;R61;F61;C61;F61;P61;Q61');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_Last()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | L Yes @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | P Yes @60 7:R60;R60;F60;C60;F60;P60;Q60');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | N No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Gk1 Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GkMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GkLast()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkN Yes @61 427:{R1;R1;F1;C1;F1;P1;Q1}x61');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GrMid()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Ff No @61 427:{R1;R1;F1;C1;F1;P1;Q1}x61');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Fn No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Fp No @61 425:R60;R60;F60;C60;F60;P60;Q60;R59;R59;F59;C59;F59;P59;Q59;R58;R58;F58;C58;F58;P58;Q58;R57;R57;F57;C57;F57;P57;Q57;R56;R56;F56;C56;F56;P56;Q56;R55;R55;F55;C55;F55;P55;Q55;R54;R54;F54;C54;F54;P54;Q54;R53;R53;F53;C53;F53;P53;Q53;R52;R52;F52;C52;F52;P52;Q52;R51;R51;F51;C51;F51;P51;Q51;R50;R50;F50;C50;F50;P50;Q50;R49;R49;F49;C49;F49;P49;Q49;R48;R48;F48;C48;F48;P48;Q48;R47;R47;F47;C47;F47;P47;Q47;R46;R46;F46;C46;F46;P46;Q46;R45;R45;F45;C45;F45;P45;Q45;R44;R44;F44;C44;F44;P44;Q44;R43;R43;F43;C43;F43;P43;Q43;R42;R42;F42;C42;F42;P42;Q42;R41;R41;F41;C41;F41;P41;Q41;R40;R40;F40;C40;F40;P40;Q40;R39;R39;F39;C39;F39;P39;Q39;R38;R38;F38;C38;F38;P38;Q38;R37;R37;F37;C37;F37;P37;Q37;R36;R36;F36;C36;F36;P36;Q36;R35;R35;F35;C35;F35;P35;Q35;R34;R34;F34;C34;F34;P34;Q34;R33;R33;F33;C33;F33;P33;Q33;R32;R32;F32;C32;F32;P32;Q32;R31;R31;F31;C31;F31;P31;Q31;R30;R30;F30;C30;F30;P30;Q30;R29;R29;F29;C29;F29;P29;Q29;R28;R28;F28;C28;F28;P28;Q28;R27;R27;F27;C27;F27;P27;Q27;R26;R26;F26;C26;F26;P26;Q26;R25;R25;F25;C25;F25;P25;Q25;R24;R24;F24;C24;F24;P24;Q24;R23;R23;F23;C23;F23;P23;Q23;R22;R22;F22;C22;F22;P22;Q22;R21;R21;F21;C21;F21;P21;Q21;R20;R20;F20;C20;F20;P20;Q20;R19;R19;F19;C19;F19;P19;Q19;R18;R18;F18;C18;F18;P18;Q18;R17;R17;F17;C17;F17;P17;Q17;R16;R16;F16;C16;F16;P16;Q16;R15;R15;F15;C15;F15;P15;Q15;R14;R14;F14;C14;F14;P14;Q14;R13;R13;F13;C13;F13;P13;Q13;R12;R12;F12;C12;F12;P12;Q12;R11;R11;F11;C11;F11;P11;Q11;R10;R10;F10;C10;F10;P10;Q10;R9;R9;F9;C9;F9;P9;Q9;R8;R8;F8;C8;F8;P8;Q8;R7;R7;F7;C7;F7;P7;Q7;R6;R6;F6;C6;F6;P6;Q6;R5;R5;F5;C5;F5;P5;Q5;R4;R4;F4;C4;F4;P4;Q4;R3;R3;F3;C3;F3;P3;Q3;R2;R2;F2;C2;F2;P2;Q2;R1;R1;F1;C1;F1;P1;Q1;R61;R61;F61;C61;F61');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | P Yes @60 7:R60;R60;F60;C60;F60;P60;Q60');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_E_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | N No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_E_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30 | P Yes @29 7:R29;R29;F29;C29;F29;P29;Q29');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30 | N Yes @31 7:R31;R31;F31;C31;F31;P31;Q31');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30 | P Yes @29 7:R29;R29;F29;C29;F29;P29;Q29');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30 | N Yes @31 7:R31;R31;F31;C31;F31;P31;Q31');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 210:{R1;R1;F1;C1;F1;P1;Q1}x30 | F Yes @1 7:R1;R1;F1;C1;F1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure PartFn_61Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_PartFn(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | L Yes @61 0: | P Yes @60 7:R60;R60;F60;C60;F60;P60;Q60');
        Observer.Verify();
    end;

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LAL Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        Rows := Count;
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure Ops_PartFn(var P: TestPage "LAL Part Fn"; Chain: Text) Cell: Text
    var
        Row: Record "LAL Row";
        Op: Text;
        Answer: Text;
        Entries: Text;
        Index: Integer;
        Middle: Integer;
    begin
        Middle := Rows div 2;
        foreach Op in Chain.Split(',') do begin
            Index += 1;
            case Op of
                'L': Answer := Format(P.Last());
                'P': Answer := Format(P.Previous());
                'N': Answer := Format(P.Next());
                'F': Answer := Format(P.First());
                'E': Answer := Format(P.Editable());
                'Gk1': Answer := Format(P.GoToKey(1));
                'GkM': Answer := Format(P.GoToKey(Middle));
                'GkN': Answer := Format(P.GoToKey(Rows));
                'GrM':
                    begin
                        Row.Get(Middle);
                        Answer := Format(P.GoToRecord(Row));
                    end;
                'Ff': Answer := Format(P.FindFirstField(P.Id, Format(Middle)));
                'Fn': Answer := Format(P.FindNextField(P.Id, Format(Middle)));
                'Fp': Answer := Format(P.FindPreviousField(P.Id, Format(Middle)));
            end;
            Entries := Log.Take();
            if Index > 1 then
                Cell += ' | ';
            Cell += Op + ' ' + Answer + ' @' + P.Id.Value();
            // The log of the first Last() is asserted in the cell with no further step only.
            if (Index > 1) or (Chain = 'L') then
                Cell += ' ' + Shape.Shrink(Entries);
        end;
    end;
}
