// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineAgainObjects.al
// What is pinned: a header filter on the blank new line, followed by the same filter again, by a header field without a filter, by a
//   filter removed twice, by CurrPage.SaveRecord() or CurrPage.Update(true), or by an action that inserts rows.
// Every test opens with OpenEdit on a view without rows. The test name is Page_Steps. Three, One, NoRow = the header control that
//   filters is set to 3, 1 or 5 (3 rows, 1 row, 0 rows). Plain / PlainV = a header field without / with an empty OnValidate is set.
//   Clear removes the filter, Upd calls CurrPage.Update(false) alone, Save3 = filter 3 with SaveRecord, UpdT3 = filter 3 with
//   Update(true). Nothing, AddFirst, AddFirstUpd, AddTwo = actions. 'stored' lists the rows of the table at the end.
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord, V / v = start / end of
//   the control's OnValidate, A:<no> / a:<no> = start / end of an action with the No. of Rec.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80121 "HFA Triggers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFA Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "HFA Row";
        I: Integer;
    begin
        Row.DeleteAll();
        Log.AddRow('A1', 1);
        for I := 1 to 3 do begin
            Log.AddRow('B' + Format(I), 3);
            Log.AddRow('C' + Format(I), 9);
        end;
        Log.Take();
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

    [Test]
    procedure Curr_Three_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Three_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Three, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('3 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Three_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('3 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Upd()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Upd', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Three_One()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Three, One, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('3 One', '/0:V;v;C:A1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Plain()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Plain, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Plain_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Plain_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Plain, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Next', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Plain_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Plain_One_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Plain, One, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 One', '/0:V;v;C:A1;C:;');
        Observer.Expect('4 First', 'true,A1/1:C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Plain_Nothing()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Plain, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Nothing', '/0:A:;a:;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_PlainV_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, PlainV, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 PlainV', '/0:V;v;');
        Observer.Expect('3 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_PlainV_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, PlainV, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 PlainV', '/0:V;v;');
        Observer.Expect('3 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_First_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, First, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Three', 'B1/3:V;v;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_First_Plain_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, First, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('3 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Plain', 'B1/3:');
        Observer.Expect('4 Three', 'B1/3:V;v;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_NoRow()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_Upd()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Upd', '/0:V;v;C:;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_Plain_NoRow()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, Plain, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('3 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_Plain_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_Plain_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 First', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_AddFirst()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddFirst', '/0:A:;a:;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_AddFirst_First()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, AddFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddFirst', '/0:A:;a:;C:A0;C:;');
        Observer.Expect('3 First', 'true,A0/5:C:A0;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_AddFirstUpd()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, AddFirstUpd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('2 AddFirstUpd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddFirstUpd', '/0:A:;a:;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NoRow_AddTwo()
    // CLAIM: page Curr, OpenEdit on a view without rows, then NoRow, AddTwo, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddTwo.Invoke();
        Observer.Observe('2 AddTwo', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddTwo', '/0:A:;a:;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,A9=5,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_AddFirst()
    // CLAIM: page Curr, OpenEdit on a view without rows, then AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('1 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 AddFirst', '/0:A:;a:;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=0,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Clear_Clear()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Clear, Clear, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('3 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Clear', '/0:V;v;C:B1;C:;');
        Observer.Expect('3 Clear', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Clear_Upd()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Clear, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('3 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Clear', '/0:V;v;C:B1;C:;');
        Observer.Expect('3 Upd', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_One_Three_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, One, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 One', '/0:V;v;C:A1;C:;');
        Observer.Expect('3 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('4 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Three_Nothing_Three()
    // CLAIM: page Curr, OpenEdit on a view without rows, then Three, Nothing, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Curr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('2 Nothing', '/0:A:;a:;C:B1;C:;');
        Observer.Expect('3 Three', '/0:V;v;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Three_First()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Three, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Three', '/3:V;v;W:3;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Three_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Three', '/3:V;v;W:3;');
        Observer.Expect('3 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Upd()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Upd', '/8:V;v;W:8;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Three_One()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Three, One, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Three', '/3:V;v;W:3;');
        Observer.Expect('3 One', '/1:V;v;W:1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Plain()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Plain, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Plain_First()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Plain_Next()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Plain, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 Next', 'false,/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Plain_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Plain_One_First()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Plain, One, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 One', '/1:V;v;W:1;');
        Observer.Expect('4 First', 'true,A1/1:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Plain_Nothing()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Plain, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 Nothing', '/3:A:;a:;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_PlainV_First()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, PlainV, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 PlainV', '/3:V;v;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_PlainV_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, PlainV, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 PlainV', '/3:V;v;');
        Observer.Expect('3 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_First_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, First, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Three', 'B1/3:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_First_Plain_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, First, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('3 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Plain', 'B1/3:');
        Observer.Expect('4 Three', 'B1/3:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_NoRow()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_Upd()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 Upd', '/8:V;v;W:8;W:8;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_Plain_NoRow()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, Plain, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('3 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 Plain', '/5:');
        Observer.Expect('3 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_Plain_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 Plain', '/5:');
        Observer.Expect('3 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_Plain_First()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 Plain', '/5:');
        Observer.Expect('3 First', 'false,/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_AddFirst()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 AddFirst', '/5:A:;a:;W:5;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_AddFirst_First()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, AddFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 AddFirst', '/5:A:;a:;W:5;');
        Observer.Expect('3 First', 'true,A0/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_AddFirstUpd()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, AddFirstUpd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('2 AddFirstUpd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 AddFirstUpd', '/5:A:;a:;W:5;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_NoRow_AddTwo()
    // CLAIM: page New, OpenEdit on a view without rows, then NoRow, AddTwo, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddTwo.Invoke();
        Observer.Observe('2 AddTwo', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;W:5;');
        Observer.Expect('2 AddTwo', '/5:A:;a:;W:5;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,A9=5,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_AddFirst()
    // CLAIM: page New, OpenEdit on a view without rows, then AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('1 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 AddFirst', '/0:A:;a:;W:0;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=0,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Clear_Clear()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Clear, Clear, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('3 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Clear', '/0:V;v;W:0;');
        Observer.Expect('3 Clear', '/0:V;v;W:0;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Clear_Upd()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Clear, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('3 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Clear', '/0:V;v;W:0;');
        Observer.Expect('3 Upd', '/8:V;v;W:8;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_One_Three_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, One, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 One', '/1:V;v;W:1;');
        Observer.Expect('3 Three', '/3:V;v;W:3;');
        Observer.Expect('4 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure New_Three_Nothing_Three()
    // CLAIM: page New, OpenEdit on a view without rows, then Three, Nothing, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA New";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;W:0;');
        Observer.Expect('1 Three', '/3:V;v;W:3;');
        Observer.Expect('2 Nothing', '/3:A:;a:;W:3;');
        Observer.Expect('3 Three', '/3:V;v;W:3;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Three_First()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Three, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Three_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('3 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Upd()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Upd', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Three_One()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Three, One, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('3 One', '/0:V;v;R:A1;R:A1;C:A1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Plain()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Plain, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Plain_First()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Plain_Next()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Plain, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Next', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Plain_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Plain_One_First()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Plain, One, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 One', '/0:V;v;R:A1;R:A1;C:A1;C:;');
        Observer.Expect('4 First', 'true,A1/1:R:A1;R:A1;C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Plain_Nothing()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Plain, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Nothing', '/0:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_PlainV_First()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, PlainV, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 PlainV', '/0:V;v;');
        Observer.Expect('3 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_PlainV_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, PlainV, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 PlainV', '/0:V;v;');
        Observer.Expect('3 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_First_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, First, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('3 Three', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_First_Plain_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, First, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('3 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 First', 'true,B1/3:R:B1;R:B1;C:B1;');
        Observer.Expect('3 Plain', 'B1/3:');
        Observer.Expect('4 Three', 'B1/3:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_NoRow()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_Upd()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Upd', '/0:V;v;C:;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_Plain_NoRow()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, Plain, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('3 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_Plain_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_Plain_First()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 First', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_AddFirst()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddFirst', '/0:A:;a:;R:A0;R:A0;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_AddFirst_First()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, AddFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddFirst', '/0:A:;a:;R:A0;R:A0;C:A0;C:;');
        Observer.Expect('3 First', 'true,A0/5:R:A0;R:A0;C:A0;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_AddFirstUpd()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, AddFirstUpd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('2 AddFirstUpd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddFirstUpd', '/0:A:;a:;R:A0;R:A0;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_NoRow_AddTwo()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then NoRow, AddTwo, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddTwo.Invoke();
        Observer.Observe('2 AddTwo', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 NoRow', '/0:V;v;C:;C:;');
        Observer.Expect('2 AddTwo', '/0:A:;a:;R:A0;R:A9;R:A0;R:A0;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,A9=5,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_AddFirst()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('1 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 AddFirst', '/0:A:;a:;R:A0;R:A0;C:A0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=0,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Clear_Clear()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Clear, Clear, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('3 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Clear', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:C1;R:C2;R:C3;R:B1;R:A1;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('3 Clear', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:C1;R:C2;R:C3;R:B1;R:A1;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Clear_Upd()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Clear, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('3 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Clear', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:C1;R:C2;R:C3;R:B1;R:A1;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('3 Upd', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:C1;R:C2;R:C3;R:B1;R:A1;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_One_Three_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, One, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 One', '/0:V;v;R:A1;R:A1;C:A1;C:;');
        Observer.Expect('3 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('4 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure RecCurr_Three_Nothing_Three()
    // CLAIM: page RecCurr, OpenEdit on a view without rows, then Three, Nothing, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA RecCurr";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 Three', '/0:V;v;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('2 Nothing', '/0:R:;A:;a:;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('3 Three', '/0:V;v;R:B1;R:B1;R:B2;R:B3;R:B1;R:B1;C:B1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Three_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Three, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('3 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Three_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('3 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Upd()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Upd', '/8:V;v;C:B1;W:8;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Three_One()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Three, One, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('3 One', '/1:V;v;C:A1;W:1;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Plain()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Plain, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Plain_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Plain_Next()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Plain, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 Next', 'false,/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Plain_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Plain_One_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Plain, One, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 One', '/1:V;v;C:A1;W:1;C:;');
        Observer.Expect('4 First', 'true,A1/1:C:A1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Plain_Nothing()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Plain, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Plain', '/3:');
        Observer.Expect('3 Nothing', '/3:A:;a:;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_PlainV_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, PlainV, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 PlainV', '/3:V;v;');
        Observer.Expect('3 First', 'true,B1/3:C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_PlainV_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, PlainV, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 PlainV', '/3:V;v;');
        Observer.Expect('3 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_First_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, First, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Three', 'B1/3:V;v;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_First_Plain_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, First, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('3 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 First', 'true,B1/3:C:B1;');
        Observer.Expect('3 Plain', 'B1/3:');
        Observer.Expect('4 Three', 'B1/3:V;v;C:B1;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_NoRow()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_Upd()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 Upd', '/8:V;v;W:8;C:;W:8;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_Plain_NoRow()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, Plain, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('3 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 Plain', '/5:');
        Observer.Expect('3 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_Plain_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 Plain', '/5:');
        Observer.Expect('3 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_Plain_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 Plain', '/5:');
        Observer.Expect('3 First', 'false,/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_AddFirst()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 AddFirst', '/5:A:;a:;C:A0;W:5;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_AddFirst_First()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, AddFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 AddFirst', '/5:A:;a:;C:A0;W:5;C:;');
        Observer.Expect('3 First', 'true,A0/5:C:A0;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_AddFirstUpd()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, AddFirstUpd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('2 AddFirstUpd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 AddFirstUpd', '/5:A:;a:;C:A0;W:5;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_NoRow_AddTwo()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then NoRow, AddTwo, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddTwo.Invoke();
        Observer.Observe('2 AddTwo', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 NoRow', '/5:V;v;W:5;C:;W:5;C:;');
        Observer.Expect('2 AddTwo', '/5:A:;a:;C:A0;W:5;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,A9=5,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_AddFirst()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('1 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 AddFirst', '/0:A:;a:;C:A0;W:0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=0,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Clear_Clear()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Clear, Clear, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('3 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Clear', '/0:V;v;C:B1;W:0;C:;');
        Observer.Expect('3 Clear', '/0:V;v;C:B1;W:0;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Clear_Upd()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Clear, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('3 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Clear', '/0:V;v;C:B1;W:0;C:;');
        Observer.Expect('3 Upd', '/8:V;v;C:B1;W:8;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_One_Three_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, One, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 One', '/1:V;v;C:A1;W:1;C:;');
        Observer.Expect('3 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('4 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure CurrNew_Three_Nothing_Three()
    // CLAIM: page CurrNew, OpenEdit on a view without rows, then Three, Nothing, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA CurrNew";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;W:0;C:;W:0;C:;');
        Observer.Expect('1 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('2 Nothing', '/3:A:;a:;C:B1;W:3;C:;');
        Observer.Expect('3 Three', '/3:V;v;C:B1;W:3;C:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Three_First()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Three, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Three', '/0:V;v;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Three_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Three', '/0:V;v;');
        Observer.Expect('3 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Upd()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Upd', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Three_One()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Three, One, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('2 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Three', '/0:V;v;');
        Observer.Expect('3 One', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Plain()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Plain, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Plain_First()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Plain_Next()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Plain, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Next', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Plain_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Plain_One_First()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Plain, One, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('3 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 One', '/0:V;v;');
        Observer.Expect('4 First', 'true,A1/1:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Plain_Nothing()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Plain, Nothing, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Nothing', '/0:A:;a:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_PlainV_First()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, PlainV, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 PlainV', '/0:V;v;');
        Observer.Expect('3 First', 'true,B1/3:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_PlainV_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, PlainV, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainVCtl.SetValue(7);
        Observer.Observe('2 PlainV', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 PlainV', '/0:V;v;');
        Observer.Expect('3 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_First_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, First, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Three', 'B1/3:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_First_Plain_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, First, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('3 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 First', 'true,B1/3:');
        Observer.Expect('3 Plain', 'B1/3:');
        Observer.Expect('4 Three', 'B1/3:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_NoRow()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('2 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 NoRow', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_Upd()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('2 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 Upd', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_Plain_NoRow()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, Plain, NoRow, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('3 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 NoRow', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_Plain_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, Plain, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_Plain_First()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, Plain, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.PlainCtl.SetValue(7);
        Observer.Observe('2 Plain', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 Plain', '/0:');
        Observer.Expect('3 First', 'false,/0:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_AddFirst()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 AddFirst', '/0:A:;a:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_AddFirst_First()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, AddFirst, First, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('2 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 AddFirst', '/0:A:;a:;');
        Observer.Expect('3 First', 'true,A0/5:');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_AddFirstUpd()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, AddFirstUpd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirstUpd.Invoke();
        Observer.Observe('2 AddFirstUpd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 AddFirstUpd', '/0:A:;a:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_NoRow_AddTwo()
    // CLAIM: page Bare, OpenEdit on a view without rows, then NoRow, AddTwo, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(5);
        Observer.Observe('1 NoRow', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddTwo.Invoke();
        Observer.Observe('2 AddTwo', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 NoRow', '/0:V;v;');
        Observer.Expect('2 AddTwo', '/0:A:;a:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=5,A1=1,A9=5,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_AddFirst()
    // CLAIM: page Bare, OpenEdit on a view without rows, then AddFirst, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.AddFirst.Invoke();
        Observer.Observe('1 AddFirst', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 AddFirst', '/0:A:;a:;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A0=0,A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Clear_Clear()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Clear, Clear, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('3 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Clear', '/0:V;v;');
        Observer.Expect('3 Clear', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Clear_Upd()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Clear, Upd, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(0);
        Observer.Observe('2 Clear', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.UpdCtl.SetValue(8);
        Observer.Observe('3 Upd', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Clear', '/0:V;v;');
        Observer.Expect('3 Upd', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_One_Three_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, One, Three, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 One', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('4 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 One', '/0:V;v;');
        Observer.Expect('3 Three', '/0:V;v;');
        Observer.Expect('4 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_Three_Nothing_Three()
    // CLAIM: page Bare, OpenEdit on a view without rows, then Three, Nothing, Three, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFA Bare";
        Moved: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('1 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(3);
        Observer.Observe('3 Three', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 Three', '/0:V;v;');
        Observer.Expect('2 Nothing', '/0:A:;a:;');
        Observer.Expect('3 Three', '/0:V;v;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,C1=9,C2=9,C3=9,');
        Observer.Verify();
    end;
}
