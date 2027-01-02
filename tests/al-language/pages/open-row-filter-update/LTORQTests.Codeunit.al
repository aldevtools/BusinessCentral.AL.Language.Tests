// A header control's filter with CurrPage.Update(false) on a List: which row the page shows afterwards.
// The row is the one the page stood on, else the next one, else the previous one, else none, for every trigger set,
// after a Rec.Get in OnOpenPage, after a GoToKey and after a CurrPage.Editable call.
// The compared text is `row at open > row after GoToKey > row after the filter`; `0` = no row. Rows 1 to 8, Batch = No.
// Test names: <triggers>_<row of Rec.Get>_<row of GoToKey, 0 = none>_<filter>; filter Keep, Next (drops the row, rows
// follow), Prev (only rows before stay), Empty. Triggers NR = OnNewRecord + OnAfterGetRecord, RC = OnAfterGetRecord +
// OnAfterGetCurrRecord, All, None, N = OnNewRecord alone.
// Last_*: the filter leaves the last row of the view as the shown row; counts OnAfterGetRecord calls during the refresh.
// Not measured: more than one Rec.Get or GoToKey, other page kinds than List and a modal Worksheet on a temporary table.

codeunit 79904 "LT ORQ Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORQ Log";

    local procedure Insert(Count: Integer)
    var
        Row: Record "LT ORS Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := I;
            Row.Batch := I;
            Row.Insert();
        end;
        Commit();
    end;

    local procedure NR(At: Integer; Go: Integer; Expr: Text; Expected: Text)
    var
        P: TestPage "LT ORQ NewGet";
        S: Text;
    begin
        Insert(8);
        Log.Reset(Expr, At, 0);
        P.OpenEdit();
        S := P.NoCtl.Value();
        if Go > 0 then
            P.GoToKey(Go);
        S += '>' + P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual(Expected, S, 'shown rows');
    end;

    local procedure RC(At: Integer; Go: Integer; Expr: Text; Expected: Text)
    var
        P: TestPage "LT ORQ GetCurr";
        S: Text;
    begin
        Insert(8);
        Log.Reset(Expr, At, 0);
        P.OpenEdit();
        S := P.NoCtl.Value();
        if Go > 0 then
            P.GoToKey(Go);
        S += '>' + P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual(Expected, S, 'shown rows');
    end;

    local procedure All(At: Integer; Go: Integer; Expr: Text; Expected: Text)
    var
        P: TestPage "LT ORQ All";
        S: Text;
    begin
        Insert(8);
        Log.Reset(Expr, At, 0);
        P.OpenEdit();
        S := P.NoCtl.Value();
        if Go > 0 then
            P.GoToKey(Go);
        S += '>' + P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual(Expected, S, 'shown rows');
    end;

    local procedure NoTrg(At: Integer; Go: Integer; Edit: Integer; Expr: Text; Expected: Text)
    var
        P: TestPage "LT ORQ None";
        S: Text;
    begin
        Insert(8);
        Log.Reset(Expr, At, Edit);
        P.OpenEdit();
        S := P.NoCtl.Value();
        if Go > 0 then
            P.GoToKey(Go);
        S += '>' + P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual(Expected, S, 'shown rows');
    end;

    local procedure NewOnly(At: Integer; Go: Integer; Edit: Integer; Expr: Text; Expected: Text)
    var
        P: TestPage "LT ORQ New";
        S: Text;
    begin
        Insert(8);
        Log.Reset(Expr, At, Edit);
        P.OpenEdit();
        S := P.NoCtl.Value();
        if Go > 0 then
            P.GoToKey(Go);
        S += '>' + P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual(Expected, S, 'shown rows');
    end;

    [Test] procedure NR_3_1_Keep() begin NR(3, 1, '<>7', '3>1>1'); end;
    [Test] procedure NR_3_1_Next() begin NR(3, 1, '<>1', '3>1>2'); end;
    [Test] procedure NR_3_1_Empty() begin NR(3, 1, '0', '3>1>0'); end;
    [Test] procedure NR_3_5_Keep() begin NR(3, 5, '<>7', '3>5>5'); end;
    [Test] procedure NR_3_5_Next() begin NR(3, 5, '<>5', '3>5>6'); end;
    [Test] procedure NR_3_5_Prev() begin NR(3, 5, '..4', '3>5>4'); end;
    [Test] procedure NR_3_5_Empty() begin NR(3, 5, '0', '3>5>0'); end;
    [Test] procedure RC_3_1_Keep() begin RC(3, 1, '<>7', '3>1>1'); end;
    [Test] procedure RC_3_1_Next() begin RC(3, 1, '<>1', '3>1>2'); end;
    [Test] procedure RC_3_1_Empty() begin RC(3, 1, '0', '3>1>0'); end;
    [Test] procedure RC_3_5_Keep() begin RC(3, 5, '<>7', '3>5>5'); end;
    [Test] procedure RC_3_5_Next() begin RC(3, 5, '<>5', '3>5>6'); end;
    [Test] procedure RC_3_5_Prev() begin RC(3, 5, '..4', '3>5>4'); end;
    [Test] procedure RC_3_5_Empty() begin RC(3, 5, '0', '3>5>0'); end;
    [Test] procedure All_3_1_Keep() begin All(3, 1, '<>7', '3>1>1'); end;
    [Test] procedure All_3_1_Next() begin All(3, 1, '<>1', '3>1>2'); end;
    [Test] procedure All_3_1_Empty() begin All(3, 1, '0', '3>1>0'); end;
    [Test] procedure All_3_5_Keep() begin All(3, 5, '<>7', '3>5>5'); end;
    [Test] procedure All_3_5_Next() begin All(3, 5, '<>5', '3>5>6'); end;
    [Test] procedure All_3_5_Prev() begin All(3, 5, '..4', '3>5>4'); end;
    [Test] procedure All_3_5_Empty() begin All(3, 5, '0', '3>5>0'); end;
    [Test] procedure None_3_0_Empty() begin NoTrg(3, 0, 0, '0', '3>3>0'); end;
    [Test] procedure None_3_5_Empty() begin NoTrg(3, 5, 0, '0', '3>5>0'); end;
    [Test] procedure N_3_0_Empty() begin NewOnly(3, 0, 0, '0', '3>3>0'); end;
    [Test] procedure N_3_5_Empty() begin NewOnly(3, 5, 0, '0', '3>5>0'); end;
    [Test] procedure EditableTrue_N_Keep() begin NewOnly(0, 0, 1, '<>7', '1>1>1'); end;
    [Test] procedure EditableTrue_N_Empty() begin NewOnly(0, 0, 1, '0', '1>1>0'); end;
    [Test] procedure EditableTrue_None_Empty() begin NoTrg(0, 0, 1, '0', '1>1>0'); end;
    // On a page set not editable the empty view shows a blank value, not 0.
    [Test] procedure EditableFalse_None_Empty() begin NoTrg(0, 0, 2, '0', '1>1>'); end;

    [Test]
    procedure EditableFalse_All_Empty()
    var
        P: TestPage "LT ORQ All";
        S: Text;
    begin
        Insert(8);
        Log.Reset('0', 0, 2);
        P.OpenEdit();
        S := P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual('1>|', S + '|' + Log.GetCalls(), 'shown rows and triggers during the refresh');
    end;

    local procedure Last(Count: Integer; At: Integer; Expr: Text; Expected: Text)
    var
        P: TestPage "LT ORQ Get";
        S: Text;
    begin
        Insert(Count);
        Log.Reset(Expr, At, 0);
        P.OpenEdit();
        S := P.NoCtl.Value();
        P.SelCtl.SetValue(1);
        Log.Stop();
        S += '>' + P.NoCtl.Value();
        Assert.AreEqual(Expected, S + '|' + Log.GetReads(), 'shown rows and rows read');
    end;

    // The dropped row is in the middle: rows 1..At-1 and the last row stay.
    [Test] procedure Last_31_Middle() begin Last(31, 15, '..14|31', '15>31|15 rows read, lowest 1'); end;
    [Test] procedure Last_60_Middle() begin Last(60, 30, '..29|60', '30>60|21 rows read, lowest 10'); end;
    // The dropped row is the one before the last row: every other row stays.
    [Test] procedure Last_31_BeforeLast() begin Last(31, 30, '<>30', '30>31|32 rows read, lowest 1'); end;
    [Test] procedure Last_60_BeforeLast() begin Last(60, 59, '<>59', '59>60|63 rows read, lowest 1'); end;
}
