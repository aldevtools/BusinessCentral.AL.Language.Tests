// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope (Cloud). TestPage.
// local object: the step after TestPage.Last() on page "LAL Base Pl" and the row count of the list decide the answer, the current row and the calls
// Fixtures used: Probe Observer (codeunit 69160); own objects of the LAL after-last matrix file (table 53687, log codeunit 53641, list pages);
//   log codeunit 53670 of this group of files
// Probe (al-runtime-rs issue 6924). Each test opens the page (OpenView, 19, 20, 21, 39, 40, 41 and 61 rows), calls Last() and then the steps in its name:
//   None (no further step), Last, Prev, Next, First, E (Editable()), GkFirst, GkMid and GkLast (GoToKey to row 1, row N div 2, row N), GrMid
//   (GoToRecord to row N div 2), FindFirstMiss, FindNextMiss and FindPrevMiss (FindFirstField, FindNextField and FindPreviousField of Id with the
//   text of N div 2; a text matches no row of the Integer field, so these measure a search without a match).
//   The observation 'cell' is, per call: the call, its answer, the current row (@) and the log of the calls the page made
//   (R OnAfterGetRecord, C OnAfterGetCurrRecord, F column function, P and Q part triggers, F(..) and N(..) find triggers), with the entry count in front.
//   A block that repeats with every row number one higher is written once as {block}xTIMES. The log of the first Last() is kept only in the None tests.
// What the cells of the LastOnLongListSteps* files pin, BC 28.5. N = rows in the list.
// U(k), "a step onto row k" = R;R;F;C;F;P;Q for row k, on a find page with R;F(=) in place of the first R. F only with a column function,
//   P and Q only with a part. B = the blank line of an editable list with a column function: F;C;F on the empty record.
//   | Call after Last()                  | Calls the page makes                                                     | Answer, current row |
//   | Last()                             | nothing; editable list: B;B;U(N)                                         | Yes, N              |
//   | Previous()                         | U(N-1)                                                                   | Yes, N-1            |
//   | Next()                             | nothing; editable list: B                                                | No, N; editable Yes |
//   | First()                            | U(1)                                                                     | Yes, 1              |
//   | GoToKey(k), GoToRecord(row k)      | U(1), U(2) .. U(k)                                                       | Yes, k              |
//   | FindFirstField, no match           | U(1) .. U(N), editable list B, then one step back onto row N             | No, N               |
//   | FindNextField, no match, on row N  | nothing; editable list: B, then one step back onto row N                 | No, N               |
//   | FindPreviousField, no match        | U(N-1) .. U(1), then one step back onto row N                            | No, N               |
//   | Editable()                         | nothing, and the next call does the same as without it                   |                     |
//   A step after GoToKey or GoToRecord to the middle row does what the table says for a step from that row.
//   The first Last() itself (the None tests) depends on N and on the page; read its Expect lines.
// Cells asserted elsewhere and not repeated here: see LastOnLongListStepsAfterLast.al and LastOnLongListAfterLastMatrix.al in this folder.
// Not measured: more than 61 rows, a search that finds a row, a page without OnAfterGetCurrRecord or without row triggers, a second key, sorting,
//   filters, OnNewRecord, steps after a table write, an editable list with a part, routes other than OpenView and OpenEdit.
// Result: measured on BC 28.5; 27.5 and 29.0 are measured by the CI run of these files.
// CLAIM: After Last() on a list, a further step reads only what the step itself needs: a second Last() and Next() read no row of a read-only list, Previous() and First() read their destination row, GoToKey, GoToRecord and a search without a match walk row by row.
// BC versions: 27, 28, 29

codeunit 53660 "LAL Steps Plain"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";
        Rows: Integer;

    [Test]
    procedure Plain_19Rows_View_None()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_Last()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | L Yes @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | P Yes @18 3:R18;R18;C18');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | N No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GkFirst()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Gk1 Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GkMid()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 27:{R1;R1;C1}x9');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GkLast()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkN Yes @19 57:{R1;R1;C1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GrMid()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 27:{R1;R1;C1}x9');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Ff No @19 57:{R1;R1;C1}x19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Fn No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | Fp No @19 57:R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | P Yes @18 3:R18;R18;C18');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | N No @19 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | E No @19 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 27:{R1;R1;C1}x9 | P Yes @8 3:R8;R8;C8');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 27:{R1;R1;C1}x9 | N Yes @10 3:R10;R10;C10');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GkM Yes @9 27:{R1;R1;C1}x9 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 27:{R1;R1;C1}x9 | P Yes @8 3:R8;R8;C8');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 27:{R1;R1;C1}x9 | N Yes @10 3:R10;R10;C10');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | GrM Yes @9 27:{R1;R1;C1}x9 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @19 | L Yes @19 0: | P Yes @18 3:R18;R18;C18');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | N No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GkFirst()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Gk1 Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GkMid()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GkLast()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkN Yes @20 60:{R1;R1;C1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GrMid()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Ff No @20 60:{R1;R1;C1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fn No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fp No @20 60:R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | N No @20 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E No @20 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10 | P Yes @9 3:R9;R9;C9');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10 | N Yes @11 3:R11;R11;C11');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10 | P Yes @9 3:R9;R9;C9');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10 | N Yes @11 3:R11;R11;C11');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 0: | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | P Yes @20 3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | N No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Ff No @21 63:{R1;R1;C1}x21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Fn No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | Fp No @21 63:R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | P Yes @20 3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | N No @21 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | E No @21 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 30:{R1;R1;C1}x10 | N Yes @11 3:R11;R11;C11');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GkM Yes @10 30:{R1;R1;C1}x10 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 30:{R1;R1;C1}x10 | N Yes @11 3:R11;R11;C11');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | GrM Yes @10 30:{R1;R1;C1}x10 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @21 | L Yes @21 0: | P Yes @20 3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | P Yes @38 3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | N No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Ff No @39 117:{R1;R1;C1}x39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Fn No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | Fp No @39 117:R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | P Yes @38 3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | N No @39 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | E No @39 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 57:{R1;R1;C1}x19 | N Yes @20 3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GkM Yes @19 57:{R1;R1;C1}x19 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 57:{R1;R1;C1}x19 | N Yes @20 3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | GrM Yes @19 57:{R1;R1;C1}x19 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @39 | L Yes @39 0: | P Yes @38 3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | P Yes @39 3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | N No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Ff No @40 120:{R1;R1;C1}x40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Fn No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | Fp No @40 120:R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | P Yes @39 3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | N No @40 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | E No @40 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 60:{R1;R1;C1}x20 | N Yes @21 3:R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GkM Yes @20 60:{R1;R1;C1}x20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 60:{R1;R1;C1}x20 | N Yes @21 3:R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | GrM Yes @20 60:{R1;R1;C1}x20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @40 | L Yes @40 0: | P Yes @39 3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | P Yes @40 3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | N No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Ff No @41 123:{R1;R1;C1}x41');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fn No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fp No @41 123:R40;R40;C40;R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | P Yes @40 3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | N No @41 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E No @41 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 60:{R1;R1;C1}x20 | N Yes @21 3:R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 60:{R1;R1;C1}x20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 60:{R1;R1;C1}x20 | N Yes @21 3:R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 60:{R1;R1;C1}x20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | L Yes @41 0: | P Yes @40 3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_None()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 44:{R20}x42;R61;C61');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_Last()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | L Yes @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | P Yes @60 3:R60;R60;C60');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | N No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GkFirst()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Gk1 Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GkMid()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 90:{R1;R1;C1}x30');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GkLast()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkN Yes @61 183:{R1;R1;C1}x61');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GrMid()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 90:{R1;R1;C1}x30');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_FindFirstMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Ff No @61 183:{R1;R1;C1}x61');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_FindNextMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Fn No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_FindPrevMiss()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | Fp No @61 183:R60;R60;C60;R59;R59;C59;R58;R58;C58;R57;R57;C57;R56;R56;C56;R55;R55;C55;R54;R54;C54;R53;R53;C53;R52;R52;C52;R51;R51;C51;R50;R50;C50;R49;R49;C49;R48;R48;C48;R47;R47;C47;R46;R46;C46;R45;R45;C45;R44;R44;C44;R43;R43;C43;R42;R42;C42;R41;R41;C41;R40;R40;C40;R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R61;R61;C61');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_E_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | P Yes @60 3:R60;R60;C60');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_E_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | N No @61 0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_E_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | E No @61 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 90:{R1;R1;C1}x30 | P Yes @29 3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 90:{R1;R1;C1}x30 | N Yes @31 3:R31;R31;C31');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GkMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GkM Yes @30 90:{R1;R1;C1}x30 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 90:{R1;R1;C1}x30 | P Yes @29 3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 90:{R1;R1;C1}x30 | N Yes @31 3:R31;R31;C31');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_GrMid_First()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | GrM Yes @30 90:{R1;R1;C1}x30 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_61Rows_View_Last_Prev()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_Plain(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @61 | L Yes @61 0: | P Yes @60 3:R60;R60;C60');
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

    local procedure Ops_Plain(var P: TestPage "LAL Base Pl"; Chain: Text) Cell: Text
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
