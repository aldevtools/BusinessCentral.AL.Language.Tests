// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineObjects.al
// What is pinned: a view with 10, 20, 21 or 45 rows after the filter change: the row triggers of the filter step and of First(),
//   Next() and Last() from the blank new line.
// Rule seen: the filter step runs OnAfterGetRecord for at most 20 rows; with 21 rows Last() reads the further row.
// Every test opens with OpenEdit on a view without rows. The header control then sets the view named by the number in the test name
//   (One = 1 row, Three = 3 rows, NoRow = 0 rows, Ten, R20, R21, R45). The test name is Page_Steps. 'stored' lists the rows of the
//   table at the end. Nothing = an action with an empty body; AddUpd = an action that inserts two rows of the view and calls
//   CurrPage.Update(false).
// Log: O = OnOpenPage, W:<batch> = OnNewRecord, R:<no><note> = OnAfterGetRecord, C:<no><note> = OnAfterGetCurrRecord,
//   V / v = start / end of the control's OnValidate, A:<no> / a:<no> = start / end of an action with the No. of Rec.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80118 "HFN Long Views"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFN Log";
        Observer: Codeunit "Probe Observer";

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
    procedure Rec_Ten_First_Next()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 10, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(10);
        Observer.Observe('1 10', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 10', '/0:V;v;R:F1001;R:F1002;R:F1003;R:F1004;R:F1005;R:F1006;R:F1007;R:F1008;R:F1009;R:F1010;R:F1001;');
        Observer.Expect('2 First', 'true,F1001/10:');
        Observer.Expect('3 Next', 'true,F1002/10:');
        Observer.Expect('Close', 'R:F1002;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Ten_First_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 10, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(10);
        Observer.Observe('1 10', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 10', '/0:V;v;C:F1001;C:;');
        Observer.Expect('2 First', 'true,F1001/10:C:F1001;');
        Observer.Expect('3 Next', 'true,F1002/10:C:F1002;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_R20_Last()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 20, Last, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(20);
        Observer.Observe('1 20', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 20', '/0:V;v;R:F2001;R:F2002;R:F2003;R:F2004;R:F2005;R:F2006;R:F2007;R:F2008;R:F2009;R:F2010;R:F2011;R:F2012;R:F2013;R:F2014;R:F2015;R:F2016;R:F2017;R:F2018;R:F2019;R:F2020;R:F2001;');
        Observer.Expect('2 Last', 'true,F2020/20:');
        Observer.Expect('Close', 'R:F2020;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_R21_Last()
    // CLAIM: page Rec, OpenEdit on a view without rows, then 21, Last, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Rec";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(21);
        Observer.Observe('1 21', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;');
        Observer.Expect('1 21', '/0:V;v;R:F2101;R:F2102;R:F2103;R:F2104;R:F2105;R:F2106;R:F2107;R:F2108;R:F2109;R:F2110;R:F2111;R:F2112;R:F2113;R:F2114;R:F2115;R:F2116;R:F2117;R:F2118;R:F2119;R:F2120;R:F2101;R:F2120;R:F2121;');
        Observer.Expect('2 Last', 'true,F2121/21:');
        Observer.Expect('Close', 'R:F2121;');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_R21_Last()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 21, Last, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(21);
        Observer.Observe('1 21', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 21', '/0:V;v;C:F2101;C:;');
        Observer.Expect('2 Last', 'true,F2121/21:C:;C:;C:F2121;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_R20_First_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 20, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(20);
        Observer.Observe('1 20', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 20', '/0:V;v;C:F2001;C:;');
        Observer.Expect('2 First', 'true,F2001/20:C:F2001;');
        Observer.Expect('3 Next', 'true,F2002/20:C:F2002;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_R45_First_Next()
    // CLAIM: page Curr, OpenEdit on a view without rows, then 45, First, Next, Close: the row the page shows and the triggers of each step.
    var
        P: TestPage "HFN Curr";
        Moved: Boolean;
    begin
        InitializeLongBatches();
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(45);
        Observer.Observe('1 45', P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + '/' + P.RowBatchCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '/0:O;C:;C:;');
        Observer.Expect('1 45', 'F4501/45:V;v;C:F4501;');
        Observer.Expect('2 First', 'true,F4501/45:');
        Observer.Expect('3 Next', 'true,F4502/45:C:F4502;');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;
}
