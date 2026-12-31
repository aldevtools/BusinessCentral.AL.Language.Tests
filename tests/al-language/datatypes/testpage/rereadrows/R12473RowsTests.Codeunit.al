// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473RowsObjects.al
// Probe: al-runner pull request 12473, review round 2: which row the built-in View and Edit of a TestPage show after the
//   page's row is deleted or filtered out, which parts read again, which parts without rows run their trigger, when a page
//   event subscriber's save happens, and what GetRecord returns after a modal list.
// Traces: hR/hC = OnAfterGetRecord/OnAfterGetCurrRecord of the list, lR/lC of the ListPart, cR/cC of the CardPart,
//   "=No,line,fact" = what the list shows, Q = OnQueryClosePage.
// Not asserted: View on a card with a part of page type Card or Worksheet raised "Server page is already open." on the
//   measuring server; those pages stay as fixtures.
// Not measured: a gone row on a temporary list or on a list with OnFindRecord; page event subscriber of another app.
//   The last row deleted is in R12473GoneTests.
// Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 87471 "RVQ Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ R Log";
        Gone: Boolean;

    [Test]
    procedure A_Plain_Deleted()
    begin
        // [SCENARIO] List opened with OpenView, row deleted: View does nothing, Edit moves and the parts follow
        OpenedView(true, ByBuild(
            '=A,A1,A; EDIT hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B;',
            '=A,A1,A; EDIT hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B;'));
    end;

    [Test]
    procedure A_Plain_Filtered()
    begin
        OpenedView(false, ByBuild(
            '=A,A1,A; EDIT hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B;',
            '=A,A1,A; EDIT hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B;'));
    end;

    [Test]
    [HandlerFunctions('ModalLose')]
    procedure A_Modal_Deleted()
    begin
        Init();
        Gone := true;
        Modal(false);
        Assert.AreEqual(ByBuild(
            'hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B; Q:OK',
            'hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B; Q:OK'), Log.Get(), 'trace');
    end;

    [Test]
    [HandlerFunctions('ModalLose')]
    procedure A_Modal_Filtered()
    begin
        Init();
        Gone := false;
        Modal(false);
        Assert.AreEqual(ByBuild(
            'hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B; Q:OK',
            'hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B; Q:OK'), Log.Get(), 'trace');
    end;

    [Test]
    [HandlerFunctions('ModalLose')]
    procedure A_Lookup_Deleted()
    begin
        Init();
        Gone := true;
        Modal(true);
        Assert.AreEqual(ByBuild(
            '=A,A1,A; EDIT hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; Q:LookupCancel',
            '=A,A1,A; EDIT hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; Q:LookupCancel'), Log.Get(), 'trace');
    end;

    [Test]
    [HandlerFunctions('ModalLose')]
    procedure A_Lookup_Filtered()
    begin
        Init();
        Gone := false;
        Modal(true);
        Assert.AreEqual(ByBuild(
            '=A,A1,A; EDIT hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; Q:LookupCancel',
            '=A,A1,A; EDIT hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; Q:LookupCancel'), Log.Get(), 'trace');
    end;

    [Test]
    [HandlerFunctions('ModalKeep')]
    procedure A_Modal_Kept()
    begin
        Init();
        Modal(false);
        Assert.AreEqual('hR:A hC:A lR:A1 lC:A1 =A,A1,A; EDIT hR:A hC:A lR:A1 lC:A1 =A,A1,A; Q:OK', Log.Get(), 'trace');
    end;

    [Test]
    [HandlerFunctions('ModalChange')]
    procedure A_Modal_LineChanged()
    begin
        Init();
        Modal(false);
        Assert.AreEqual('hR:A hC:A lR:new lC:new =A,new,A; EDIT hR:A hC:A lR:new lC:new =A,new,A; Q:OK', Log.Get(), 'trace');
    end;

    [Test]
    procedure A_Open_Deleted()
    begin
        OpenedEdit(true, true, ByBuild(
            'hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B;',
            'hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B;'));
    end;

    [Test]
    procedure A_Open_Filtered()
    begin
        OpenedEdit(true, false, ByBuild(
            'hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B;',
            'hR:B hR:C hR:B hR:B hC:B lR:A1 lC:A1 lR:B1 lR:B1 lC:B1 cR:B cC:B =B,B1,B; EDIT hR:B hC:B lR:B1 lC:B1 =B,B1,B;'));
    end;

    [Test]
    procedure A_Open_LineChanged()
    begin
        OpenedEdit(false, false, 'hR:A hC:A lR:new lC:new =A,new,A; EDIT hR:A hC:A lR:new lC:new =A,new,A;');
    end;

    [Test]
    procedure A_Middle_Deleted()
    begin
        // [SCENARIO] The middle row of three goes: the list shows the row before it
        Middle(true);
    end;

    [Test]
    procedure A_Middle_Filtered()
    begin
        Middle(false);
    end;

    [Test]
    procedure A_Place_FactLines()
    var
        List: TestPage "RVQ R Fact Lines List";
    begin
        // [SCENARIO] A ListPart in the FactBox area does not read again while the list stays on its row
        Init();
        List.OpenEdit();
        Change();
        Log.Clear();
        List.View().Invoke();
        Log.Add('=' + List.Lines.Txt.Value);
        Assert.AreEqual('hC:A =A1', Log.Get(), 'trace');
    end;

    [Test]
    procedure A_Place_BodyCard()
    var
        List: TestPage "RVQ R Body Card List";
    begin
        // [SCENARIO] A CardPart in the content area reads again although the list stays on its row
        Init();
        List.OpenEdit();
        Log.Clear();
        List.View().Invoke();
        Assert.AreEqual('hC:A cR:A cC:A', Log.Get(), 'trace');
    end;

    [Test]
    procedure B_Fill_View()
    var
        Card: TestPage "RVQ R Card Fill";
        Value: Text;
    begin
        Init();
        Gone := true;
        Card.OpenEdit();
        Lose('A');
        Log.Clear();
        Card.View().Invoke();
        if not ReadFill(Card, Value) then
            Value := 'closed';
        Assert.AreEqual('F= R:A C:A=A', Log.Get() + '=' + Value, 'trace');
    end;

    [Test]
    procedure B_Fill_Edit()
    var
        Card: TestPage "RVQ R Card Fill";
        Value: Text;
    begin
        Init();
        Gone := true;
        Card.OpenView();
        Lose('A');
        Log.Clear();
        Card.Edit().Invoke();
        if not ReadFill(Card, Value) then
            Value := 'closed';
        Assert.AreEqual('F= R:A C:A=A', Log.Get() + '=' + Value, 'trace');
    end;

    [Test]
    procedure B_True_View()
    var
        Card: TestPage "RVQ R Card True";
        Value: Text;
    begin
        Init();
        Gone := true;
        Card.OpenEdit();
        Lose('A');
        Log.Clear();
        Card.View().Invoke();
        if not ReadTrue(Card, Value) then
            Value := 'closed';
        Assert.AreEqual('F= R:A C:A=A', Log.Get() + '=' + Value, 'trace');
    end;

    [Test]
    procedure B_True_Edit()
    var
        Card: TestPage "RVQ R Card True";
        Value: Text;
    begin
        Init();
        Gone := true;
        Card.OpenView();
        Lose('A');
        Log.Clear();
        Card.Edit().Invoke();
        if not ReadTrue(Card, Value) then
            Value := 'closed';
        Assert.AreEqual('F= R:A C:A=A', Log.Get() + '=' + Value, 'trace');
    end;

    [Test]
    procedure B_None_View()
    var
        Card: TestPage "RVQ R Card None";
        Value: Text;
    begin
        Init();
        Gone := true;
        Card.OpenEdit();
        Lose('A');
        Log.Clear();
        Card.View().Invoke();
        if not ReadNone(Card, Value) then
            Value := 'closed';
        Assert.AreEqual(ByBuild('Q:OK=closed', 'R:B C:B=B'), Log.Get() + '=' + Value, 'trace');
    end;

    [Test]
    procedure B_None_Edit()
    var
        Card: TestPage "RVQ R Card None";
        Value: Text;
    begin
        Init();
        Gone := true;
        Card.OpenView();
        Lose('A');
        Log.Clear();
        Card.Edit().Invoke();
        if not ReadNone(Card, Value) then
            Value := 'closed';
        Assert.AreEqual(ByBuild('Q:OK=closed', 'R:B C:B=B'), Log.Get() + '=' + Value, 'trace');
    end;

    [Test]
    procedure C_List()
    var
        Host: TestPage "RVQ R Host List";
    begin
        Init();
        Host.OpenEdit();
        Log.Clear();
        Host.View().Invoke();
        Log.Add('EDIT');
        Host.Edit().Invoke();
        Assert.AreEqual('list host EDIT list host', Log.Get(), 'trace');
    end;

    [Test]
    procedure C_ListPart()
    var
        Host: TestPage "RVQ R Host ListPart";
    begin
        Init();
        Host.OpenEdit();
        Log.Clear();
        Host.View().Invoke();
        Log.Add('EDIT');
        Host.Edit().Invoke();
        Assert.AreEqual('listpart host EDIT listpart host', Log.Get(), 'trace');
    end;

    [Test]
    procedure C_CardPart()
    var
        Host: TestPage "RVQ R Host CardPart";
    begin
        Init();
        Host.OpenEdit();
        Log.Clear();
        Host.View().Invoke();
        Log.Add('EDIT');
        Host.Edit().Invoke();
        Assert.AreEqual('host EDIT host', Log.Get(), 'trace');
    end;

    [Test]
    procedure D_Card_Subscriber()
    var
        Card: TestPage "RVQ R Mod Card";
        Act: TestPage "RVQ R Act";
    begin
        // [SCENARIO] A page OnModifyRecordEvent subscriber: the row is saved before another page's action
        Init();
        Card.OpenEdit();
        Card.Description.SetValue('b');
        Act.OpenView();
        Act.Go.Invoke();
        Log.Add('CLOSE');
        Card.Close();
        Assert.AreEqual('sub(b,x=a,st=a) act(b) CLOSE', Log.Get(), 'trace');
    end;

    [Test]
    procedure D_List_Subscriber()
    var
        List: TestPage "RVQ R Mod List";
        Act: TestPage "RVQ R Act";
    begin
        Init();
        List.OpenEdit();
        List.Description.SetValue('b');
        Act.OpenView();
        Act.Go.Invoke();
        Log.Add('CLOSE');
        List.Close();
        Assert.AreEqual('sub(b,x=a,st=a) act(b) CLOSE', Log.Get(), 'trace');
    end;

    [Test]
    procedure D_Card_NoHook()
    var
        Card: TestPage "RVQ R Mod Plain";
        Act: TestPage "RVQ R Act";
    begin
        Init();
        Card.OpenEdit();
        Card.Description.SetValue('b');
        Act.OpenView();
        Act.Go.Invoke();
        Log.Add('CLOSE');
        Card.Close();
        Assert.AreEqual('act(b) CLOSE', Log.Get(), 'trace');
    end;

    [Test]
    [HandlerFunctions('ModalBack')]
    procedure E_Modal_Same()
    begin
        GetRecordCell(false, false, 'OK,B,a');
    end;

    [Test]
    [HandlerFunctions('ModalBack')]
    procedure E_Modal_Deleted()
    begin
        GetRecordCell(false, true, 'OK,A,a');
    end;

    [Test]
    [HandlerFunctions('ModalBack')]
    procedure E_Lookup_Same()
    begin
        GetRecordCell(true, false, 'LookupCancel,B,a');
    end;

    [Test]
    [HandlerFunctions('ModalBack')]
    procedure E_Lookup_Deleted()
    begin
        GetRecordCell(true, true, 'LookupCancel,A,a');
    end;

    [ModalPageHandler]
    procedure ModalLose(var List: TestPage "RVQ R List")
    begin
        Lose('A');
        ViewThenEdit(List);
    end;

    [ModalPageHandler]
    procedure ModalKeep(var List: TestPage "RVQ R List")
    begin
        ViewThenEdit(List);
    end;

    [ModalPageHandler]
    procedure ModalChange(var List: TestPage "RVQ R List")
    begin
        Change();
        ViewThenEdit(List);
    end;

    [ModalPageHandler]
    procedure ModalBack(var List: TestPage "RVQ R Plain List")
    var
        Head: Record "RVQ R Head";
    begin
        Head.Get('B');
        List.GoToRecord(Head);
        if Gone then
            Lose('B');
        List.View().Invoke();
        List.Edit().Invoke();
    end;

    local procedure Init()
    var
        Head: Record "RVQ R Head";
        Line: Record "RVQ R Line";
        Empty: Record "RVQ R Empty";
        Row: Record "RVQ R Mod";
        No: Code[10];
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Empty.DeleteAll();
        Row.DeleteAll();
        foreach No in Codes() do begin
            Head."No." := No;
            Head.Description := 'a';
            Head.Insert();
            Line."Head No." := No;
            Line."Line No." := 10000;
            Line.Description := No + '1';
            Line.Insert();
        end;
        Row."No." := 'A';
        Row.Description := 'a';
        Row.Insert();
        Log.Clear();
    end;

    local procedure Codes() Result: List of [Code[10]]
    begin
        Result.Add('A');
        Result.Add('B');
        Result.Add('C');
    end;

    local procedure Lose(No: Code[10])
    var
        Head: Record "RVQ R Head";
    begin
        Head.Get(No);
        if Gone then
            Head.Delete()
        else begin
            Head.Description := 'z';
            Head.Modify();
        end;
    end;

    local procedure Change()
    var
        Line: Record "RVQ R Line";
    begin
        Line.Get('A', 10000);
        Line.Description := 'new';
        Line.Modify();
    end;

    local procedure Show(var List: TestPage "RVQ R List")
    var
        Value: Text;
    begin
        if not ReadList(List, Value) then
            Value := 'closed';
        Log.Add('=' + Value + ';');
    end;

    local procedure ViewThenEdit(var List: TestPage "RVQ R List")
    begin
        Log.Clear();
        List.View().Invoke();
        Show(List);
        Log.Add('EDIT');
        List.Edit().Invoke();
        Show(List);
    end;

    // 28.5 reads one trace, 27.5 and 29.0 read another: the page reads one row more, and some cells end on another row.
    local procedure ByBuild(On285: Text; On275And290: Text): Text
    begin
#if BC28PLUS and not BC29PLUS
        exit(On285);
#else
        exit(On275And290);
#endif
    end;

    local procedure OpenedView(Deleted: Boolean; Expected: Text)
    var
        List: TestPage "RVQ R List";
    begin
        Init();
        Gone := Deleted;
        List.OpenView();
        List.Filter.SetFilter(Description, 'a');
        Lose('A');
        ViewThenEdit(List);
        Assert.AreEqual(Expected, Log.Get(), 'trace');
    end;

    local procedure OpenedEdit(Lost: Boolean; Deleted: Boolean; Expected: Text)
    var
        List: TestPage "RVQ R List";
    begin
        Init();
        Gone := Deleted;
        List.OpenEdit();
        List.Filter.SetFilter(Description, 'a');
        if Lost then
            Lose('A')
        else
            Change();
        ViewThenEdit(List);
        Assert.AreEqual(Expected, Log.Get(), 'trace');
    end;

    local procedure Middle(Deleted: Boolean)
    var
        Head: Record "RVQ R Head";
        List: TestPage "RVQ R List";
    begin
        Init();
        Gone := Deleted;
        List.OpenEdit();
        List.Filter.SetFilter(Description, 'a');
        Head.Get('B');
        List.GoToRecord(Head);
        Lose('B');
        Log.Clear();
        List.View().Invoke();
        Show(List);
        Assert.AreEqual(
            ByBuild(
                'hR:A hR:A hC:A lR:B1 lC:B1 lR:A1 lR:A1 lC:A1 cR:A cC:A =A,A1,A;',
                'hR:C hR:A hR:C hR:C hC:C lR:B1 lC:B1 lR:C1 lR:C1 lC:C1 cR:C cC:C =C,C1,C;'),
            Log.Get(), 'trace');
    end;

    local procedure Modal(Lookup: Boolean)
    var
        Head: Record "RVQ R Head";
        List: Page "RVQ R List";
    begin
        Head.SetRange(Description, 'a');
        List.SetTableView(Head);
        List.LookupMode(Lookup);
        List.RunModal();
    end;

    local procedure GetRecordCell(Lookup: Boolean; Deleted: Boolean; Expected: Text)
    var
        Head: Record "RVQ R Head";
        List: Page "RVQ R Plain List";
        Result: Action;
    begin
        Init();
        Gone := Deleted;
        List.LookupMode(Lookup);
        Result := List.RunModal();
        List.GetRecord(Head);
        Assert.AreEqual(Expected, Log.Get() + Format(Result) + ',' + Head."No." + ',' + Head.Description, 'trace');
    end;

    [TryFunction]
    local procedure ReadList(var List: TestPage "RVQ R List"; var Value: Text)
    begin
        Value := List."No.".Value + ',' + List.Lines.Txt.Value + ',' + List.Fact.FNo.Value;
    end;

    [TryFunction]
    local procedure ReadFill(var Card: TestPage "RVQ R Card Fill"; var Value: Text)
    begin
        Value := Card."No.".Value;
    end;

    [TryFunction]
    local procedure ReadTrue(var Card: TestPage "RVQ R Card True"; var Value: Text)
    begin
        Value := Card."No.".Value;
    end;

    [TryFunction]
    local procedure ReadNone(var Card: TestPage "RVQ R Card None"; var Value: Text)
    begin
        Value := Card."No.".Value;
    end;
}
