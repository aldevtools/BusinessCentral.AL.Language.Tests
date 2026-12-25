// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterThenActionObjects.al
// Probe (al-runner issue 6924): a TestPage sets a header control of a List. Its OnValidate sets a filter in filter group 2 and calls
//   CurrPage.Update(false). Then an action is invoked without a move or a typed value in between: on the untouched new line.
//   Codeunit 78862 (QV_* cells, list-order/QvUpdateEmptyValidate.al) has the header control alone, from an empty view. ListNoRowUpdate.al has the
//   action after New().
// Cells: the test name is Page_Open_Start_Target_Action.
//   Page: RecNew (OnNewRecord, OnAfterGetRecord), Both (those and OnAfterGetCurrRecord), Curr (OnAfterGetCurrRecord only).
//   Open: Edit (OpenEdit) or View (OpenView).
//   Start: FromNewLine opens on a view without rows, FromRow on a view with three rows.
//   Target: the rows in the view that the header control sets: NoRow, OneRow, ThreeRows.
//   Action: None (no action), Nothing (an empty action), Upd (CurrPage.Update(false)), Add (inserts two rows of the view through another record
//     variable; they sort last), AddUpd (Add and then CurrPage.Update(false)).
// Observed: open, set and act give the row the page shows (its No. and Batch) and the triggers since the previous step; next and first give the
//   answer of Next() and First(), the row and the triggers; stored gives the rows in the table after Close and the triggers of the close.
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord, V / v = start / end of the control's
//   OnValidate, A:<no> / a:<no> = start / end of the action with the No. of Rec.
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

    local procedure CellRecNew(Edit: Boolean; TargetBatch: Integer; ActionName: Text)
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
        Observer.Observe('act', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('next', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('first', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    local procedure CellBoth(Edit: Boolean; TargetBatch: Integer; ActionName: Text)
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
        Observer.Observe('act', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('next', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('first', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    local procedure CellCurr(Edit: Boolean; TargetBatch: Integer; ActionName: Text)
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
        Observer.Observe('act', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('next', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('first', YN(Moved) + ',' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_None()
    begin
        Initialize(0);
        CellRecNew(true, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_Nothing()
    begin
        Initialize(0);
        CellRecNew(true, 5, 'Nothing');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_Upd()
    begin
        Initialize(0);
        CellRecNew(true, 5, 'Upd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_Add()
    begin
        Initialize(0);
        CellRecNew(true, 5, 'Add');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_NoRow_AddUpd()
    begin
        Initialize(0);
        CellRecNew(true, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_None()
    begin
        Initialize(0);
        CellRecNew(true, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_Nothing()
    begin
        Initialize(0);
        CellRecNew(true, 1, 'Nothing');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_Upd()
    begin
        Initialize(0);
        CellRecNew(true, 1, 'Upd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_Add()
    begin
        Initialize(0);
        CellRecNew(true, 1, 'Add');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_OneRow_AddUpd()
    begin
        Initialize(0);
        CellRecNew(true, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_None()
    begin
        Initialize(0);
        CellRecNew(true, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_Nothing()
    begin
        Initialize(0);
        CellRecNew(true, 3, 'Nothing');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_Upd()
    begin
        Initialize(0);
        CellRecNew(true, 3, 'Upd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_Add()
    begin
        Initialize(0);
        CellRecNew(true, 3, 'Add');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromNewLine_ThreeRows_AddUpd()
    begin
        Initialize(0);
        CellRecNew(true, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_None()
    begin
        Initialize(9);
        CellRecNew(true, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_Nothing()
    begin
        Initialize(9);
        CellRecNew(true, 5, 'Nothing');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_Upd()
    begin
        Initialize(9);
        CellRecNew(true, 5, 'Upd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_Add()
    begin
        Initialize(9);
        CellRecNew(true, 5, 'Add');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_NoRow_AddUpd()
    begin
        Initialize(9);
        CellRecNew(true, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_None()
    begin
        Initialize(9);
        CellRecNew(true, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_Nothing()
    begin
        Initialize(9);
        CellRecNew(true, 1, 'Nothing');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_Upd()
    begin
        Initialize(9);
        CellRecNew(true, 1, 'Upd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_Add()
    begin
        Initialize(9);
        CellRecNew(true, 1, 'Add');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_OneRow_AddUpd()
    begin
        Initialize(9);
        CellRecNew(true, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_None()
    begin
        Initialize(9);
        CellRecNew(true, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_Nothing()
    begin
        Initialize(9);
        CellRecNew(true, 3, 'Nothing');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_Upd()
    begin
        Initialize(9);
        CellRecNew(true, 3, 'Upd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_Add()
    begin
        Initialize(9);
        CellRecNew(true, 3, 'Add');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_Edit_FromRow_ThreeRows_AddUpd()
    begin
        Initialize(9);
        CellRecNew(true, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_NoRow_None()
    begin
        Initialize(0);
        CellRecNew(false, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_NoRow_AddUpd()
    begin
        Initialize(0);
        CellRecNew(false, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_OneRow_None()
    begin
        Initialize(0);
        CellRecNew(false, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_OneRow_AddUpd()
    begin
        Initialize(0);
        CellRecNew(false, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_ThreeRows_None()
    begin
        Initialize(0);
        CellRecNew(false, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromNewLine_ThreeRows_AddUpd()
    begin
        Initialize(0);
        CellRecNew(false, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromRow_NoRow_None()
    begin
        Initialize(9);
        CellRecNew(false, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromRow_NoRow_AddUpd()
    begin
        Initialize(9);
        CellRecNew(false, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromRow_OneRow_None()
    begin
        Initialize(9);
        CellRecNew(false, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromRow_OneRow_AddUpd()
    begin
        Initialize(9);
        CellRecNew(false, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromRow_ThreeRows_None()
    begin
        Initialize(9);
        CellRecNew(false, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure RecNew_View_FromRow_ThreeRows_AddUpd()
    begin
        Initialize(9);
        CellRecNew(false, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_NoRow_None()
    begin
        Initialize(0);
        CellBoth(true, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_NoRow_AddUpd()
    begin
        Initialize(0);
        CellBoth(true, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_OneRow_None()
    begin
        Initialize(0);
        CellBoth(true, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_OneRow_AddUpd()
    begin
        Initialize(0);
        CellBoth(true, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_ThreeRows_None()
    begin
        Initialize(0);
        CellBoth(true, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromNewLine_ThreeRows_AddUpd()
    begin
        Initialize(0);
        CellBoth(true, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromRow_NoRow_None()
    begin
        Initialize(9);
        CellBoth(true, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromRow_NoRow_AddUpd()
    begin
        Initialize(9);
        CellBoth(true, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromRow_OneRow_None()
    begin
        Initialize(9);
        CellBoth(true, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromRow_OneRow_AddUpd()
    begin
        Initialize(9);
        CellBoth(true, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromRow_ThreeRows_None()
    begin
        Initialize(9);
        CellBoth(true, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_FromRow_ThreeRows_AddUpd()
    begin
        Initialize(9);
        CellBoth(true, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_NoRow_None()
    begin
        Initialize(0);
        CellCurr(true, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_NoRow_AddUpd()
    begin
        Initialize(0);
        CellCurr(true, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_OneRow_None()
    begin
        Initialize(0);
        CellCurr(true, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_OneRow_AddUpd()
    begin
        Initialize(0);
        CellCurr(true, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_ThreeRows_None()
    begin
        Initialize(0);
        CellCurr(true, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromNewLine_ThreeRows_AddUpd()
    begin
        Initialize(0);
        CellCurr(true, 3, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromRow_NoRow_None()
    begin
        Initialize(9);
        CellCurr(true, 5, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromRow_NoRow_AddUpd()
    begin
        Initialize(9);
        CellCurr(true, 5, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromRow_OneRow_None()
    begin
        Initialize(9);
        CellCurr(true, 1, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromRow_OneRow_AddUpd()
    begin
        Initialize(9);
        CellCurr(true, 1, 'AddUpd');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromRow_ThreeRows_None()
    begin
        Initialize(9);
        CellCurr(true, 3, 'None');
        Observer.Finish();
    end;

    [Test]
    procedure Curr_Edit_FromRow_ThreeRows_AddUpd()
    begin
        Initialize(9);
        CellCurr(true, 3, 'AddUpd');
        Observer.Finish();
    end;
}
