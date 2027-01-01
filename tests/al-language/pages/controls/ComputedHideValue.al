// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/properties/devenv-hidevalue-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
//
// al-runner issue 12839. BC 27.5, 28.5 and 29.0 read the same in these cells on a Card and a List:
//   - a record field, `not` a record field and `Rec.Quantity = 0` are read for the row the TestPage stands on: a stored row,
//     after the moves and GoToKey of the tests; after writing `Is Header`; on the OpenNew record, after New() on a list and
//     on an empty page (the blank record);
//   - a page variable set in OnOpenPage reads Yes in every cell;
//   - a page variable set in OnAfterGetRecord or OnAfterGetCurrRecord reads the value the trigger left: writing `Is Header`
//     does not change it until the row is read again, and on an OpenNew record and an empty page it reads No;
//   - the list reads a field that no control shows.
// Each HideValue()=Value() pair below: a hidden control reads an empty Value().
// Not measured: pages opened by AL, parts, other page types, controls in a group, temporary source tables, page extensions,
// other expression forms, writing Quantity, New() from a header row or on a Card, calls other than the ones here (actions,
// filters, View()/Edit()).
//
// local object: the control property definitions are what the tests check

table 69154 "HVC Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Is Header"; Boolean) { }
        field(3; Quantity; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 69155 "HVC List"
{
    PageType = List;
    SourceTable = "HVC Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
                field(HeaderCtl; Rec."Is Header") { }
                field(FieldCtl; Rec.Quantity) { HideValue = Rec."Is Header"; }
                field(VarCtl; Rec.Quantity) { HideValue = HideVar; }
                field(CurrCtl; Rec.Quantity) { HideValue = HideCurr; }
                field(OpenCtl; Rec.Quantity) { HideValue = HideOpen; }
                field(NotCtl; Rec.Quantity) { HideValue = not Rec."Is Header"; }
                field(CmpCtl; Rec.Quantity) { HideValue = Rec.Quantity = 0; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        HideOpen := true;
    end;

    trigger OnAfterGetRecord()
    begin
        HideVar := Rec."Is Header";
    end;

    trigger OnAfterGetCurrRecord()
    begin
        HideCurr := Rec."Is Header";
    end;

    var
        HideVar: Boolean;
        HideCurr: Boolean;
        HideOpen: Boolean;
}

page 69156 "HVC Card"
{
    PageType = Card;
    SourceTable = "HVC Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { }
            field(HeaderCtl; Rec."Is Header") { }
            field(FieldCtl; Rec.Quantity) { HideValue = Rec."Is Header"; }
            field(VarCtl; Rec.Quantity) { HideValue = HideVar; }
            field(CurrCtl; Rec.Quantity) { HideValue = HideCurr; }
            field(OpenCtl; Rec.Quantity) { HideValue = HideOpen; }
            field(NotCtl; Rec.Quantity) { HideValue = not Rec."Is Header"; }
            field(CmpCtl; Rec.Quantity) { HideValue = Rec.Quantity = 0; }
        }
    }

    trigger OnOpenPage()
    begin
        HideOpen := true;
    end;

    trigger OnAfterGetRecord()
    begin
        HideVar := Rec."Is Header";
    end;

    trigger OnAfterGetCurrRecord()
    begin
        HideCurr := Rec."Is Header";
    end;

    var
        HideVar: Boolean;
        HideCurr: Boolean;
        HideOpen: Boolean;
}

// The list of the al-runner report: no control shows the field the expression reads, and no trigger.
page 69157 "HVC Bare List"
{
    PageType = List;
    SourceTable = "HVC Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
                field(FieldCtl; Rec.Quantity) { HideValue = Rec."Is Header"; }
            }
        }
    }
}

codeunit 69158 "HVC Computed HideValue Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure List_Moves_HideValueFollowsCurrentRow()
    // CLAIM: HideValue() and Value() of a list answer for the current row after First, Next, Previous and Last.
    var
        List: TestPage "HVC List";
    begin
        Initialize(4);
        List.OpenView();
        ObserveList(List, 'open');
        Observer.Observe('first-move', Format(List.First()));
        ObserveList(List, 'first');
        Observer.Observe('b-move', Format(List.Next()));
        ObserveList(List, 'b');
        Observer.Observe('c-move', Format(List.Next()));
        ObserveList(List, 'c');
        Observer.Observe('d-move', Format(List.Next()));
        ObserveList(List, 'd');
        Observer.Observe('prev-move', Format(List.Previous()));
        ObserveList(List, 'prev');
        Observer.Observe('again-move', Format(List.First()));
        ObserveList(List, 'again');
        Observer.Observe('last-move', Format(List.Last()));
        ObserveList(List, 'last');
        List.Close();
        Observer.Expect('open', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('first-move', 'Yes');
        Observer.Expect('first', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('b-move', 'Yes');
        Observer.Expect('b', 'B No=5 No=5 No=5 Yes= Yes= No=5');
        Observer.Expect('c-move', 'Yes');
        Observer.Expect('c', 'C Yes= Yes= Yes= Yes= No=7 No=7');
        Observer.Expect('d-move', 'Yes');
        Observer.Expect('d', 'D No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Expect('prev-move', 'Yes');
        Observer.Expect('prev', 'C Yes= Yes= Yes= Yes= No=7 No=7');
        Observer.Expect('again-move', 'Yes');
        Observer.Expect('again', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('last-move', 'Yes');
        Observer.Expect('last', 'D No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure List_GoToKey_HideValueFollowsCurrentRow()
    // CLAIM: HideValue() and Value() of a list answer for the row GoToKey reached.
    var
        List: TestPage "HVC List";
    begin
        Initialize(4);
        List.OpenEdit();
        Observer.Observe('b-move', Format(List.GoToKey('B')));
        ObserveList(List, 'b');
        Observer.Observe('a-move', Format(List.GoToKey('A')));
        ObserveList(List, 'a');
        Observer.Observe('d-move', Format(List.GoToKey('D')));
        ObserveList(List, 'd');
        List.Close();
        Observer.Expect('b-move', 'Yes');
        Observer.Expect('b', 'B No=5 No=5 No=5 Yes= Yes= No=5');
        Observer.Expect('a-move', 'Yes');
        Observer.Expect('a', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('d-move', 'Yes');
        Observer.Expect('d', 'D No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure List_WriteFlag_FieldExprLive_TriggerVarsStayUntilMove()
    // CLAIM: after Is Header is written, field expressions answer the new value and trigger variables the old one until a move.
    var
        List: TestPage "HVC List";
    begin
        Initialize(4);
        List.OpenEdit();
        Observer.Observe('before-move', Format(List.First()));
        ObserveList(List, 'before');
        List.HeaderCtl.SetValue(false);
        ObserveList(List, 'written');
        Observer.Observe('next-move', Format(List.Next()));
        ObserveList(List, 'next');
        Observer.Observe('back-move', Format(List.Previous()));
        ObserveList(List, 'back');
        ObserveStored('A');
        List.Close();
        Observer.Expect('before-move', 'Yes');
        Observer.Expect('before', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('written', 'A No=0 Yes= Yes= Yes= Yes= Yes=');
        Observer.Expect('next-move', 'Yes');
        Observer.Expect('next', 'B No=5 No=5 No=5 Yes= Yes= No=5');
        Observer.Expect('back-move', 'Yes');
        Observer.Expect('back', 'A No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Expect('stored', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure List_OneRow_HideValueOfTheRow()
    // CLAIM: the only row of a list answers for its own values.
    var
        List: TestPage "HVC List";
    begin
        Initialize(1);
        List.OpenView();
        ObserveList(List, 'open');
        List.Close();
        Observer.Expect('open', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_FieldExprBlankRecord_TriggerVarsNo()
    // CLAIM: an empty list answers field expressions for the blank record and trigger variables No.
    var
        List: TestPage "HVC List";
    begin
        Initialize(0);
        List.OpenView();
        ObserveList(List, 'open');
        List.Close();
        Observer.Expect('open', ' No= No= No= Yes= Yes= Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenNew_FieldExprBlankRecord_TriggerVarsNo()
    // CLAIM: the OpenNew line answers field expressions for the blank record and trigger variables No.
    var
        List: TestPage "HVC List";
    begin
        Initialize(4);
        List.OpenNew();
        ObserveList(List, 'new');
        List.Close();
        Observer.Expect('new', ' No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure List_NewFromNonHeaderRow_BlankRecord()
    // CLAIM: after New() from a row that is no header, field expressions answer the blank record and trigger variables No.
    var
        List: TestPage "HVC List";
    begin
        Initialize(4);
        List.OpenEdit();
        Observer.Observe('last-move', Format(List.Last()));
        ObserveList(List, 'last');
        List.New();
        ObserveList(List, 'new');
        List.Close();
        Observer.Expect('last-move', 'Yes');
        Observer.Expect('last', 'D No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Expect('new', ' No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure BareList_UnshownField_HideValueFollowsRow()
    // CLAIM: a field no control shows is read for the current row.
    var
        Bare: TestPage "HVC Bare List";
    begin
        Initialize(4);
        Bare.OpenView();
        ObserveBare(Bare, 'open');
        Observer.Observe('first-move', Format(Bare.First()));
        ObserveBare(Bare, 'first');
        Observer.Observe('b-move', Format(Bare.Next()));
        ObserveBare(Bare, 'b');
        Observer.Observe('c-move', Format(Bare.Next()));
        ObserveBare(Bare, 'c');
        Observer.Observe('d-move', Format(Bare.Next()));
        ObserveBare(Bare, 'd');
        Bare.Close();
        Observer.Expect('open', 'A Yes=');
        Observer.Expect('first-move', 'Yes');
        Observer.Expect('first', 'A Yes=');
        Observer.Expect('b-move', 'Yes');
        Observer.Expect('b', 'B No=5');
        Observer.Expect('c-move', 'Yes');
        Observer.Expect('c', 'C Yes=');
        Observer.Expect('d-move', 'Yes');
        Observer.Expect('d', 'D No=0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Moves_HideValueFollowsCurrentRow()
    // CLAIM: HideValue() and Value() of a card answer for the current row after moves.
    var
        Card: TestPage "HVC Card";
    begin
        Initialize(4);
        Card.OpenView();
        ObserveCard(Card, 'open');
        Observer.Observe('b-move', Format(Card.Next()));
        ObserveCard(Card, 'b');
        Observer.Observe('c-move', Format(Card.Next()));
        ObserveCard(Card, 'c');
        Observer.Observe('d-move', Format(Card.Next()));
        ObserveCard(Card, 'd');
        Observer.Observe('prev-move', Format(Card.Previous()));
        ObserveCard(Card, 'prev');
        Observer.Observe('first-move', Format(Card.First()));
        ObserveCard(Card, 'first');
        Observer.Observe('last-move', Format(Card.Last()));
        ObserveCard(Card, 'last');
        Card.Close();
        Observer.Expect('open', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('b-move', 'Yes');
        Observer.Expect('b', 'B No=5 No=5 No=5 Yes= Yes= No=5');
        Observer.Expect('c-move', 'Yes');
        Observer.Expect('c', 'C Yes= Yes= Yes= Yes= No=7 No=7');
        Observer.Expect('d-move', 'Yes');
        Observer.Expect('d', 'D No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Expect('prev-move', 'Yes');
        Observer.Expect('prev', 'C Yes= Yes= Yes= Yes= No=7 No=7');
        Observer.Expect('first-move', 'Yes');
        Observer.Expect('first', 'A Yes= Yes= Yes= Yes= No=0 Yes=');
        Observer.Expect('last-move', 'Yes');
        Observer.Expect('last', 'D No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_WriteFlag_FieldExprLive_TriggerVarsStayUntilMove()
    // CLAIM: after Is Header is written on a card, field expressions answer the new value and trigger variables the old one until a move.
    var
        Card: TestPage "HVC Card";
    begin
        Initialize(4);
        Card.OpenEdit();
        Observer.Observe('b-move', Format(Card.GoToKey('B')));
        ObserveCard(Card, 'b');
        Card.HeaderCtl.SetValue(true);
        ObserveCard(Card, 'written');
        Observer.Observe('next-move', Format(Card.Next()));
        ObserveCard(Card, 'next');
        Observer.Observe('back-move', Format(Card.Previous()));
        ObserveCard(Card, 'back');
        ObserveStored('B');
        Card.Close();
        Observer.Expect('b-move', 'Yes');
        Observer.Expect('b', 'B No=5 No=5 No=5 Yes= Yes= No=5');
        Observer.Expect('written', 'B Yes= No=5 No=5 Yes= No=5 No=5');
        Observer.Expect('next-move', 'Yes');
        Observer.Expect('next', 'C Yes= Yes= Yes= Yes= No=7 No=7');
        Observer.Expect('back-move', 'Yes');
        Observer.Expect('back', 'B Yes= Yes= Yes= Yes= No=5 No=5');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_FieldExprLive_TriggerVarsNo()
    // CLAIM: on an OpenNew card field expressions answer the new record, also after writing Is Header, and trigger variables No.
    var
        Card: TestPage "HVC Card";
    begin
        Initialize(4);
        Card.OpenNew();
        ObserveCard(Card, 'new');
        Card.NoCtl.SetValue('Z');
        ObserveCard(Card, 'key');
        Card.HeaderCtl.SetValue(true);
        ObserveCard(Card, 'written');
        Card.Close();
        Observer.Expect('new', ' No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Expect('key', 'Z No=0 No=0 No=0 Yes= Yes= Yes=');
        Observer.Expect('written', 'Z Yes= No=0 No=0 Yes= No=0 Yes=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_FieldExprBlankRecord_TriggerVarsNo()
    // CLAIM: an empty card answers field expressions for the blank record and trigger variables No.
    var
        Card: TestPage "HVC Card";
    begin
        Initialize(0);
        Card.OpenView();
        ObserveCard(Card, 'open');
        Card.Close();
        Observer.Expect('open', ' No= No= No= Yes= Yes= Yes=');
        Observer.Verify();
    end;

    // Row, then per control (Field, Var, Curr, Open, Not, Cmp) HideValue()=Value().
    local procedure ObserveList(var List: TestPage "HVC List"; Step: Text)
    var
        All: Text;
        Hidden: Text;
        Shown: Text;
        No: Text;
        i: Integer;
    begin
        if not TryKeyList(List, No) then
            Observer.ObserveError(Step + '-key');
        All := No;
        for i := 1 to 6 do
            if TryReadList(List, i, Hidden, Shown) then
                All += ' ' + Hidden + '=' + Shown
            else
                Observer.ObserveError(Step + '-' + Format(i));
        Observer.Observe(Step, All);
    end;

    [TryFunction]
    local procedure TryKeyList(var List: TestPage "HVC List"; var No: Text)
    begin
        No := List.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryReadList(var List: TestPage "HVC List"; Index: Integer; var Hidden: Text; var Shown: Text)
    begin
        case Index of
            1:
                begin
                    Hidden := Format(List.FieldCtl.HideValue());
                    Shown := List.FieldCtl.Value();
                end;
            2:
                begin
                    Hidden := Format(List.VarCtl.HideValue());
                    Shown := List.VarCtl.Value();
                end;
            3:
                begin
                    Hidden := Format(List.CurrCtl.HideValue());
                    Shown := List.CurrCtl.Value();
                end;
            4:
                begin
                    Hidden := Format(List.OpenCtl.HideValue());
                    Shown := List.OpenCtl.Value();
                end;
            5:
                begin
                    Hidden := Format(List.NotCtl.HideValue());
                    Shown := List.NotCtl.Value();
                end;
            6:
                begin
                    Hidden := Format(List.CmpCtl.HideValue());
                    Shown := List.CmpCtl.Value();
                end;
        end;
    end;

    // Row, then per control (Field, Var, Curr, Open, Not, Cmp) HideValue()=Value().
    local procedure ObserveCard(var Card: TestPage "HVC Card"; Step: Text)
    var
        All: Text;
        Hidden: Text;
        Shown: Text;
        No: Text;
        i: Integer;
    begin
        if not TryKeyCard(Card, No) then
            Observer.ObserveError(Step + '-key');
        All := No;
        for i := 1 to 6 do
            if TryReadCard(Card, i, Hidden, Shown) then
                All += ' ' + Hidden + '=' + Shown
            else
                Observer.ObserveError(Step + '-' + Format(i));
        Observer.Observe(Step, All);
    end;

    [TryFunction]
    local procedure TryKeyCard(var Card: TestPage "HVC Card"; var No: Text)
    begin
        No := Card.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryReadCard(var Card: TestPage "HVC Card"; Index: Integer; var Hidden: Text; var Shown: Text)
    begin
        case Index of
            1:
                begin
                    Hidden := Format(Card.FieldCtl.HideValue());
                    Shown := Card.FieldCtl.Value();
                end;
            2:
                begin
                    Hidden := Format(Card.VarCtl.HideValue());
                    Shown := Card.VarCtl.Value();
                end;
            3:
                begin
                    Hidden := Format(Card.CurrCtl.HideValue());
                    Shown := Card.CurrCtl.Value();
                end;
            4:
                begin
                    Hidden := Format(Card.OpenCtl.HideValue());
                    Shown := Card.OpenCtl.Value();
                end;
            5:
                begin
                    Hidden := Format(Card.NotCtl.HideValue());
                    Shown := Card.NotCtl.Value();
                end;
            6:
                begin
                    Hidden := Format(Card.CmpCtl.HideValue());
                    Shown := Card.CmpCtl.Value();
                end;
        end;
    end;

    local procedure ObserveBare(var Bare: TestPage "HVC Bare List"; Step: Text)
    var
        Read: Text;
    begin
        if TryReadBare(Bare, Read) then
            Observer.Observe(Step, Read)
        else
            Observer.ObserveError(Step);
    end;

    [TryFunction]
    local procedure TryReadBare(var Bare: TestPage "HVC Bare List"; var Read: Text)
    begin
        Read := Bare.NoCtl.Value() + ' ' + Format(Bare.FieldCtl.HideValue()) + '=' + Bare.FieldCtl.Value();
    end;

    local procedure ObserveStored(No: Code[10])
    var
        Row: Record "HVC Row";
    begin
        Row.Get(No);
        Observer.Observe('stored', Format(Row."Is Header"));
    end;

    // A (header, 0), B (not, 5), C (header, 7), D (not, 0): the comparison differs from the flag on C and D, and the last row is
    // not a header, so a variable left from the last row read differs from the current row's on A and C.
    local procedure Initialize(Rows: Integer)
    var
        Row: Record "HVC Row";
    begin
        Row.DeleteAll();
        if Rows >= 1 then
            Insert('A', true, 0);
        if Rows >= 2 then
            Insert('B', false, 5);
        if Rows >= 3 then
            Insert('C', true, 7);
        if Rows >= 4 then
            Insert('D', false, 0);
    end;

    local procedure Insert(No: Code[10]; Header: Boolean; Qty: Integer)
    var
        Row: Record "HVC Row";
    begin
        Row."No." := No;
        Row."Is Header" := Header;
        Row.Quantity := Qty;
        Row.Insert();
    end;
}
