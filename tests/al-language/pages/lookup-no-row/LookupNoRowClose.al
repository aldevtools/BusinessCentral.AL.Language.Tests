table 69150 "LT NR Lookup Line"
{
    fields
    {
        field(1; "No"; Code[10]) { }
        field(2; Grp; Code[10]) { }
    }
    keys { key(PK; "No") { } }
}

page 69151 "LT NR WsTemp"
{
    PageType = Worksheet;
    SourceTable = "LT NR Lookup Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelAll)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.DeleteAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        Fill: Boolean;

    procedure SetFill(NewFill: Boolean)
    begin
        Fill := NewFill;
    end;

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

    trigger OnOpenPage()
    begin
        if Fill then begin
            Rec."No" := 'A1';
            Rec.Grp := 'A';
            Rec.Insert();
        end;
    end;
}

page 69152 "LT NR WsDb"
{
    PageType = Worksheet;
    SourceTable = "LT NR Lookup Line";

    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelAll)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.DeleteAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        Fill: Boolean;

    procedure SetFill(NewFill: Boolean)
    begin
        Fill := NewFill;
    end;

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}

page 69153 "LT NR List"
{
    PageType = List;
    SourceTable = "LT NR Lookup Line";

    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelAll)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.DeleteAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        Fill: Boolean;

    procedure SetFill(NewFill: Boolean)
    begin
        Fill := NewFill;
    end;

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}

codeunit 69150 "LT NR Lookup Tests"
{
    Subtype = Test;

    var
        How: Text;
        CloseBy: Text;
        Obs: Text;
        Observer: Codeunit "Probe Observer";

    local procedure Note(Name: Text; Value: Text)
    begin
        Obs += Name + '=' + Value + ';';
    end;

    [ModalPageHandler]
    procedure HWsT(var P: TestPage "LT NR WsTemp")
    begin
        if How = 'F' then
            P.Filter.SetFilter(Grp, 'Z');
        if How = 'D' then
            P.DelAll.Invoke();
        Note('first', Format(P.First()));
        if TryWsT(P) then
            Note('invoke', 'ok')
        else begin
            Note('invoke', GetLastErrorCode() + ' ' + GetLastErrorText());
        end;
    end;

    [TryFunction]
    local procedure TryWsT(var P: TestPage "LT NR WsTemp")
    begin
        if CloseBy = 'OK' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HWs(var P: TestPage "LT NR WsDb")
    begin
        if How = 'F' then
            P.Filter.SetFilter(Grp, 'Z');
        if How = 'D' then
            P.DelAll.Invoke();
        Note('first', Format(P.First()));
        if TryWs(P) then
            Note('invoke', 'ok')
        else begin
            Note('invoke', GetLastErrorCode() + ' ' + GetLastErrorText());
        end;
    end;

    [TryFunction]
    local procedure TryWs(var P: TestPage "LT NR WsDb")
    begin
        if CloseBy = 'OK' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HList(var P: TestPage "LT NR List")
    begin
        if How = 'F' then
            P.Filter.SetFilter(Grp, 'Z');
        if How = 'D' then
            P.DelAll.Invoke();
        Note('first', Format(P.First()));
        if TryList(P) then
            Note('invoke', 'ok')
        else begin
            Note('invoke', GetLastErrorCode() + ' ' + GetLastErrorText());
        end;
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "LT NR List")
    begin
        if CloseBy = 'OK' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    // CLAIM: a Worksheet over a temporary table run from a page variable with LookupMode(true) that shows no row (no rows): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWsT')]
    procedure WsT_E_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsTemp";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Pg.SetFill(false);
        How := 'E';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a temporary table run from a page variable with LookupMode(true) that shows no row (no rows): invoking Cancel, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWsT')]
    procedure WsT_E_Cancel()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsTemp";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Pg.SetFill(false);
        How := 'E';
        CloseBy := 'Cancel';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a temporary table run from a page variable with LookupMode(true) that shows no row (a TestPage filter that keeps no row): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWsT')]
    procedure WsT_F_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsTemp";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Pg.SetFill(true);
        How := 'F';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a temporary table run from a page variable with LookupMode(true) that shows no row (a TestPage filter that keeps no row): invoking Cancel, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWsT')]
    procedure WsT_F_Cancel()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsTemp";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Pg.SetFill(true);
        How := 'F';
        CloseBy := 'Cancel';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a temporary table run from a page variable with LookupMode(true) that shows no row (rows deleted by a page action): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWsT')]
    procedure WsT_D_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsTemp";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Pg.SetFill(true);
        How := 'D';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a temporary table run from a page variable with LookupMode(true) that shows no row (rows deleted by a page action): invoking Cancel, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWsT')]
    procedure WsT_D_Cancel()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsTemp";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Pg.SetFill(true);
        How := 'D';
        CloseBy := 'Cancel';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a database table run from a page variable with LookupMode(true) that shows no row (no rows): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWs')]
    procedure Ws_E_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsDb";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        How := 'E';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a database table run from a page variable with LookupMode(true) that shows no row (no rows): invoking Cancel, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWs')]
    procedure Ws_E_Cancel()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsDb";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        How := 'E';
        CloseBy := 'Cancel';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a database table run from a page variable with LookupMode(true) that shows no row (a TestPage filter that keeps no row): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWs')]
    procedure Ws_F_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsDb";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Line."No" := 'A1';
        Line.Grp := 'A';
        Line.Insert();
        Commit();
        How := 'F';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a database table run from a page variable with LookupMode(true) that shows no row (a SetTableView filter that keeps no row): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWs')]
    procedure Ws_C_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsDb";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Line."No" := 'A1';
        Line.Grp := 'A';
        Line.Insert();
        Commit();
        Line.SetRange(Grp, 'Z');
        Pg.SetTableView(Line);
        How := 'C';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a Worksheet over a database table run from a page variable with LookupMode(true) that shows no row (rows deleted by a page action): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HWs')]
    procedure Ws_D_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR WsDb";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Line."No" := 'A1';
        Line.Grp := 'A';
        Line.Insert();
        Commit();
        How := 'D';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a List run from a page variable with LookupMode(true) that shows no row (no rows): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HList')]
    procedure List_E_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR List";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        How := 'E';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a List run from a page variable without LookupMode that shows no row (no rows): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HList')]
    procedure List_E_OK_NoLookup()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR List";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        How := 'E';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(false);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=OK;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a List run from a page variable without LookupMode that shows no row (no rows): invoking Cancel, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HList')]
    procedure List_E_Cancel_NoLookup()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR List";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        How := 'E';
        CloseBy := 'Cancel';
        Obs := '';
        Pg.LookupMode(false);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = Cancel is not found on the page.;result=OK;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a List run from a page variable with LookupMode(true) that shows no row (a TestPage filter that keeps no row): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HList')]
    procedure List_F_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR List";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Line."No" := 'A1';
        Line.Grp := 'A';
        Line.Insert();
        Commit();
        How := 'F';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;

    // CLAIM: a List run from a page variable with LookupMode(true) that shows no row (a SetTableView filter that keeps no row): invoking OK, the RunModal result, and what SetSelectionFilter on the variable hands after it closed are as the Expect line states.
    [Test]
    [HandlerFunctions('HList')]
    procedure List_C_OK()
    var
        Line: Record "LT NR Lookup Line";
        SelLine: Record "LT NR Lookup Line";
        Pg: Page "LT NR List";
        Result: Action;
    begin
        Observer.Discard();
        Line.DeleteAll();
        Line."No" := 'A1';
        Line.Grp := 'A';
        Line.Insert();
        Commit();
        Line.SetRange(Grp, 'Z');
        Pg.SetTableView(Line);
        How := 'C';
        CloseBy := 'OK';
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Note('count', Format(SelLine.Count()));
        Note('filters', SelLine.GetFilters());
        Note('marked', Format(SelLine.MarkedOnly()));
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound The built-in action = OK is not found on the page.;result=LookupCancel;count=0;filters=No: '''';marked=No;');
        Observer.Verify();
    end;
}
