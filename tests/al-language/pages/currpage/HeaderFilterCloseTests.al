// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterCloseObjects.al
// Probe (al-runner issue 6924): a TestPage sets a header control of a List. Its OnValidate sets a filter in filter group 2 and calls
//   CurrPage.Update(false), so the page stands on the blank new line. Then Next(), First(), an action or a second SetValue, and Close().
//   Which row triggers does each step run, and which does Close() run?
// Cells: the test name is Page_Target_Steps_Close. Every test opens with OpenEdit on a view without rows.
//   Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord), Curr (OnAfterGetCurrRecord only),
//   Rec (OnAfterGetRecord only).
//   Target: the rows in the view that the header control sets: NoRow, ThreeRows. ThreeRowsThenOneRow sets the control twice.
//   Steps: none, Next, First, Next_First, Nothing (an empty action), AddUpd (an action that inserts two rows of the view and calls
//   CurrPage.Update(false)), Nothing_First.
// Observed: open, s1, s2 and s3 give the row the page shows (its No. and Batch) and the triggers since the previous step; s2m and s3m
//   give the answer of Next() or First(); close gives the triggers of Close().
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord, V / v = start / end of the control's
//   OnValidate, A:<no> / a:<no> = start / end of the action with the No. of Rec.
// Results:
//   Close() on the untouched new line runs no row trigger on any of the four pages, also after Next() (answers No), after an action and
//   after the control was set a second time.
//   First() from that new line, on a view with three rows, goes to the first of them. On pages RecNew and Rec it runs no trigger, and
//   Close() then runs OnAfterGetRecord for that row. On pages Both and Curr, First() itself runs the triggers and Close() runs none.
//   First() on the new line of a view without rows answers No, and Close() runs no trigger.
// Not measured: OpenView, a start from a row, OK and Cancel, rows that sort first, other page types.
// BC versions: 28.5 (27.5 and 29.0: by the CI run of the pull request)

codeunit 80005 "HFC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFC Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(StartBatch: Integer)
    var
        Row: Record "HFC Row";
    begin
        Row.DeleteAll();
        AddRow('A1', 1);
        AddRow('B1', 3);
        AddRow('B2', 3);
        AddRow('B3', 3);
        AddRow('C1', 9);
        AddRow('C2', 9);
        AddRow('C3', 9);
        Log.Start(StartBatch);
    end;

    local procedure AddRow(No: Code[20]; Batch: Integer)
    var
        Row: Record "HFC Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Batch := Batch;
        Row.Insert();
    end;

    [Test]
    procedure RecNew_ThreeRows_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_Next_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.Next(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2m', 'false');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_First_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.First(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2m', 'true');
        Observer.Expect('s2', 'B1/3:');
        Observer.Expect('close', 'R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_Nothing_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRows_AddUpd_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;W:3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_AddUpd_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/5:V;v;W:5;W:5;');
        Observer.Expect('s2', '/5:A:;a:;R:Z1;R:Z2;R:Z1;W:5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_ThreeRowsThenOneRow_Close()
    var
        P: TestPage "HFC List RecNew";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('s2', '/1:V;v;R:A1;W:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_Next_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.Next(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2m', 'false');
        Observer.Expect('s2', '/3:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_First_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.First(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2m', 'true');
        Observer.Expect('s2', 'B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_Nothing_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRows_AddUpd_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_AddUpd_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('s2', '/5:A:;a:;R:Z1;R:Z2;R:Z1;R:Z1;C:Z1;W:5;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ThreeRowsThenOneRow_Close()
    var
        P: TestPage "HFC List Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('s1', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('s2', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_ThreeRows_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:B1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_ThreeRows_Next_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.Next(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:B1;C:;');
        Observer.Expect('s2m', 'false');
        Observer.Expect('s2', '/0:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_ThreeRows_First_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.First(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:B1;C:;');
        Observer.Expect('s2m', 'true');
        Observer.Expect('s2', 'B1/3:C:B1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_ThreeRows_Nothing_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:B1;C:;');
        Observer.Expect('s2', '/0:A:;a:;C:B1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_ThreeRows_AddUpd_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:B1;C:;');
        Observer.Expect('s2', '/0:A:;a:;C:B1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_AddUpd_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:;C:;');
        Observer.Expect('s2', '/0:A:;a:;C:Z1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_ThreeRowsThenOneRow_Close()
    var
        P: TestPage "HFC List Curr";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('s1', '/0:V;v;C:B1;C:;');
        Observer.Expect('s2', '/0:V;v;C:A1;C:;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRows_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRows_Next_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.Next(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('s2m', 'false');
        Observer.Expect('s2', '/0:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRows_First_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.First(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('s2m', 'true');
        Observer.Expect('s2', 'B1/3:');
        Observer.Expect('close', 'R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRows_Nothing_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('s2', '/0:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRows_AddUpd_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('s2', '/0:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_NoRow_AddUpd_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;');
        Observer.Expect('s2', '/0:A:;a:;R:Z1;R:Z2;R:Z1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRowsThenOneRow_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('s2', '/0:V;v;R:A1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_ThreeRows_Next_First_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s2m', Format(P.Next(), 0, 9));
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s3m', Format(P.First(), 0, 9));
        Observer.Observe('s3', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('s2m', 'false');
        Observer.Expect('s2', '/0:');
        Observer.Expect('s3m', 'true');
        Observer.Expect('s3', 'B1/3:');
        Observer.Expect('close', 'R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_NoRow_Nothing_First_Close()
    var
        P: TestPage "HFC List Rec";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('s1', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('s2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Observer.Observe('s3m', Format(P.First(), 0, 9));
        Observer.Observe('s3', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('s1', '/0:V;v;');
        Observer.Expect('s2', '/0:A:;a:;');
        Observer.Expect('s3m', 'false');
        Observer.Expect('s3', '/0:');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

}
