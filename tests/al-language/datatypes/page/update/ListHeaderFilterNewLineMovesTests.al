// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineObjects.al
// What is pinned: a List stands on the blank new line after the filter of a header control, and the test then moves or runs an action.
//   First(), Next(), Previous(), Last() and New() from that line, a move to the same row, an action from a row, the filter removed
//   again, and a second filter change (also to a view without rows and back). Each step: the row the page shows, the answer of the
//   move, and the row triggers that ran, in order.
// Rule seen: from the blank new line First() goes to the first row of the view and Previous() to the last. With
//   OnAfterGetCurrRecord on the page the move itself runs the row triggers; with OnAfterGetRecord alone, or with it and OnNewRecord,
//   First() and Next() run none and Close() runs OnAfterGetRecord for the row. After New(), Next() answers No.
// Every test opens with OpenEdit on a view without rows. The header control then sets the view named by the number in the test name
//   (One = 1 row, Three = 3 rows, NoRow = 0 rows, Ten, R20, R21, R45). The test name is Page_Steps. 'stored' lists the rows of the
//   table at the end. Nothing = an action with an empty body; AddUpd = an action that inserts two rows of the view and calls
//   CurrPage.Update(false).
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no><note> = OnAfterGetRecord, C:<no><note> = OnAfterGetCurrRecord,
//   V / v = start / end of the control's OnValidate, A:<no> / a:<no> = start / end of an action with the No. of Rec.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80114 "HFN Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFN Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "HFN Row";
    begin
        Row.DeleteAll();
        AddBaseRows();
        Log.Start(0);
    end;

    local procedure InitializeLongBatches()
    var
        Row: Record "HFN Row";
        Batches: List of [Integer];
        Batch: Integer;
        I: Integer;
    begin
        Row.DeleteAll();
        AddBaseRows();
        Batches.AddRange(10, 19, 20, 21, 45);
        foreach Batch in Batches do
            for I := 1 to Batch do
                Log.AddRow('F' + Format(Batch * 100 + I), Batch);
        Log.Start(0);
    end;

    local procedure AddBaseRows()
    var
        I: Integer;
    begin
        Log.AddRow('A1', 1);
        for I := 1 to 3 do begin
            Log.AddRow('B' + Format(I), 3);
            Log.AddRow('C' + Format(I), 9);
        end;
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "HFN Row";
    begin
        Row.SetFilter(Batch, '<9');
        if Row.FindSet() then
            repeat
                Result += Row."No." + Row.Note + '=' + Format(Row.Batch) + ',';
            until Row.Next() = 0;
    end;

    [Test]
    procedure Both_Three_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('3 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_First_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, First, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_First_Next_Nothing()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, First, Next, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('4 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('3 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('4 Nothing', 'B2/3:R:B2;A:B2;a:B2;R:B2;R:B2;R:B3;R:B2;R:B1;R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_First_First()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, First, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_First_Next_Nothing()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, First, Next, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('4 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Next', 'true,B2/3:');
        Observer.Expect('4 Nothing', 'B2/3:R:B2;R:B2;A:B2;a:B2;R:B2;R:B2;R:B3;R:B2;R:B1;');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_First_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Next', 'true,B2/3:C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_First_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, First, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_First_Next_Nothing()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, First, Next, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('4 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Next', 'true,B2/3:C:B2;');
        Observer.Expect('4 Nothing', 'B2/3:A:B2;a:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_Previous_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, Previous, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 Previous', 'true,B3/3:R:B3;R:B3;C:B3;');
        Observer.Expect('3 Next', 'true,/3:W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_Last()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, Last, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 Last', 'true,B3/3:W:3;C:;W:3;C:;R:B3;R:B3;C:B3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_New_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, New, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2 New', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 New', '/3:W:3;C:;');
        Observer.Expect('3 Next', 'false,/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_Clear_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, Clear, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 Clear', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:C1;R:C2;R:C3;R:B1;R:A1;R:B1;R:B1;C:B1;W:0;C:;');
        Observer.Expect('3 First', 'true,A1/1:R:A1;R:A1;C:A1;');
        Observer.Expect('4 Next', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_Previous_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, Previous, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 Previous', 'true,B3/3:');
        Observer.Expect('3 Next', 'true,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_Last()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, Last, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 Last', 'true,B3/3:');
        Observer.Expect('Close', 'R:B3;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_New_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, New, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2 New', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 New', '/0:');
        Observer.Expect('3 Next', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_Clear_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, Clear, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 Clear', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:C1;R:C2;R:C3;R:B1;R:A1;');
        Observer.Expect('3 First', 'true,A1/1:');
        Observer.Expect('4 Next', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Previous_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, Previous, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Previous', 'true,B3/3:C:B3;');
        Observer.Expect('3 Next', 'true,/0:C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Last()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, Last, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Last', 'true,B3/3:C:;C:;C:B3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_New_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, New, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2 New', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 New', '/0:C:;');
        Observer.Expect('3 Next', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Clear_First_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 3, Clear, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Clear', '/0:V;v;C:B1;C:;');
        Observer.Expect('3 First', 'true,A1/1:C:A1;');
        Observer.Expect('4 Next', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_New_Nothing()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, New, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2 New', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 New', '/3:W:3;C:;');
        Observer.Expect('3 Nothing', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_NoRow_Three_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, 5, 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('3 3', '/3:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('4 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('5 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_One_Nothing_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, 1, Nothing, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 1', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('3 Nothing', '/1:R:;A:;a:;R:A1;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('4 First', 'true,A1/1:R:A1;R:A1;C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_Three_Nothing_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 5, 3, Nothing, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 Nothing', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('4 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_NoRow_Three_First_Next()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, 5, 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 5', '/5:V;v;W:5;W:5;');
        Observer.Expect('3 3', '/3:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('4 First', 'true,B1/3:');
        Observer.Expect('5 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_One_Nothing_First()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, 1, Nothing, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 1', '/1:V;v;R:A1;W:1;');
        Observer.Expect('3 Nothing', '/1:R:;A:;a:;R:A1;R:A1;W:1;');
        Observer.Expect('4 First', 'true,A1/1:');
        Observer.Expect('Close', 'R:A1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_NoRow_Three_Nothing_First()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 5, 3, Nothing, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 5', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('3 Nothing', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('4 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;
}
