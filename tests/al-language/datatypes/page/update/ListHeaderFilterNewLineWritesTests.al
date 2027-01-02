// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineObjects.al
// What is pinned: a key typed into the blank new line and the calls after it (also a key that already exists, which raises), and
//   rows written by the test itself while the page stands on the blank new line: which rows the following moves see.
// Rule seen: a typed new key is stored by the next call. A typed key that already exists raises when Close() is that call; after
//   Next(), or after another filter change, no error is raised and nothing is stored. A row the test inserts is not seen by the moves.
// Every test opens with OpenEdit on a view without rows. The header control then sets the view named by the number in the test name
//   (One = 1 row, Three = 3 rows, NoRow = 0 rows, Ten, R20, R21, R45). The test name is Page_Steps. 'stored' lists the rows of the
//   table at the end. Nothing = an action with an empty body; AddUpd = an action that inserts two rows of the view and calls
//   CurrPage.Update(false).
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no><note> = OnAfterGetRecord, C:<no><note> = OnAfterGetCurrRecord,
//   V / v = start / end of the control's OnValidate, A:<no> / a:<no> = start / end of an action with the No. of Rec.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80117 "HFN Writes"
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
    procedure Both_Three_TypeB1()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeB1, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('B1');
            Observer.Observe('2 TypeB1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeB1', 'B1/3:');
        Observer.Expect('end', 'The record in table HFN Row already exists. Identification fields and values: No.=''B1'':');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TypeB1_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeB1, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('B1');
            Observer.Observe('2 TypeB1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.Next();
            Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeB1', 'B1/3:');
        Observer.Expect('3 Next', 'false,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TypeB1_One_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeB1, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('B1');
            Observer.Observe('2 TypeB1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(1);
            Observer.Observe('3 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.First();
            Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeB1', 'B1/3:');
        Observer.Expect('3 1', '/1:V;v;R:A1;R:A1;C:A1;W:1;C:;');
        Observer.Expect('4 First', 'true,A1/1:R:A1;R:A1;C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TypeY1()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeY1, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeY1', 'Y1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TypeY1_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeY1, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.Next();
            Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeY1', 'Y1/3:');
        Observer.Expect('3 Next', 'true,/3:W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TypeY1_Nothing_First()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeY1, Nothing, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Nothing.Invoke();
            Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.First();
            Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeY1', 'Y1/3:');
        Observer.Expect('3 Nothing', 'Y1/3:R:Y1;A:Y1;a:Y1;R:Y1;R:Y1;R:B3;R:B2;R:B1;R:Y1;R:Y1;C:Y1;');
        Observer.Expect('4 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TypeY1_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TypeY1, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.First();
            Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.Next();
            Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('2 TypeY1', 'Y1/3:');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeB1()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeB1, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('B1');
            Observer.Observe('2 TypeB1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeB1', 'B1/0:');
        Observer.Expect('end', 'The record in table HFN Row already exists. Identification fields and values: No.=''B1'':');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeB1_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeB1, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('B1');
            Observer.Observe('2 TypeB1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.Next();
            Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeB1', 'B1/0:');
        Observer.Expect('3 Next', 'false,B1/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeB1_One_First()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeB1, 1, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('B1');
            Observer.Observe('2 TypeB1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(1);
            Observer.Observe('3 1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.First();
            Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeB1', 'B1/0:');
        Observer.Expect('3 1', '/0:V;v;R:A1;');
        Observer.Expect('4 First', 'true,A1/1:');
        Observer.Expect('Close', 'R:A1;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeY1()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeY1, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeY1', 'Y1/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=0,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeY1_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeY1, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.Next();
            Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeY1', 'Y1/0:');
        Observer.Expect('3 Next', 'true,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=0,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeY1_Nothing_First()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeY1, Nothing, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Nothing.Invoke();
            Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.First();
            Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeY1', 'Y1/0:');
        Observer.Expect('3 Nothing', 'B3/3:R:Y1;A:Y1;a:Y1;R:B3;R:B3;R:B2;R:B1;');
        Observer.Expect('4 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=0,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TypeY1_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TypeY1, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        asserterror
        begin
            P.OpenEdit();
            Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.BatchCtl.SetValue(3);
            Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.NoCtl.SetValue('Y1');
            Observer.Observe('2 TypeY1', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.First();
            Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            Moved := P.Next();
            Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
            P.Close();
            Observer.Observe('Close', Log.Take());
            Observer.Observe('stored', Stored());
            Error('no error');
        end;
        Observer.Observe('end', GetLastErrorText() + ':' + Log.Take());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('2 TypeY1', 'Y1/0:');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,Y1=0,');
        Observer.Expect('end', 'no error:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TestAddA0_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TestAddA0, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.AddRow('A0', 3);
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=3,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TestDelB1_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TestDelB1, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.DeleteRow('B1');
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('4 Next', 'true,B3/3:R:B3;R:B3;C:B3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TestModB1_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TestModB1, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.ModifyRow('B1');
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B1x/3:R:B1x;R:B1x;C:B1x;');
        Observer.Expect('4 Next', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1x=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Three_TestDelB1_Nothing_First_Next()
    // CLAIM: page Both, OpenEdit on a view without rows, then 3, TestDelB1, Nothing, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Both";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.DeleteRow('B1');
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 3', '/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;W:3;C:;');
        Observer.Expect('3 Nothing', '/3:R:;A:;a:;R:B2;R:B3;R:B2;R:B2;C:B2;W:3;C:;');
        Observer.Expect('4 First', 'true,B2/3:R:B2;R:B2;C:B2;');
        Observer.Expect('5 Next', 'true,B3/3:R:B3;R:B3;C:B3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TestAddA0_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TestAddA0, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.AddRow('A0', 3);
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A0=3,A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TestDelB1_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TestDelB1, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.DeleteRow('B1');
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TestModB1_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TestModB1, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.ModifyRow('B1');
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('4 Next', 'true,B2/3:');
        Observer.Expect('Close', 'R:B2;');
        Observer.Expect('stored', 'A1=1,B1x=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Three_TestDelB1_Nothing_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 3, TestDelB1, Nothing, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 3', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Log.DeleteRow('B1');
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 3', '/0:V;v;R:B1;R:B2;R:B3;R:B1;');
        Observer.Expect('3 Nothing', '/0:R:;A:;a:;R:B2;R:B3;R:B2;');
        Observer.Expect('4 First', 'true,B2/3:');
        Observer.Expect('5 Next', 'true,B3/3:');
        Observer.Expect('Close', 'R:B3;');
        Observer.Expect('stored', 'A1=1,B2=3,B3=3,');
        Observer.Verify();
    end;
}
