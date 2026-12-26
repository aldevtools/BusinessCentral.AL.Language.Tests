// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope (Cloud). TestPage.
// local object: the step after TestPage.Last() on page "LAL Part Pl" and the row count of the list decide the answer, the current row and the calls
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

codeunit 53662 "LAL Steps Part"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";
        Rows: Integer;

    [Test]
    procedure Part_19Rows_View_None()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_Last()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | L Yes @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | P Yes @18 5:R18;R18;C18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | N No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 45:{R1;R1;C1;P1;Q1}x9');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkN Yes @19 95:{R1;R1;C1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 45:{R1;R1;C1;P1;Q1}x9');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Ff No @19 95:{R1;R1;C1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Fn No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Fp No @19 93:R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | P Yes @18 5:R18;R18;C18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | N No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 45:{R1;R1;C1;P1;Q1}x9 | P Yes @8 5:R8;R8;C8;P8;Q8');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 45:{R1;R1;C1;P1;Q1}x9 | N Yes @10 5:R10;R10;C10;P10;Q10');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 45:{R1;R1;C1;P1;Q1}x9 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 45:{R1;R1;C1;P1;Q1}x9 | P Yes @8 5:R8;R8;C8;P8;Q8');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 45:{R1;R1;C1;P1;Q1}x9 | N Yes @10 5:R10;R10;C10;P10;Q10');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 45:{R1;R1;C1;P1;Q1}x9 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_19Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | L Yes @19 0: | P Yes @18 5:R18;R18;C18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_None()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 5:R20;R20;C20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_Last()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | N No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkN Yes @20 100:{R1;R1;C1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Ff No @20 100:{R1;R1;C1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fn No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fp No @20 98:R19;R19;C19;P19;Q19;R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | N No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | P Yes @9 5:R9;R9;C9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | N Yes @11 5:R11;R11;C11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | P Yes @9 5:R9;R9;C9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | N Yes @11 5:R11;R11;C11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_20Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 0: | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_None()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 6:R20;R21;R21;C21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_Last()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | L Yes @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | P Yes @20 5:R20;R20;C20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | N No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkN Yes @21 105:{R1;R1;C1;P1;Q1}x21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Ff No @21 105:{R1;R1;C1;P1;Q1}x21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Fn No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Fp No @21 103:R20;R20;C20;P20;Q20;R19;R19;C19;P19;Q19;R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | P Yes @20 5:R20;R20;C20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | N No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | P Yes @9 5:R9;R9;C9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | N Yes @11 5:R11;R11;C11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | P Yes @9 5:R9;R9;C9;P9;Q9');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | N Yes @11 5:R11;R11;C11;P11;Q11');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 50:{R1;R1;C1;P1;Q1}x10 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_21Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | L Yes @21 0: | P Yes @20 5:R20;R20;C20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_None()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 24:{R20}x20;R39;C39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_Last()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | L Yes @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | P Yes @38 5:R38;R38;C38;P38;Q38');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | N No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 95:{R1;R1;C1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkN Yes @39 195:{R1;R1;C1;P1;Q1}x39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 95:{R1;R1;C1;P1;Q1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Ff No @39 195:{R1;R1;C1;P1;Q1}x39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Fn No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Fp No @39 193:R38;R38;C38;P38;Q38;R37;R37;C37;P37;Q37;R36;R36;C36;P36;Q36;R35;R35;C35;P35;Q35;R34;R34;C34;P34;Q34;R33;R33;C33;P33;Q33;R32;R32;C32;P32;Q32;R31;R31;C31;P31;Q31;R30;R30;C30;P30;Q30;R29;R29;C29;P29;Q29;R28;R28;C28;P28;Q28;R27;R27;C27;P27;Q27;R26;R26;C26;P26;Q26;R25;R25;C25;P25;Q25;R24;R24;C24;P24;Q24;R23;R23;C23;P23;Q23;R22;R22;C22;P22;Q22;R21;R21;C21;P21;Q21;R20;R20;C20;P20;Q20;R19;R19;C19;P19;Q19;R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | P Yes @38 5:R38;R38;C38;P38;Q38');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | N No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 95:{R1;R1;C1;P1;Q1}x19 | P Yes @18 5:R18;R18;C18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 95:{R1;R1;C1;P1;Q1}x19 | N Yes @20 5:R20;R20;C20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 95:{R1;R1;C1;P1;Q1}x19 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 95:{R1;R1;C1;P1;Q1}x19 | P Yes @18 5:R18;R18;C18;P18;Q18');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 95:{R1;R1;C1;P1;Q1}x19 | N Yes @20 5:R20;R20;C20;P20;Q20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 95:{R1;R1;C1;P1;Q1}x19 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_39Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | L Yes @39 0: | P Yes @38 5:R38;R38;C38;P38;Q38');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_None()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 25:{R20}x21;R40;C40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_Last()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | L Yes @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | P Yes @39 5:R39;R39;C39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | N No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkN Yes @40 200:{R1;R1;C1;P1;Q1}x40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Ff No @40 200:{R1;R1;C1;P1;Q1}x40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Fn No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Fp No @40 198:R39;R39;C39;P39;Q39;R38;R38;C38;P38;Q38;R37;R37;C37;P37;Q37;R36;R36;C36;P36;Q36;R35;R35;C35;P35;Q35;R34;R34;C34;P34;Q34;R33;R33;C33;P33;Q33;R32;R32;C32;P32;Q32;R31;R31;C31;P31;Q31;R30;R30;C30;P30;Q30;R29;R29;C29;P29;Q29;R28;R28;C28;P28;Q28;R27;R27;C27;P27;Q27;R26;R26;C26;P26;Q26;R25;R25;C25;P25;Q25;R24;R24;C24;P24;Q24;R23;R23;C23;P23;Q23;R22;R22;C22;P22;Q22;R21;R21;C21;P21;Q21;R20;R20;C20;P20;Q20;R19;R19;C19;P19;Q19;R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | P Yes @39 5:R39;R39;C39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | N No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | N Yes @21 5:R21;R21;C21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | N Yes @21 5:R21;R21;C21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_40Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | L Yes @40 0: | P Yes @39 5:R39;R39;C39;P39;Q39');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | P Yes @40 5:R40;R40;C40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | N No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkN Yes @41 205:{R1;R1;C1;P1;Q1}x41');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Ff No @41 205:{R1;R1;C1;P1;Q1}x41');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fn No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fp No @41 203:R40;R40;C40;P40;Q40;R39;R39;C39;P39;Q39;R38;R38;C38;P38;Q38;R37;R37;C37;P37;Q37;R36;R36;C36;P36;Q36;R35;R35;C35;P35;Q35;R34;R34;C34;P34;Q34;R33;R33;C33;P33;Q33;R32;R32;C32;P32;Q32;R31;R31;C31;P31;Q31;R30;R30;C30;P30;Q30;R29;R29;C29;P29;Q29;R28;R28;C28;P28;Q28;R27;R27;C27;P27;Q27;R26;R26;C26;P26;Q26;R25;R25;C25;P25;Q25;R24;R24;C24;P24;Q24;R23;R23;C23;P23;Q23;R22;R22;C22;P22;Q22;R21;R21;C21;P21;Q21;R20;R20;C20;P20;Q20;R19;R19;C19;P19;Q19;R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | P Yes @40 5:R40;R40;C40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | N No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | N Yes @21 5:R21;R21;C21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | P Yes @19 5:R19;R19;C19;P19;Q19');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | N Yes @21 5:R21;R21;C21;P21;Q21');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 100:{R1;R1;C1;P1;Q1}x20 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_41Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | L Yes @41 0: | P Yes @40 5:R40;R40;C40;P40;Q40');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_None()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 46:{R20}x42;R61;C61;P61;Q61');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_Last()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | L Yes @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | P Yes @60 5:R60;R60;C60;P60;Q60');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | N No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GkFirst()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Gk1 Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GkMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 150:{R1;R1;C1;P1;Q1}x30');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GkLast()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkN Yes @61 305:{R1;R1;C1;P1;Q1}x61');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GrMid()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 150:{R1;R1;C1;P1;Q1}x30');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Ff No @61 305:{R1;R1;C1;P1;Q1}x61');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Fn No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Fp No @61 303:R60;R60;C60;P60;Q60;R59;R59;C59;P59;Q59;R58;R58;C58;P58;Q58;R57;R57;C57;P57;Q57;R56;R56;C56;P56;Q56;R55;R55;C55;P55;Q55;R54;R54;C54;P54;Q54;R53;R53;C53;P53;Q53;R52;R52;C52;P52;Q52;R51;R51;C51;P51;Q51;R50;R50;C50;P50;Q50;R49;R49;C49;P49;Q49;R48;R48;C48;P48;Q48;R47;R47;C47;P47;Q47;R46;R46;C46;P46;Q46;R45;R45;C45;P45;Q45;R44;R44;C44;P44;Q44;R43;R43;C43;P43;Q43;R42;R42;C42;P42;Q42;R41;R41;C41;P41;Q41;R40;R40;C40;P40;Q40;R39;R39;C39;P39;Q39;R38;R38;C38;P38;Q38;R37;R37;C37;P37;Q37;R36;R36;C36;P36;Q36;R35;R35;C35;P35;Q35;R34;R34;C34;P34;Q34;R33;R33;C33;P33;Q33;R32;R32;C32;P32;Q32;R31;R31;C31;P31;Q31;R30;R30;C30;P30;Q30;R29;R29;C29;P29;Q29;R28;R28;C28;P28;Q28;R27;R27;C27;P27;Q27;R26;R26;C26;P26;Q26;R25;R25;C25;P25;Q25;R24;R24;C24;P24;Q24;R23;R23;C23;P23;Q23;R22;R22;C22;P22;Q22;R21;R21;C21;P21;Q21;R20;R20;C20;P20;Q20;R19;R19;C19;P19;Q19;R18;R18;C18;P18;Q18;R17;R17;C17;P17;Q17;R16;R16;C16;P16;Q16;R15;R15;C15;P15;Q15;R14;R14;C14;P14;Q14;R13;R13;C13;P13;Q13;R12;R12;C12;P12;Q12;R11;R11;C11;P11;Q11;R10;R10;C10;P10;Q10;R9;R9;C9;P9;Q9;R8;R8;C8;P8;Q8;R7;R7;C7;P7;Q7;R6;R6;C6;P6;Q6;R5;R5;C5;P5;Q5;R4;R4;C4;P4;Q4;R3;R3;C3;P3;Q3;R2;R2;C2;P2;Q2;R1;R1;C1;P1;Q1;R61;R61;C61');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_E_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | P Yes @60 5:R60;R60;C60;P60;Q60');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_E_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | N No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_E_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 150:{R1;R1;C1;P1;Q1}x30 | P Yes @29 5:R29;R29;C29;P29;Q29');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 150:{R1;R1;C1;P1;Q1}x30 | N Yes @31 5:R31;R31;C31;P31;Q31');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GkMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 150:{R1;R1;C1;P1;Q1}x30 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 150:{R1;R1;C1;P1;Q1}x30 | P Yes @29 5:R29;R29;C29;P29;Q29');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 150:{R1;R1;C1;P1;Q1}x30 | N Yes @31 5:R31;R31;C31;P31;Q31');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_GrMid_First()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 150:{R1;R1;C1;P1;Q1}x30 | F Yes @1 5:R1;R1;C1;P1;Q1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_61Rows_View_Last_Prev()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Part(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | L Yes @61 0: | P Yes @60 5:R60;R60;C60;P60;Q60');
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

    local procedure Ops_Part(var P: TestPage "LAL Part Pl"; Chain: Text) Cell: Text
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
