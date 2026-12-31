// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427CloseEdgePages.al and R12427CloseEdgeList.al
// Probe: al-runner issues 12427 and 12428, shapes next to the rule "an open page reads its row again": how the other page
//   writes (RecordRef, table OnValidate, lookup, drilldown, AssistEdit, a modal page, a failing action), which page
//   holds the row (trapped, ListPlus, Worksheet, a page on a new row, a typed value with OnModifyRecord, an extended page).
//   Each test asserts one string: the page's values, and after e= the row triggers that ran since the event
//   (F(Which) OnFindRecord, G OnAfterGetRecord, C OnAfterGetCurrRecord, M OnModifyRecord, p = part, x = extension).
//   Also the row gone from the page's view (the value is then read in a TryFunction, so the log shows also when the page
//   is closed), and the pages a test method leaves open.
// Result: as each expected string says: a Card closes or follows the rename, a list moves to another row.
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: View() on a Worksheet, which raises a NullReferenceException on BC 28.5; a list whose last row is gone;
//   Next and First after a list moved; how long BC keeps a page of a local variable alive beyond the next write.
// BC versions: 27, 28, 29

codeunit 86482 "RN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RN Log";
        Change: Codeunit "RN Change";
        Held: TestPage "RN Card";

    local procedure Init()
    var
        Row: Record "RN Row";
        Line: Record "RN Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Kind := 'A';
        Row.Insert();
        Row."No." := 'Y';
        Row.Txt := 'yold';
        Row.Insert();
        Line.Owner := 'W';
        Line."Line No." := 1;
        Line.Insert();
        Commit();
        Log.Take();
    end;

    local procedure Check(Got: Text; Want: Text)
    begin
        Assert.AreEqual(Want, Got, 'observed on real BC');
    end;

    local procedure Card(var P: TestPage "RN Card"): Text
    begin
        exit(StrSubstNo('%1,%2,%3', P."No.".Value(), P.Txt.Value(), P.Fn.Value()));
    end;

    local procedure OpenCard(var P: TestPage "RN Card"; var W: TestPage "RN Writer")
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
    end;

    [Test]
    procedure RecordRefWrite()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Ref.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,ref,f:ref e=F(=) GX CX');
    end;

    [Test]
    procedure OtherRowInserted()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Ins.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure ActionFailsAfterCommit()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        asserterror W.Fail.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure TrappedPageShows()
    var
        Row: Record "RN Row";
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        Row.Get('X');
        P.Trap();
        Page.Run(Page::"RN Card", Row);
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,var,f:var e=F(=) GX CX');
    end;

    [Test]
    procedure TrappedPageWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.Trap();
        Page.Run(Page::"RN Writer");
        Log.Take();
        W.PutX.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,var,f:var e=F(=) GX CX');
    end;

    [Test]
    procedure TableOnValidateWrites()
    var
        P: TestPage "RN Card";
        Q: TestPage "RN Card";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Q.OpenEdit();
        Q.Last();
        Log.Take();
        Q.Note.SetValue('table');
        Check(Card(P) + ' e=' + Log.Take(), 'X,tval,f:tval e=F(=) GX CX');
    end;

    [Test]
    procedure LookupWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Hit.Lookup();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure DrillDownWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Hit.Drilldown();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure AssistEditWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Hit.AssistEdit();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure PageOnNewRecord()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        P.New();
        Log.Take();
        W.PutX.Invoke();
        Check(P."No.".Value() + ',' + P.Txt.Value() + ' e=' + Log.Take(), ', e=GX F(=) GX CX');
    end;

    [Test]
    [HandlerFunctions('DialogHandler')]
    procedure ModalPageOfActionWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Modal.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,modal,f:modal e=F(=) GX CX in:modal');
    end;

    [ModalPageHandler]
    procedure DialogHandler(var D: TestPage "RN Dialog")
    var
        Row: Record "RN Row";
    begin
        D.Pick.SetValue('x');
        Row.Get('X');
        Log.Add('in:' + Row.Txt);
        D.OK().Invoke();
    end;

    [Test]
    procedure ListPlus_View()
    var
        P: TestPage "RN ListPlus";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Change.Txt('X', 'code');
        Log.Take();
        P.View().Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'code e=GX CX');
    end;

    [Test]
    procedure ListPlus_OtherPageWrites()
    var
        P: TestPage "RN ListPlus";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'var e=GX CX');
    end;

    [Test]
    procedure Worksheet_OtherPageWrites()
    var
        P: TestPage "RN Worksheet";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'var e=GX CX');
    end;

    [Test]
    procedure Typed_OnModifyRecord_View()
    var
        P: TestPage "RN Modify Card";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Note.SetValue('typed');
        Log.Take();
        P.View().Invoke();
        Check(P.Note.Value() + ' e=' + Log.Take(), 'typed e=MX GX CX');
    end;

    [Test]
    procedure Typed_OnModifyRecord_OtherAction()
    var
        P: TestPage "RN Modify Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        P.Note.SetValue('typed');
        Log.Take();
        W.Ins.Invoke();
        Check(P.Note.Value() + ' e=' + Log.Take(), 'typed e=MX');
    end;

    [Test]
    procedure DocWithoutLines_View()
    var
        P: TestPage "RN Doc";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Change.Txt('X', 'code');
        Log.Take();
        P.View().Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'code e=pC0 GX CX');
    end;

    [Test]
    procedure ExtensionTriggers_View_RowUnchanged()
    var
        P: TestPage "RN Extended";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Take();
        P.View().Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'old e=xGX xCX');
    end;

    [Test]
    procedure WriterTwice()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Ref.Invoke();
        W.PutX.Invoke();
        W.PutX.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,var,f:var e=F(=) GX CX F(=) GX CX');
    end;

    // The row the page would read again is gone from the page's view: deleted, renamed, inserted before it, moved out
    // of a filter, or OnFindRecord answers another row.

    [TryFunction]
    local procedure TryGoneCard(var P: TestPage "RN Card"; var T: Text)
    begin
        T := P."No.".Value() + ',' + P.Txt.Value();
    end;

    local procedure GoneCard(var P: TestPage "RN Card") T: Text
    begin
        if not TryGoneCard(P, T) then
            T := GetLastErrorText();
        T += ' e=' + Log.Take();
    end;

    [TryFunction]
    local procedure TryFiltered(var P: TestPage "RN Filtered"; var T: Text)
    begin
        T := P."No.".Value() + ',' + P.Txt.Value();
    end;

    local procedure Filtered(var P: TestPage "RN Filtered") T: Text
    begin
        if not TryFiltered(P, T) then
            T := GetLastErrorText();
        T += ' e=' + Log.Take();
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "RN List"; var T: Text)
    begin
        T := P."No.".Value() + ',' + P.Txt.Value();
    end;

    local procedure List(var P: TestPage "RN List") T: Text
    begin
        if not TryList(P, T) then
            T := GetLastErrorText();
        T += ' e=' + Log.Take();
    end;

    [TryFunction]
    local procedure TryJump(var P: TestPage "RN Jump"; var T: Text)
    begin
        T := P."No.".Value() + ',' + P.Txt.Value();
    end;

    local procedure Jump(var P: TestPage "RN Jump") T: Text
    begin
        if not TryJump(P, T) then
            T := GetLastErrorText();
        T += ' e=' + Log.Take();
    end;

    [Test]
    procedure RowDeleted()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.Del.Invoke();
        Check(GoneCard(P), 'The TestPage is not open. e=');
    end;

    [Test]
    procedure RowRenamed()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.Ren.Invoke();
        Check(GoneCard(P), 'X2,old e=GX2 F(=) GX2 CX2');
    end;

    [Test]
    procedure RowLeavesTableView()
    var
        P: TestPage "RN Filtered";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.Out.Invoke();
        Check(Filtered(P), 'The TestPage is not open. e=Q Z');
    end;

    [Test]
    procedure RowLeftView_ThenClose()
    var
        P: TestPage "RN Filtered";
        W: TestPage "RN Writer";
        T: Text;
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        W.Out.Invoke();
        Log.Take();
        asserterror P.Close();
        T := GetLastErrorText();
        P.OpenEdit();
        Check(T + ' e=' + Log.Take(), 'The TestPage is not open. e=GX CX');
    end;

    [Test]
    procedure RowLeavesTestFilter()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        P.Filter.SetFilter(Txt, 'old');
        P.First();
        Log.Take();
        W.PutX.Invoke();
        Check(GoneCard(P), 'The TestPage is not open. e=F(=)');
    end;

    [Test]
    procedure View_RowLeftTableView()
    var
        P: TestPage "RN Filtered";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Change.Kind('X', 'B');
        Log.Take();
        P.View().Invoke();
        Check(Filtered(P), 'The TestPage is not open. e=Q Z');
    end;

    [Test]
    procedure View_RowDeleted()
    var
        Row: Record "RN Row";
        P: TestPage "RN Card";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X');
        Row.Delete();
        Log.Take();
        P.View().Invoke();
        Check(GoneCard(P), 'The TestPage is not open. e=F(=)');
    end;

    [Test]
    procedure View_RowRenamed()
    var
        Row: Record "RN Row";
        P: TestPage "RN Card";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X');
        Row.Rename('X2');
        Log.Take();
        P.View().Invoke();
        Check(GoneCard(P), 'The TestPage is not open. e=F(=)');
    end;

    [Test]
    procedure View_OnFindRecordMoves()
    var
        P: TestPage "RN Jump";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Change.Txt('X', 'code');
        Log.Take();
        P.View().Invoke();
        Check(Jump(P), 'The TestPage is not open. e=F(=) GY CY');
    end;

    [Test]
    procedure OnFindRecordMoves()
    var
        P: TestPage "RN Jump";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(Jump(P), 'The TestPage is not open. e=F(=) GY CY');
    end;

    local procedure OpenList(var P: TestPage "RN List"; var W: TestPage "RN Writer")
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
    end;

    [Test]
    procedure List_RowDeleted()
    var
        P: TestPage "RN List";
        W: TestPage "RN Writer";
    begin
        OpenList(P, W);
        W.Del.Invoke();
        Check(List(P), 'Y,yold e=GY F(=) GY CY');
    end;

    [Test]
    procedure List_RowRenamed()
    var
        P: TestPage "RN List";
        W: TestPage "RN Writer";
    begin
        OpenList(P, W);
        W.Ren.Invoke();
        Check(List(P), 'X2,old e=GX2 F(=) GX2 CX2');
    end;

    [Test]
    procedure List_RowInserted()
    var
        P: TestPage "RN List";
        W: TestPage "RN Writer";
    begin
        OpenList(P, W);
        W.Ins.Invoke();
        Check(List(P), 'X,old e=GW F(=) GW CW');
    end;

    [Test]
    procedure List_RowLeavesTestFilter()
    var
        P: TestPage "RN List";
        W: TestPage "RN Writer";
    begin
        OpenList(P, W);
        P.Filter.SetFilter(Txt, '*old');
        P.First();
        Log.Take();
        W.PutX.Invoke();
        Check(List(P), 'Y,yold e=F(=) GY F(=) GY CY');
    end;

    [Test]
    procedure List_OnlyRowLeavesTestFilter()
    var
        P: TestPage "RN List";
        W: TestPage "RN Writer";
    begin
        OpenList(P, W);
        P.Filter.SetFilter(Txt, 'old');
        P.First();
        Log.Take();
        W.PutX.Invoke();
        Check(List(P), ', e=F(=) C');
    end;

    [Test]
    procedure List_View_RowDeleted()
    var
        Row: Record "RN Row";
        P: TestPage "RN List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X');
        Row.Delete();
        Log.Take();
        P.View().Invoke();
        Check(List(P), 'Y,yold e=F(=) GY F(=) GY CY');
    end;

    [Test]
    procedure List_View_RowLeftTestFilter()
    var
        P: TestPage "RN List";
    begin
        Init();
        P.OpenEdit();
        P.Filter.SetFilter(Txt, '*old');
        P.First();
        Change.Txt('X', 'code');
        Log.Take();
        P.View().Invoke();
        Check(List(P), 'Y,yold e=F(=) GY F(=) GY CY');
    end;

    [Test]
    procedure Doc_LineDeleted()
    var
        Line: Record "RN Line";
        P: TestPage "RN Doc";
        W: TestPage "RN Writer";
        T: Text;
    begin
        Init();
        Line.Owner := 'X';
        Line."Line No." := 1;
        Line.Txt := 'l1';
        Line.Insert();
        Line."Line No." := 2;
        Line.Txt := 'l2';
        Line.Insert();
        P.OpenEdit();
        P.First();
        P.Lines.First();
        W.OpenEdit();
        Log.Take();
        W.DelLine.Invoke();
        T := P.Lines.Txt.Value();
        Check(T + ' e=' + Log.Take(), 'l2 e=pG2 pG2 pC2');
    end;

    // Pages a test method leaves open. A page of a local variable is not read after its procedure ended; a page of the
    // global variable Held opened in an earlier method is. These stay last, and the last one closes Held.

    local procedure InitOneRow()
    var
        Row: Record "RN Row";
        Line: Record "RN Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Insert();
        Line.Owner := 'W';
        Line."Line No." := 1;
        Line.Insert();
        Commit();
        Log.Take();
    end;

    local procedure LeaveCardOpen()
    var
        P: TestPage "RN Card";
    begin
        P.OpenEdit();
        P.First();
    end;

    [Test]
    procedure VariableOutOfScope()
    var
        W: TestPage "RN Writer";
    begin
        InitOneRow();
        LeaveCardOpen();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check('e=' + Log.Take(), 'e=');
    end;

    [Test]
    procedure GlobalPageA_Opens()
    begin
        InitOneRow();
        Held.OpenEdit();
        Held.First();
    end;

    [Test]
    procedure GlobalPageB_OtherMethodWrites()
    var
        W: TestPage "RN Writer";
    begin
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(Held."No.".Value() + ',' + Held.Txt.Value() + ' e=' + Log.Take(), 'X,var e=F(=) GX CX');
        Held.Close();
    end;
}
