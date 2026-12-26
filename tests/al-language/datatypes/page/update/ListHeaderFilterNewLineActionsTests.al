// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineObjects.al
// What is pinned: an action on the blank new line, then First() and Next(). The action does nothing more than its name says: it
//   inserts, deletes, modifies or renames rows, finds the last row, sets a field of Rec, or calls CurrPage.SaveRecord() or
//   CurrPage.Update; a name ending in Upd also calls CurrPage.Update(false) after the write.
// Rule seen: before the action's trigger OnAfterGetRecord runs for the blank Rec. After the trigger the page reads the view again
//   and First() and Next() see the rows as the action left them; after CurrPage.SaveRecord() alone no row is read.
// Every test opens with OpenEdit on a view without rows. The header control then sets the view named by the number in the test name
//   (One = 1 row, Three = 3 rows, NoRow = 0 rows, Ten, R20, R21, R45). The test name is Page_Steps. 'stored' lists the rows of the
//   table at the end. Nothing = an action with an empty body; AddUpd = an action that inserts two rows of the view and calls
//   CurrPage.Update(false).
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no><note> = OnAfterGetRecord, C:<no><note> = OnAfterGetCurrRecord,
//   V / v = start / end of the control's OnValidate, A:<no> / a:<no> = start / end of an action with the No. of Rec.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80116 "HFN Actions"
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
    procedure Both_Three_AddFirst_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, AddFirst, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 AddFirst', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:A0;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,A0/3:R:A0;R:A0;C:A0;');
        Observer.Expect('4 Next', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=3,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_AddMid_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, AddMid, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddMid.Invoke();
        Observer.Observe('2 AddMid', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 AddMid', '/3:R:;A:;a:;R:B1;R:B1;R:B15;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B15/3:R:B15;R:B15;C:B15;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B15=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_DelFirst_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, DelFirst, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.DelFirst.Invoke();
        Observer.Observe('2 DelFirst', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 DelFirst', '/3:R:;A:;a:;R:B2;R:B3;R:B2;R:B2;C:B2;W:3;C:;');
        Observer.Expect('3 First', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('4 Next', 'true,B3/3:R:B3;R:B3;C:B3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_DelLast_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, DelLast, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.DelLast.Invoke();
        Observer.Observe('2 DelLast', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 DelLast', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_DelAll_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, DelAll, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.DelAll.Invoke();
        Observer.Observe('2 DelAll', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 DelAll', '/3:R:;A:;a:;W:3;C:;W:3;C:;');
        Observer.Expect('3 First', 'false,/3:');
        Observer.Expect('4 Next', 'false,/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_ModFirst_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, ModFirst, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ModFirst.Invoke();
        Observer.Observe('2 ModFirst', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 ModFirst', '/3:R:;A:;a:;R:B1x;R:B1x;R:B2;R:B3;R:B1x;R:B1x;C:B1x;W:3;C:;');
        Observer.Expect('3 First', 'true,B1x/3:R:B1x;R:B1x;C:B1x;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1x=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_ModAll_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, ModAll, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ModAll.Invoke();
        Observer.Observe('2 ModAll', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 ModAll', '/3:R:;A:;a:;R:B1x;R:B1x;R:B2x;R:B3x;R:B1x;R:B1x;C:B1x;W:3;C:;');
        Observer.Expect('3 First', 'true,B1x/3:R:B1x;R:B1x;C:B1x;');
        Observer.Expect('4 Next', 'true,B2x/3:R:B2x;R:B2x;C:B2x;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1x=3,B2x=3,B3x=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_DelIns_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, DelIns, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.DelIns.Invoke();
        Observer.Observe('2 DelIns', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 DelIns', '/3:R:;A:;a:;R:B1x;R:B1x;R:B2;R:B3;R:B1x;R:B1x;C:B1x;W:3;C:;');
        Observer.Expect('3 First', 'true,B1x/3:R:B1x;R:B1x;C:B1x;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1x=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_Rename_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, Rename, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Rename.Invoke();
        Observer.Observe('2 Rename', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 Rename', '/3:R:;A:;a:;R:B0;R:B2;R:B3;R:B0;R:B0;C:B0;W:3;C:;');
        Observer.Expect('3 First', 'true,B0/3:R:B0;R:B0;C:B0;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B0=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_FindLast_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, FindLast, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.FindLast.Invoke();
        Observer.Observe('2 FindLast', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 FindLast', 'B3/3:R:;A:;a:B3;R:B3;R:B3;R:B2;R:B1;R:B3;R:B3;C:B3;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_SetNote_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, SetNote, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SetNote.Invoke();
        Observer.Observe('2 SetNote', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 SetNote', 'x/3:R:;A:;a:;R:x;R:B1;R:B2;R:B3;R:x;R:x;C:x;');
        Observer.Expect('3 First', 'true,x/3:');
        Observer.Expect('4 Next', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'x=3,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_SetNoteUpd_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, SetNoteUpd, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SetNoteUpd.Invoke();
        Observer.Observe('2 SetNoteUpd', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 SetNoteUpd', '/3:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_SaveRec_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, SaveRec, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SaveRec.Invoke();
        Observer.Observe('2 SaveRec', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 SaveRec', '/3:R:;A:;a:;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_SaveRecUpd_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, SaveRecUpd, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SaveRecUpd.Invoke();
        Observer.Observe('2 SaveRecUpd', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 SaveRecUpd', 'B1/3:R:;A:;a:;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_UpdTrue_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, UpdTrue, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdTrue.Invoke();
        Observer.Observe('2 UpdTrue', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 UpdTrue', 'B1/3:R:;A:;a:;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_ModFirst_First_Next()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, ModFirst, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ModFirst.Invoke();
        Observer.Observe('2 ModFirst', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 ModFirst', '/3:R:;A:;a:;R:B1x;R:B1x;R:B2;R:B3;R:B1x;W:3;');
        Observer.Expect('3 First', 'true,B1x/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1x=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_DelIns_First_Next()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, DelIns, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.DelIns.Invoke();
        Observer.Observe('2 DelIns', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 DelIns', '/3:R:;A:;a:;R:B1x;R:B1x;R:B2;R:B3;R:B1x;W:3;');
        Observer.Expect('3 First', 'true,B1x/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1x=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_SetNote_First_Next()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, SetNote, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SetNote.Invoke();
        Observer.Observe('2 SetNote', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 SetNote', 'x/3:R:;A:;a:;R:x;R:B1;R:B2;R:B3;R:x;');
        Observer.Expect('3 First', 'true,x/3:');
        Observer.Expect('4 Next', 'true,B1/3:');
        Observer.Expect('Close', 'R:B1;');
        Observer.Expect('stored', 'x=3,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_UpdTrue_First_Next()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, UpdTrue, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdTrue.Invoke();
        Observer.Observe('2 UpdTrue', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 UpdTrue', 'B1/3:R:;A:;a:;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecNew_Three_FindLast_First_Next()
    // CLAIM: page RecNew, OpenEdit on a view without rows, then 3, FindLast, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN RecNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.FindLast.Invoke();
        Observer.Observe('2 FindLast', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;W:3;');
        Observer.Expect('2 FindLast', 'B3/3:R:;A:;a:B3;R:B3;R:B3;R:B2;R:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_SetNote_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 5, SetNote, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SetNote.Invoke();
        Observer.Observe('2 SetNote', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 SetNote', 'x/5:A:;a:;R:x;R:x;C:x;');
        Observer.Expect('3 First', 'true,x/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'x=5,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_UpdTrue_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 5, UpdTrue, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdTrue.Invoke();
        Observer.Observe('2 UpdTrue', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 UpdTrue', '/5:A:;a:;W:5;C:;W:5;C:;');
        Observer.Expect('3 First', 'false,/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_AddFirst_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 5, AddFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 AddFirst', '/5:A:;a:;R:A0;R:A0;C:A0;W:5;C:;');
        Observer.Expect('3 First', 'true,A0/5:R:A0;R:A0;C:A0;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_One_DelFirst_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 1, DelFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.DelFirst.Invoke();
        Observer.Observe('2 DelFirst', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 1', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('2 DelFirst', '/1:R:;A:;a:;W:1;C:;W:1;C:;');
        Observer.Expect('3 First', 'false,/1:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_SaveRec_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 5, SaveRec, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 5', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.SaveRec.Invoke();
        Observer.Observe('2 SaveRec', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 5', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 SaveRec', '/5:A:;a:;');
        Observer.Expect('3 First', 'true,/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;
}
