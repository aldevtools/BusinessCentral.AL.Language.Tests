// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope (Cloud). TestPage.
// local object: the step after TestPage.Last() on page "LAL Find Fn" and the row count of the list decide the answer, the current row and the calls
// Fixtures used: Probe Observer (codeunit 69160); own objects of the LAL after-last matrix file (table 53687, log codeunit 53641, list pages);
//   log codeunit 53670 of this group of files
// Probe (al-runtime-rs issue 6924): neighbor of the LAL steps-after-last and after-last matrix files of this folder, which hold the cells left out here.
//   Each test opens the page (OpenView, 19, 20, 21, 39, 40, 41 and 61 rows), calls Last() and then the steps in its name: Last, Prev, Next, First, E (Editable()), GoToKey to the
//   first, middle (row count div 2) or last row, GoToRecord to the middle row, FindFirstField, FindNextField and FindPreviousField of Id = middle.
//   The observation 'cell' is, per call: the call, its answer, the current row (@) and the log of the calls the page made
//   (R OnAfterGetRecord, C OnAfterGetCurrRecord, F column function, P and Q part triggers, F(..) and N(..) find triggers), with the entry count in front.
//   A block that repeats with every row number one higher is written once as {block}xTIMES. The log of the first Last() is kept only in the None tests.
// BC versions: 27, 28, 29

codeunit 53665 "LAL Steps FindFn"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";
        Rows: Integer;

    [Test]
    procedure FindFn_19Rows_View_None()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_Last()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_19Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(19);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_None()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_Last()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_20Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(20);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_None()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_Last()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_21Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(21);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_None()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_Last()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_39Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(39);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_None()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_Last()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_40Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(40);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_41Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_None()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_Last()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GkFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Gk1'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GkMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GkLast()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkN'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GrMid()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_FindFirst()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Ff'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_FindNext()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fn'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_FindPrev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,Fp'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_E_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_E_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_E_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,E,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GkMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GkMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GkMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GkM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GrMid_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,P'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GrMid_Next()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,N'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_GrMid_First()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,GrM,F'));
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindFn_61Rows_View_Last_Prev()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(61);
        P.OpenView();
        Log.Take();
        Observer.Observe('cell', Ops_FindFn(P, 'L,L,P'));
        P.Close();
        Observer.Finish();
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

    local procedure Ops_FindFn(var P: TestPage "LAL Find Fn"; Chain: Text) Cell: Text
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
