// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineObjects.al
// What is pinned: the same steps on other page shapes: other sets of row triggers, triggers declared by page extensions or by event
//   subscribers, SourceTableView sorted by another key or descending, MultipleNewLines. A trigger of an extension or a subscriber
//   logs with the prefix x, y (second extension) or s (subscriber).
// Rule seen: a row trigger of a page extension or a subscriber runs right after the page's own, and a page that has
//   OnAfterGetCurrRecord only that way behaves like one that declares it. First() follows the order of the view.
// Every test opens with OpenEdit on a view without rows. The header control then sets the view named by the number in the test name
//   (One = 1 row, Three = 3 rows, NoRow = 0 rows, Ten, R20, R21, R45). The test name is Page_Steps. 'stored' lists the rows of the
//   table at the end. Nothing = an action with an empty body; AddUpd = an action that inserts two rows of the view and calls
//   CurrPage.Update(false).
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no><note> = OnAfterGetRecord, C:<no><note> = OnAfterGetCurrRecord,
//   V / v = start / end of the control's OnValidate, A:<no> / a:<no> = start / end of an action with the No. of Rec.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80115 "HFN Pages"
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
    procedure GetCurr_Three_First_Next()
    // CLAIM: page GetCurr, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN GetCurr";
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
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('3 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure GetCurr_NoRow_AddUpd_First()
    // CLAIM: page GetCurr, OpenEdit on a view without rows, then 5, AddUpd, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN GetCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('2 AddUpd', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 5', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddUpd', '/0:A:;a:;R:Z1;R:Z2;R:Z1;R:Z1;C:Z1;C:;');
        Observer.Expect('3 First', 'true,Z1/5:R:Z1;R:Z1;C:Z1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Z1=5,Z2=5,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_First_Next()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrNew";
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
        Observer.Expect('1 3', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Next', 'true,B2/3:C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_AddUpd_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then 5, AddUpd, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('2 AddUpd', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 AddUpd', '/5:A:;a:;C:Z1;W:5;C:;');
        Observer.Expect('3 First', 'true,Z1/5:C:Z1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Z1=5,Z2=5,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_First_Next()
    // CLAIM: page New, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN New";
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
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Next', 'true,B2/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_AddUpd_First()
    // CLAIM: page New, OpenEdit on a view without rows, then 5, AddUpd, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddUpd.Invoke();
        Observer.Observe('2 AddUpd', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 5', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 AddUpd', '/5:A:;a:;W:5;');
        Observer.Expect('3 First', 'true,Z1/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Z1=5,Z2=5,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewExtCurr_Three_First()
    // CLAIM: page RecNewExtCurr, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewExtCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;xC:;W:0;xC:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;xC:B1;W:3;xC:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;xC:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExtGet_Three_First()
    // CLAIM: page CurrExtGet, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrExtGet";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;xR:B1;xR:B2;xR:B3;xR:B1;xR:B1;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:xR:B1;xR:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewExtGet_Three_First()
    // CLAIM: page RecNewExtGet, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewExtGet";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;xR:B1;R:B2;xR:B2;R:B3;xR:B3;R:B1;xR:B1;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;xR:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothExtAll_Three_First()
    // CLAIM: page BothExtAll, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothExtAll";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;xW:;C:;xC:;W:0;xW:;C:;xC:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;xR:B1;R:B2;xR:B2;R:B3;xR:B3;R:B1;xR:B1;R:B1;xR:B1;C:B1;xC:B1;W:3;xW:;C:;xC:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;xR:B1;R:B1;xR:B1;C:B1;xC:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecExtNew_Three_First()
    // CLAIM: page RecExtNew, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecExtNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;xW:;xW:;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;xW:;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BareExtGet_Three_First()
    // CLAIM: page BareExtGet, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BareExtGet";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;xR:B1;xR:B2;xR:B3;xR:B1;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('Close', 'xR:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewExtAct_Three_First()
    // CLAIM: page RecNewExtAct, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewExtAct";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewExtTwo_Three_First()
    // CLAIM: page RecNewExtTwo, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewExtTwo";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;xC:;yC:;W:0;xC:;yC:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;xR:B1;yR:B1;R:B2;xR:B2;yR:B2;R:B3;xR:B3;yR:B3;R:B1;xR:B1;yR:B1;R:B1;xR:B1;yR:B1;xC:B1;yC:B1;W:3;xC:;yC:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;xR:B1;yR:B1;R:B1;xR:B1;yR:B1;xC:B1;yC:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewSubGet_Three_First()
    // CLAIM: page RecNewSubGet, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewSubGet";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;sR:B1;R:B2;sR:B2;R:B3;sR:B3;R:B1;sR:B1;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;sR:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewSubCurr_Three_First()
    // CLAIM: page RecNewSubCurr, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewSubCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;sC:;W:0;sC:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;sC:B1;W:3;sC:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;sC:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothSubAll_Three_First()
    // CLAIM: page BothSubAll, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothSubAll";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;sW:;C:;sC:;W:0;sW:;C:;sC:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;sR:B1;R:B2;sR:B2;R:B3;sR:B3;R:B1;sR:B1;R:B1;sR:B1;C:B1;sC:B1;W:3;sW:;C:;sC:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;sR:B1;R:B1;sR:B1;C:B1;sC:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSubGet_Three_First()
    // CLAIM: page CurrSubGet, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrSubGet";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;sR:B1;sR:B2;sR:B3;sR:B1;sR:B1;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:sR:B1;sR:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BareSubAll_Three_First()
    // CLAIM: page BareSubAll, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BareSubAll";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;sW:;sC:;sW:;sC:;');
        Observer.Expect('1 3', '/0:V;v;sR:B1;sR:B2;sR:B3;sR:B1;sR:B1;sC:B1;sW:;sC:;');
        Observer.Expect('2 First', 'true,B1/3:sR:B1;sR:B1;sC:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewByBatch_Three_First_Next()
    // CLAIM: page RecNewByBatch, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewByBatch";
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
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewByBatch_Three_One_First()
    // CLAIM: page RecNewByBatch, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewByBatch";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 1', '/1:V;v;R:B1;R:A1;W:1;');
        Observer.Expect('3 First', 'true,A1/1:');
        Observer.Expect('Close', 'R:A1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewByRank_Three_First_Next()
    // CLAIM: page RecNewByRank, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewByRank";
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
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;W:3;');
        Observer.Expect('2 First', 'true,B3/3:');
        Observer.Expect('3 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewByRank_Three_One_First()
    // CLAIM: page RecNewByRank, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewByRank";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;W:3;');
        Observer.Expect('2 1', '/1:V;v;R:B1;R:A1;W:1;');
        Observer.Expect('3 First', 'true,A1/1:');
        Observer.Expect('Close', 'R:A1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothByRank_Three_First_Next()
    // CLAIM: page BothByRank, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothByRank";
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
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B3/3:R:B3;R:B3;R:B3;C:B3;');
        Observer.Expect('3 Next', 'true,B2/3:R:B2;R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothByRank_Three_One_First()
    // CLAIM: page BothByRank, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothByRank";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 1', '/1:V;v;R:B1;R:A1;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('3 First', 'true,A1/1:R:A1;R:A1;R:A1;C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrByRank_Three_First_Next()
    // CLAIM: page CurrByRank, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrByRank";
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
        Observer.Expect('2 First', 'true,B3/3:C:B3;');
        Observer.Expect('3 Next', 'true,B2/3:C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrByRank_Three_One_First()
    // CLAIM: page CurrByRank, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrByRank";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 1', '/0:V;v;C:A1;C:;');
        Observer.Expect('3 First', 'true,A1/1:C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_Three_First_Next()
    // CLAIM: page RecNewDesc, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewDesc";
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
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;W:3;');
        Observer.Expect('2 First', 'true,B3/3:');
        Observer.Expect('3 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_Three_One_First()
    // CLAIM: page RecNewDesc, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewDesc";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;W:3;');
        Observer.Expect('2 1', '/1:V;v;R:A1;W:1;');
        Observer.Expect('3 First', 'true,A1/1:');
        Observer.Expect('Close', 'R:A1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_Three_First_Next()
    // CLAIM: page BothDesc, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothDesc";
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
        Observer.Expect('2 First', 'true,B3/3:R:B3;R:B3;C:B3;');
        Observer.Expect('3 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_Three_One_First()
    // CLAIM: page BothDesc, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothDesc";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 1', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('3 First', 'true,A1/1:R:A1;R:A1;C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrDesc_Three_First_Next()
    // CLAIM: page CurrDesc, OpenEdit on a view without rows, then 3, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrDesc";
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
        Observer.Expect('2 First', 'true,B3/3:C:B3;');
        Observer.Expect('3 Next', 'true,B2/3:C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrDesc_Three_One_First()
    // CLAIM: page CurrDesc, OpenEdit on a view without rows, then 3, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrDesc";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 1', '/0:V;v;C:A1;C:;');
        Observer.Expect('3 First', 'true,A1/1:C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewMulti_Three_First()
    // CLAIM: page RecNewMulti, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNewMulti";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure BothMulti_Three_First()
    // CLAIM: page BothMulti, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN BothMulti";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrMulti_Three_First()
    // CLAIM: page CurrMulti, OpenEdit on a view without rows, then 3, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN CurrMulti";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 3', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;
}
