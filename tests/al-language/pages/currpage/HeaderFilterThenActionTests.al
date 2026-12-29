// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterThenActionObjects.al
// Probe (al-runner issue 6924): a TestPage sets a header control of a List. Its OnValidate sets a filter in filter group 2 and calls
//   CurrPage.Update(false). Then an action is invoked, or the control is set a second time, without a move or a typed value in between,
//   wherever the page then stands: the new line, a row, or no row.
//   Codeunit 78862 (QV_* cells in datatypes/testpage/data-type/AiListOrderTests.al, pages in QvUpdateEmptyValidate.al next to it) has the header
//   control alone, from an empty view. datatypes/page/update/ListNoRowUpdate.al has the action after New().
// Cells: the test name is Page_Open_Start_Target_Action, plus the place of the page after the last of these steps when it is measured:
//   NewLine (the blank new line), NoRowShown (no row and no new line) or Row<No.>.
//   Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord), Curr (OnAfterGetCurrRecord only).
//   Open: Edit (OpenEdit) or View (OpenView).
//   Start: FromNewLine opens on a view without rows (with OpenView the page then shows no row), FromRow on the first of three rows that sort
//     after all target rows, FromFirstRow on one row that sorts before all target rows.
//   Target: the rows in the view that the header control sets: NoRow, OneRow, ThreeRows. ThreeRowsThenNoRow and ThreeRowsThenOneRow set the
//     control twice, with nothing in between.
//   Action: None (no action), Nothing (an empty action), Upd (CurrPage.Update(false)), Add (inserts two rows of the view through another record
//     variable; they sort last), AddUpd (Add and then CurrPage.Update(false)).
// Observed: open, set, set2 (the second SetValue) and act give the row the page shows (its No. and Batch) and the triggers
//   since the previous step; next and first give the answer of Next() and First(), the row and the triggers; stored gives the rows in
//   the table after Close and the triggers of the close.
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord, V / v = start / end of the control's
//   OnValidate, A:<no> / a:<no> = start / end of the action with the No. of Rec.
// Results (BC 27.5, 28.5 and 29.0 gave the same values):
//   OpenEdit, from the new line: the page is on a blank new line after the header control and after the action, and Next() answers No.
//   Header control, OpenEdit, from the new line to a view with rows (pages RecNew and Both): OnAfterGetRecord runs for the rows from the
//     first one on, and with three rows once more for the first one. Page Both then runs OnAfterGetRecord and OnAfterGetCurrRecord for the
//     first row. Then OnNewRecord runs once (on Both, followed by OnAfterGetCurrRecord for the new line).
//   Header control, to a view without rows, OpenEdit: the page is on the new line of that view; OnNewRecord runs twice (RecNew and Both).
//   Header control, from C1 to three rows that all sort before it: the page is on the last one, B3.
//   Header control, from A1 to three rows that all sort after it: the page is on the first one, B1. It stays there after AddUpd.
//   Header control set twice, the second time to one row: from a row the page is on A1; with OpenEdit from the new line it stays on a new line.
//   Header control set twice, the second time to no row: Next() and First() answer No.
//   Header control set twice, from C1: on page RecNew the second change starts with OnAfterGetRecord for B3; on page Both it does not.
//   RecNew with OpenEdit: Upd gives the same as Nothing, and AddUpd the same as Add.
//   OpenView, no row shown, then AddUpd: the page is on the first of the two new rows.
// Not measured: SaveValues, Update(true), filter group 0, rows that sort first, other page types.
// BC versions: 27.5, 28.5, 29.0

codeunit 80990 "HFA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFA Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(StartBatch: Integer)
    var
        Row: Record "HFA Row";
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
        Row: Record "HFA Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Batch := Batch;
        Row.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "HFA Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '=' + Format(Row.Batch) + ',';
            until Row.Next() = 0;
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure Expect(AfterOpen: Text; AfterSet: Text; ThirdStep: Text; AfterThird: Text; AfterNext: Text; AfterFirst: Text; AfterClose: Text)
    begin
        Observer.Expect('open', AfterOpen);
        Observer.Expect('set', AfterSet);
        Observer.Expect(ThirdStep, AfterThird);
        Observer.Expect('next', AfterNext);
        Observer.Expect('first', AfterFirst);
        Observer.Expect('stored', AfterClose);
    end;

    local procedure CellRecNew(Edit: Boolean; TargetBatch: Integer; SecondBatch: Integer; ActionName: Text)
    var
        P: TestPage "HFA List RecNew";
        Moved: Boolean;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(TargetBatch);
        Observer.Observe('set', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        if SecondBatch <> 0 then begin
            P.BatchCtl.SetValue(SecondBatch);
            Observer.Observe('set2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        end;
        case ActionName of
            'Nothing':
                P.Nothing.Invoke();
            'Upd':
                P.Upd.Invoke();
            'Add':
                P.Add.Invoke();
            'AddUpd':
                P.AddUpd.Invoke();
        end;
        if SecondBatch = 0 then
            Observer.Observe('act', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('next', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('first', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    local procedure CellBoth(Edit: Boolean; TargetBatch: Integer; SecondBatch: Integer; ActionName: Text)
    var
        P: TestPage "HFA List Both";
        Moved: Boolean;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(TargetBatch);
        Observer.Observe('set', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        if SecondBatch <> 0 then begin
            P.BatchCtl.SetValue(SecondBatch);
            Observer.Observe('set2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        end;
        case ActionName of
            'Nothing':
                P.Nothing.Invoke();
            'Upd':
                P.Upd.Invoke();
            'Add':
                P.Add.Invoke();
            'AddUpd':
                P.AddUpd.Invoke();
        end;
        if SecondBatch = 0 then
            Observer.Observe('act', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('next', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('first', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    local procedure CellCurr(Edit: Boolean; TargetBatch: Integer; SecondBatch: Integer; ActionName: Text)
    var
        P: TestPage "HFA List Curr";
        Moved: Boolean;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(TargetBatch);
        Observer.Observe('set', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        if SecondBatch <> 0 then begin
            P.BatchCtl.SetValue(SecondBatch);
            Observer.Observe('set2', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        end;
        case ActionName of
            'Nothing':
                P.Nothing.Invoke();
            'Upd':
                P.Upd.Invoke();
            'Add':
                P.Add.Invoke();
            'AddUpd':
                P.AddUpd.Invoke();
        end;
        if SecondBatch = 0 then
            Observer.Observe('act', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('next', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('first', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with no row: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 5, 0, 'None');
        Expect('/0:O;W:0;W:0;', '/5:V;v;W:5;W:5;', 'act', '/5:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_Nothing_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with no row, then the empty action: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 5, 0, 'Nothing');
        Expect('/0:O;W:0;W:0;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;W:5;W:5;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_Upd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with no row, then CurrPage.Update(false) in an action: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 5, 0, 'Upd');
        Expect('/0:O;W:0;W:0;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;W:5;W:5;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_Add_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with no row, then an action that inserts two rows: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 5, 0, 'Add');
        Expect('/0:O;W:0;W:0;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;R:Z1;R:Z2;R:Z1;W:5;',
            'N,:', 'Y,Z1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:R:Z1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_AddUpd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 5, 0, 'AddUpd');
        Expect('/0:O;W:0;W:0;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;R:Z1;R:Z2;R:Z1;W:5;',
            'N,:', 'Y,Z1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:R:Z1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with one row: the page is on the blank new line.
    //   The control cell of the action cells below; QV_Edit_G2_RecNew_One of codeunit 78862 has the same page place, without the triggers of the close.
    begin
        Initialize(0);
        CellRecNew(true, 1, 0, 'None');
        Expect('/0:O;W:0;W:0;', '/1:V;v;R:A1;W:1;', 'act', '/1:',
            'N,:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_Nothing_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with one row, then the empty action: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 1, 0, 'Nothing');
        Expect('/0:O;W:0;W:0;', '/1:V;v;R:A1;W:1;', 'act', '/1:R:;A:;a:;R:A1;R:A1;W:1;',
            'N,:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_Upd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with one row, then CurrPage.Update(false) in an action: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 1, 0, 'Upd');
        Expect('/0:O;W:0;W:0;', '/1:V;v;R:A1;W:1;', 'act', '/1:R:;A:;a:;R:A1;R:A1;W:1;',
            'N,:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_Add_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with one row, then an action that inserts two rows: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 1, 0, 'Add');
        Expect('/0:O;W:0;W:0;', '/1:V;v;R:A1;W:1;', 'act', '/1:R:;A:;a:;R:A1;R:A1;R:Z1;R:Z2;R:A1;W:1;',
            'N,:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_AddUpd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 1, 0, 'AddUpd');
        Expect('/0:O;W:0;W:0;', '/1:V;v;R:A1;W:1;', 'act', '/1:R:;A:;a:;R:A1;R:A1;R:Z1;R:Z2;R:A1;W:1;',
            'N,:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 0, 'None');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'act', '/3:',
            'N,:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_Nothing_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows, then the empty action: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 0, 'Nothing');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'act', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;W:3;',
            'N,:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_Upd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows, then CurrPage.Update(false) in an action: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 0, 'Upd');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'act', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;W:3;',
            'N,:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_Add_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows, then an action that inserts two rows: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 0, 'Add');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'act', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;W:3;',
            'N,:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_AddUpd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 0, 'AddUpd');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'act', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;W:3;',
            'N,:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with no row: the page is on the blank new line.
    begin
        Initialize(9);
        CellRecNew(true, 5, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/5:V;v;W:5;W:5;', 'act', '/5:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_Nothing_NewLine()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with no row, then the empty action: the page is on the blank new line.
    begin
        Initialize(9);
        CellRecNew(true, 5, 0, 'Nothing');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;W:5;W:5;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_Upd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with no row, then CurrPage.Update(false) in an action: the page is on the blank new line.
    begin
        Initialize(9);
        CellRecNew(true, 5, 0, 'Upd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;W:5;W:5;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_Add_NewLine()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with no row, then an action that inserts two rows: the page is on the blank new line.
    begin
        Initialize(9);
        CellRecNew(true, 5, 0, 'Add');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;R:Z1;R:Z2;R:Z1;W:5;',
            'N,:', 'Y,Z1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:R:Z1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_AddUpd_NewLine()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(9);
        CellRecNew(true, 5, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/5:V;v;W:5;W:5;', 'act', '/5:A:;a:;R:Z1;R:Z2;R:Z1;W:5;',
            'N,:', 'Y,Z1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:R:Z1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_None_RowA1()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with one row: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(true, 1, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:',
            'Y,:W:1;', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_Nothing_RowA1()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with one row, then the empty action: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(true, 1, 0, 'Nothing');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;',
            'Y,:W:1;', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_Upd_RowA1()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with one row, then CurrPage.Update(false) in an action: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(true, 1, 0, 'Upd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;',
            'Y,:W:1;', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_Add_RowA1()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with one row, then an action that inserts two rows: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(true, 1, 0, 'Add');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;R:Z1;R:Z2;R:A1;',
            'Y,Z1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_AddUpd_RowA1()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(true, 1, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;R:Z1;R:Z2;R:A1;',
            'Y,Z1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_None_RowB3()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows: the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(true, 3, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:',
            'Y,:W:3;', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_Nothing_RowB3()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows, then the empty action: the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(true, 3, 0, 'Nothing');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:R:B3;R:B3;A:B3;a:B3;R:B3;R:B3;R:B2;R:B1;',
            'Y,:W:3;', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_Upd_RowB3()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows, then CurrPage.Update(false) in an action: the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(true, 3, 0, 'Upd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:R:B3;R:B3;A:B3;a:B3;R:B3;R:B3;R:B2;R:B1;',
            'Y,:W:3;', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:B1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_Add_RowB3()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows, then an action that inserts two rows: the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(true, 3, 0, 'Add');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:R:B3;R:B3;A:B3;a:B3;R:B3;R:B3;R:Z1;R:Z2;R:B3;R:B2;R:B1;',
            'Y,Z1:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_AddUpd_RowB3()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(true, 3, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:R:B3;R:B3;A:B3;a:B3;R:B3;R:B3;R:Z1;R:Z2;R:B3;R:B2;R:B1;',
            'Y,Z1:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_NoRow_None_NoRowShown()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with no row: the page shows no row.
    begin
        Initialize(0);
        CellRecNew(false, 5, 0, 'None');
        Expect('/:O;', '/:V;v;', 'act', '/:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_NoRow_AddUpd_RowZ1()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row Z1.
    begin
        Initialize(0);
        CellRecNew(false, 5, 0, 'AddUpd');
        Expect('/:O;', '/:V;v;', 'act', 'Z1/5:A:;a:;R:Z1;R:Z2;R:Z1;',
            'Y,Z2:', 'Y,Z1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_OneRow_None_RowA1()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with one row: the page is on row A1.
    begin
        Initialize(0);
        CellRecNew(false, 1, 0, 'None');
        Expect('/:O;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:',
            'N,A1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_OneRow_AddUpd_RowA1()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row A1.
    begin
        Initialize(0);
        CellRecNew(false, 1, 0, 'AddUpd');
        Expect('/:O;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;R:Z1;R:Z2;R:A1;',
            'Y,Z1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_ThreeRows_None_RowB1()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with three rows: the page is on row B1.
    begin
        Initialize(0);
        CellRecNew(false, 3, 0, 'None');
        Expect('/:O;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'act', 'B1/3:',
            'Y,B2:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_ThreeRows_AddUpd_RowB1()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B1.
    begin
        Initialize(0);
        CellRecNew(false, 3, 0, 'AddUpd');
        Expect('/:O;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'act', 'B1/3:R:B1;A:B1;a:B1;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;',
            'Y,B2:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_NoRow_None_NoRowShown()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with no row: the page shows no row.
    begin
        Initialize(9);
        CellRecNew(false, 5, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/:V;v;', 'act', '/:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_NoRow_AddUpd_RowZ1()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row Z1.
    begin
        Initialize(9);
        CellRecNew(false, 5, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', '/:V;v;', 'act', 'Z1/5:A:;a:;R:Z1;R:Z2;R:Z1;',
            'Y,Z2:', 'Y,Z1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_OneRow_None_RowA1()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with one row: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(false, 1, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:',
            'N,A1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_OneRow_AddUpd_RowA1()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(false, 1, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'A1/1:V;v;R:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;R:Z1;R:Z2;R:A1;',
            'Y,Z1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_ThreeRows_None_RowB3()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with three rows: the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(false, 3, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:',
            'N,B3:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_ThreeRows_AddUpd_RowB3()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B3.
    begin
        Initialize(9);
        CellRecNew(false, 3, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'act', 'B3/3:R:B3;R:B3;A:B3;a:B3;R:B3;R:B3;R:Z1;R:Z2;R:B3;R:B2;R:B1;',
            'Y,Z1:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_NoRow_None_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with no row: the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 5, 0, 'None');
        Expect('/0:O;W:0;C:;W:0;C:;', '/5:V;v;W:5;C:;W:5;C:;', 'act', '/5:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_NoRow_AddUpd_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 5, 0, 'AddUpd');
        Expect('/0:O;W:0;C:;W:0;C:;', '/5:V;v;W:5;C:;W:5;C:;', 'act', '/5:A:;a:;R:Z1;R:Z2;R:Z1;R:Z1;C:Z1;W:5;C:;',
            'N,:', 'Y,Z1:R:Z1;R:Z1;C:Z1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_OneRow_None_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with one row: the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 1, 0, 'None');
        Expect('/0:O;W:0;C:;W:0;C:;', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;', 'act', '/1:',
            'N,:', 'Y,A1:R:A1;R:A1;C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_OneRow_AddUpd_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 1, 0, 'AddUpd');
        Expect('/0:O;W:0;C:;W:0;C:;', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;', 'act', '/1:R:;A:;a:;R:A1;R:A1;R:Z1;R:Z2;R:A1;R:A1;C:A1;W:1;C:;',
            'N,:', 'Y,A1:R:A1;R:A1;C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_ThreeRows_None_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with three rows: the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 3, 0, 'None');
        Expect('/0:O;W:0;C:;W:0;C:;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;', 'act', '/3:',
            'N,:', 'Y,B1:R:B1;R:B1;C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_ThreeRows_AddUpd_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 3, 0, 'AddUpd');
        Expect('/0:O;W:0;C:;W:0;C:;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;', 'act', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;R:B1;C:B1;W:3;C:;',
            'N,:', 'Y,B1:R:B1;R:B1;C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_NoRow_None_NewLine()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with no row: the page is on the blank new line.
    begin
        Initialize(9);
        CellBoth(true, 5, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', '/5:V;v;W:5;C:;W:5;C:;', 'act', '/5:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_NoRow_AddUpd_NewLine()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(9);
        CellBoth(true, 5, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', '/5:V;v;W:5;C:;W:5;C:;', 'act', '/5:A:;a:;R:Z1;R:Z2;R:Z1;R:Z1;C:Z1;W:5;C:;',
            'N,:', 'Y,Z1:R:Z1;R:Z1;C:Z1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_OneRow_None_RowA1()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with one row: the page is on row A1.
    begin
        Initialize(9);
        CellBoth(true, 1, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', 'A1/1:V;v;R:A1;R:A1;C:A1;', 'act', 'A1/1:',
            'Y,:W:1;C:;', 'Y,A1:R:A1;R:A1;C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_OneRow_AddUpd_RowA1()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row A1.
    begin
        Initialize(9);
        CellBoth(true, 1, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', 'A1/1:V;v;R:A1;R:A1;C:A1;', 'act', 'A1/1:R:A1;A:A1;a:A1;R:A1;R:A1;R:Z1;R:Z2;R:A1;R:A1;C:A1;',
            'Y,Z1:R:Z1;R:Z1;C:Z1;', 'Y,A1:R:A1;R:A1;C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_ThreeRows_None_RowB3()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with three rows: the page is on row B3.
    begin
        Initialize(9);
        CellBoth(true, 3, 0, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;R:B3;R:B3;C:B3;', 'act', 'B3/3:',
            'Y,:W:3;C:;', 'Y,B1:R:B1;R:B1;C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_ThreeRows_AddUpd_RowB3()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B3.
    begin
        Initialize(9);
        CellBoth(true, 3, 0, 'AddUpd');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;R:B3;R:B3;C:B3;', 'act', 'B3/3:R:B3;A:B3;a:B3;R:B3;R:B3;R:Z1;R:Z2;R:B3;R:B2;R:B1;R:B3;R:B3;C:B3;',
            'Y,Z1:R:Z1;R:Z1;C:Z1;', 'Y,B1:R:B1;R:B1;C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_NoRow_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with no row: the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 5, 0, 'None');
        Expect('/0:O;C:;C:;', '/0:V;v;C:;C:;', 'act', '/0:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_NoRow_AddUpd_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 5, 0, 'AddUpd');
        Expect('/0:O;C:;C:;', '/0:V;v;C:;C:;', 'act', '/0:A:;a:;C:Z1;C:;',
            'N,:', 'Y,Z1:C:Z1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_OneRow_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with one row: the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 1, 0, 'None');
        Expect('/0:O;C:;C:;', '/0:V;v;C:A1;C:;', 'act', '/0:',
            'N,:', 'Y,A1:C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_OneRow_AddUpd_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 1, 0, 'AddUpd');
        Expect('/0:O;C:;C:;', '/0:V;v;C:A1;C:;', 'act', '/0:A:;a:;C:A1;C:;',
            'N,:', 'Y,A1:C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_ThreeRows_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with three rows: the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 3, 0, 'None');
        Expect('/0:O;C:;C:;', '/0:V;v;C:B1;C:;', 'act', '/0:',
            'N,:', 'Y,B1:C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_ThreeRows_AddUpd_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 3, 0, 'AddUpd');
        Expect('/0:O;C:;C:;', '/0:V;v;C:B1;C:;', 'act', '/0:A:;a:;C:B1;C:;',
            'N,:', 'Y,B1:C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_NoRow_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with no row: the page is on the blank new line.
    begin
        Initialize(9);
        CellCurr(true, 5, 0, 'None');
        Expect('C1/9:O;C:C1;', '/0:V;v;C:;C:;', 'act', '/0:',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_NoRow_AddUpd_NewLine()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with no row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on the blank new line.
    begin
        Initialize(9);
        CellCurr(true, 5, 0, 'AddUpd');
        Expect('C1/9:O;C:C1;', '/0:V;v;C:;C:;', 'act', '/0:A:;a:;C:Z1;C:;',
            'N,:', 'Y,Z1:C:Z1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=5,Z2=5,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_OneRow_None_RowA1()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with one row: the page is on row A1.
    begin
        Initialize(9);
        CellCurr(true, 1, 0, 'None');
        Expect('C1/9:O;C:C1;', 'A1/1:V;v;C:A1;', 'act', 'A1/1:',
            'Y,:C:;', 'Y,A1:C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_OneRow_AddUpd_RowA1()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with one row, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row A1.
    begin
        Initialize(9);
        CellCurr(true, 1, 0, 'AddUpd');
        Expect('C1/9:O;C:C1;', 'A1/1:V;v;C:A1;', 'act', 'A1/1:A:A1;a:A1;C:A1;',
            'Y,Z1:C:Z1;', 'Y,A1:C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=1,Z2=1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_ThreeRows_None_RowB3()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with three rows: the page is on row B3.
    begin
        Initialize(9);
        CellCurr(true, 3, 0, 'None');
        Expect('C1/9:O;C:C1;', 'B3/3:V;v;C:B3;', 'act', 'B3/3:',
            'Y,:C:;', 'Y,B1:C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_ThreeRows_AddUpd_RowB3()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B3.
    begin
        Initialize(9);
        CellCurr(true, 3, 0, 'AddUpd');
        Expect('C1/9:O;C:C1;', 'B3/3:V;v;C:B3;', 'act', 'B3/3:A:B3;a:B3;C:B3;',
            'Y,Z1:C:Z1;', 'Y,B1:C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRowsThenNoRow_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows and then one with no row: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 5, 'None');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'set2', '/5:V;v;W:5;W:5;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRowsThenOneRow_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from a view without rows, the header control sets a view with three rows and then one with one row: the page is on the blank new line.
    begin
        Initialize(0);
        CellRecNew(true, 3, 1, 'None');
        Expect('/0:O;W:0;W:0;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;', 'set2', '/1:V;v;R:A1;W:1;',
            'N,:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRowsThenNoRow_None_NewLine()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows and then one with no row: the page is on the blank new line.
    begin
        Initialize(9);
        CellRecNew(true, 3, 5, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'set2', '/5:R:B3;V;v;W:5;W:5;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRowsThenOneRow_None_RowA1()
    // CLAIM: page RecNew, OpenEdit, from row C1, the header control sets a view with three rows and then one with one row: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(true, 3, 1, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'set2', 'A1/1:R:B3;V;v;R:A1;',
            'Y,:W:1;', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:R:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromFirstRow_ThreeRows_None_RowB1()
    // CLAIM: page RecNew, OpenEdit, from row A1, the header control sets a view with three rows: the page is on row B1.
    begin
        Initialize(1);
        CellRecNew(true, 3, 0, 'None');
        Expect('A1/1:O;R:A1;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'act', 'B1/3:',
            'Y,B2:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Edit_FromFirstRow_ThreeRows_AddUpd_RowB1()
    // CLAIM: page RecNew, OpenEdit, from row A1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B1.
    begin
        Initialize(1);
        CellRecNew(true, 3, 0, 'AddUpd');
        Expect('A1/1:O;R:A1;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'act', 'B1/3:R:B1;A:B1;a:B1;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;',
            'Y,B2:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_ThreeRowsThenNoRow_None_NoRowShown()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with three rows and then one with no row: the page shows no row.
    begin
        Initialize(0);
        CellRecNew(false, 3, 5, 'None');
        Expect('/:O;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'set2', '/:V;v;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_ThreeRowsThenOneRow_None_RowA1()
    // CLAIM: page RecNew, OpenView, from a view without rows, the header control sets a view with three rows and then one with one row: the page is on row A1.
    begin
        Initialize(0);
        CellRecNew(false, 3, 1, 'None');
        Expect('/:O;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'set2', 'A1/1:V;v;R:A1;',
            'N,A1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_ThreeRowsThenNoRow_None_NoRowShown()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with three rows and then one with no row: the page shows no row.
    begin
        Initialize(9);
        CellRecNew(false, 3, 5, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'set2', '/:R:B3;V;v;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromRow_ThreeRowsThenOneRow_None_RowA1()
    // CLAIM: page RecNew, OpenView, from row C1, the header control sets a view with three rows and then one with one row: the page is on row A1.
    begin
        Initialize(9);
        CellRecNew(false, 3, 1, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;', 'set2', 'A1/1:R:B3;V;v;R:A1;',
            'N,A1:', 'Y,A1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromFirstRow_ThreeRows_None_RowB1()
    // CLAIM: page RecNew, OpenView, from row A1, the header control sets a view with three rows: the page is on row B1.
    begin
        Initialize(1);
        CellRecNew(false, 3, 0, 'None');
        Expect('A1/1:O;R:A1;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'act', 'B1/3:',
            'Y,B2:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_View_FromFirstRow_ThreeRows_AddUpd_RowB1()
    // CLAIM: page RecNew, OpenView, from row A1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B1.
    begin
        Initialize(1);
        CellRecNew(false, 3, 0, 'AddUpd');
        Expect('A1/1:O;R:A1;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;', 'act', 'B1/3:R:B1;A:B1;a:B1;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;',
            'Y,B2:', 'Y,B1:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_ThreeRowsThenNoRow_None_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with three rows and then one with no row: the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 3, 5, 'None');
        Expect('/0:O;W:0;C:;W:0;C:;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;', 'set2', '/5:V;v;W:5;C:;W:5;C:;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_ThreeRowsThenOneRow_None_NewLine()
    // CLAIM: page Both, OpenEdit, from a view without rows, the header control sets a view with three rows and then one with one row: the page is on the blank new line.
    begin
        Initialize(0);
        CellBoth(true, 3, 1, 'None');
        Expect('/0:O;W:0;C:;W:0;C:;', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;', 'set2', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;',
            'N,:', 'Y,A1:R:A1;R:A1;C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_ThreeRowsThenNoRow_None_NewLine()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with three rows and then one with no row: the page is on the blank new line.
    begin
        Initialize(9);
        CellBoth(true, 3, 5, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;R:B3;R:B3;C:B3;', 'set2', '/5:V;v;W:5;C:;W:5;C:;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromRow_ThreeRowsThenOneRow_None_RowA1()
    // CLAIM: page Both, OpenEdit, from row C1, the header control sets a view with three rows and then one with one row: the page is on row A1.
    begin
        Initialize(9);
        CellBoth(true, 3, 1, 'None');
        Expect('C1/9:O;R:C1;R:C2;R:C3;R:C1;R:C1;C:C1;', 'B3/3:V;v;R:B3;R:B2;R:B1;R:B3;R:B3;C:B3;', 'set2', 'A1/1:V;v;R:A1;R:A1;C:A1;',
            'Y,:W:1;C:;', 'Y,A1:R:A1;R:A1;C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromFirstRow_ThreeRows_None_RowB1()
    // CLAIM: page Both, OpenEdit, from row A1, the header control sets a view with three rows: the page is on row B1.
    begin
        Initialize(1);
        CellBoth(true, 3, 0, 'None');
        Expect('A1/1:O;R:A1;R:A1;C:A1;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;', 'act', 'B1/3:',
            'Y,B2:R:B2;R:B2;C:B2;', 'Y,B1:R:B1;R:B1;C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_FromFirstRow_ThreeRows_AddUpd_RowB1()
    // CLAIM: page Both, OpenEdit, from row A1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B1.
    begin
        Initialize(1);
        CellBoth(true, 3, 0, 'AddUpd');
        Expect('A1/1:O;R:A1;R:A1;C:A1;', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;', 'act', 'B1/3:R:B1;A:B1;a:B1;R:B1;R:B1;R:B2;R:B3;R:Z1;R:Z2;R:B1;R:B1;C:B1;',
            'Y,B2:R:B2;R:B2;C:B2;', 'Y,B1:R:B1;R:B1;C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_ThreeRowsThenNoRow_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with three rows and then one with no row: the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 3, 5, 'None');
        Expect('/0:O;C:;C:;', '/0:V;v;C:B1;C:;', 'set2', '/0:V;v;C:;C:;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_ThreeRowsThenOneRow_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from a view without rows, the header control sets a view with three rows and then one with one row: the page is on the blank new line.
    begin
        Initialize(0);
        CellCurr(true, 3, 1, 'None');
        Expect('/0:O;C:;C:;', '/0:V;v;C:B1;C:;', 'set2', '/0:V;v;C:A1;C:;',
            'N,:', 'Y,A1:C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_ThreeRowsThenNoRow_None_NewLine()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with three rows and then one with no row: the page is on the blank new line.
    begin
        Initialize(9);
        CellCurr(true, 3, 5, 'None');
        Expect('C1/9:O;C:C1;', 'B3/3:V;v;C:B3;', 'set2', '/0:V;v;C:;C:;',
            'N,:', 'N,:', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromRow_ThreeRowsThenOneRow_None_RowA1()
    // CLAIM: page Curr, OpenEdit, from row C1, the header control sets a view with three rows and then one with one row: the page is on row A1.
    begin
        Initialize(9);
        CellCurr(true, 3, 1, 'None');
        Expect('C1/9:O;C:C1;', 'B3/3:V;v;C:B3;', 'set2', 'A1/1:V;v;C:A1;',
            'Y,:C:;', 'Y,A1:C:A1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromFirstRow_ThreeRows_None_RowB1()
    // CLAIM: page Curr, OpenEdit, from row A1, the header control sets a view with three rows: the page is on row B1.
    begin
        Initialize(1);
        CellCurr(true, 3, 0, 'None');
        Expect('A1/1:O;C:A1;', 'B1/3:V;v;C:B1;', 'act', 'B1/3:',
            'Y,B2:C:B2;', 'Y,B1:C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,:');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Edit_FromFirstRow_ThreeRows_AddUpd_RowB1()
    // CLAIM: page Curr, OpenEdit, from row A1, the header control sets a view with three rows, then an action that inserts two rows and calls CurrPage.Update(false): the page is on row B1.
    begin
        Initialize(1);
        CellCurr(true, 3, 0, 'AddUpd');
        Expect('A1/1:O;C:A1;', 'B1/3:V;v;C:B1;', 'act', 'B1/3:A:B1;a:B1;C:B1;',
            'Y,B2:C:B2;', 'Y,B1:C:B1;', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,Z1=3,Z2=3,:');
        Observer.Verify();
    end;
}
