// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/properties/devenv-hidevalue-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
//
// Probe (al-runner issue 12839): what TestField.HideValue() reads when the property is an expression, per source of the
// expression, page type, row and state.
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
        List: TestPage "HVC List";
        Card: TestPage "HVC Card";
        Bare: TestPage "HVC Bare List";

    [Test]
    procedure List_OpenView_Moves()
    // CLAIM: what HideValue() reads on each row of a list, before a move and after First, Next, Previous and Last.
    begin
        Seed(3);
        List.OpenView();
        ObserveList('open');
        List.First();
        ObserveList('first');
        List.Next();
        ObserveList('next1');
        List.Next();
        ObserveList('next2');
        List.Previous();
        ObserveList('prev');
        List.First();
        ObserveList('again');
        List.Last();
        ObserveList('last');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_GoToKey()
    // CLAIM: what HideValue() reads on a list row reached by GoToKey.
    begin
        Seed(3);
        List.OpenEdit();
        List.GoToKey('B');
        ObserveList('b');
        List.GoToKey('A');
        ObserveList('a');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_WriteFlag()
    // CLAIM: what HideValue() reads after the row's flag is written, before and after leaving the row.
    begin
        Seed(3);
        List.OpenEdit();
        List.First();
        ObserveList('before');
        List.HeaderCtl.SetValue(false);
        ObserveList('written');
        List.Next();
        ObserveList('next');
        List.Previous();
        ObserveList('back');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_OneRow()
    // CLAIM: what HideValue() reads on the only row of a list.
    begin
        Seed(1);
        List.OpenView();
        ObserveList('open');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_Empty()
    // CLAIM: what HideValue() reads on a list with no rows.
    begin
        Seed(0);
        List.OpenView();
        ObserveList('open');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenNew()
    // CLAIM: what HideValue() reads on the new line of a list opened with OpenNew.
    begin
        Seed(3);
        List.OpenNew();
        ObserveList('new');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_NewAfterLast()
    // CLAIM: what HideValue() reads after New() from the last row of a list.
    begin
        Seed(3);
        List.OpenEdit();
        List.Last();
        ObserveList('last');
        List.New();
        ObserveList('new');
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure BareList_Moves()
    // CLAIM: what HideValue() reads for a record field no control shows.
    begin
        Seed(3);
        Bare.OpenView();
        Observer.Observe('open', Format(Bare.FieldCtl.HideValue()));
        Bare.First();
        Observer.Observe('first', Format(Bare.FieldCtl.HideValue()));
        Bare.Next();
        Observer.Observe('next1', Format(Bare.FieldCtl.HideValue()));
        Bare.Next();
        Observer.Observe('next2', Format(Bare.FieldCtl.HideValue()));
        Bare.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Card_OpenView_Moves()
    // CLAIM: what HideValue() reads on a card, on the opened row and after Next.
    begin
        Seed(3);
        Card.OpenView();
        ObserveCard('open');
        Card.Next();
        ObserveCard('next1');
        Card.Next();
        ObserveCard('next2');
        Card.Previous();
        ObserveCard('prev');
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Card_OpenEdit_WriteFlag()
    // CLAIM: what HideValue() reads on a card after GoToKey and after the row's flag is written.
    begin
        Seed(3);
        Card.OpenEdit();
        Card.GoToKey('B');
        ObserveCard('b');
        Card.HeaderCtl.SetValue(true);
        ObserveCard('written');
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Card_OpenNew()
    // CLAIM: what HideValue() reads on a card opened with OpenNew, before and after the flag is written.
    begin
        Seed(3);
        Card.OpenNew();
        ObserveCard('new');
        Card.NoCtl.SetValue('Z');
        ObserveCard('key');
        Card.HeaderCtl.SetValue(true);
        ObserveCard('written');
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Card_Empty()
    // CLAIM: what HideValue() reads on a card over an empty table.
    begin
        Seed(0);
        Card.OpenView();
        ObserveCard('open');
        Card.Close();
        Observer.Finish();
    end;

    // Field, Var, Curr, Open, Not, Cmp in that order, as the controls stand.
    local procedure ObserveList(Step: Text)
    begin
        if not TryObserveList(Step) then
            Observer.ObserveError(Step);
    end;

    [TryFunction]
    local procedure TryObserveList(Step: Text)
    begin
        Observer.Observe(Step, Format(List.FieldCtl.HideValue()) + '/' + Format(List.VarCtl.HideValue()) + '/' +
          Format(List.CurrCtl.HideValue()) + '/' + Format(List.OpenCtl.HideValue()) + '/' +
          Format(List.NotCtl.HideValue()) + '/' + Format(List.CmpCtl.HideValue()));
    end;

    local procedure ObserveCard(Step: Text)
    begin
        if not TryObserveCard(Step) then
            Observer.ObserveError(Step);
    end;

    [TryFunction]
    local procedure TryObserveCard(Step: Text)
    begin
        Observer.Observe(Step, Format(Card.FieldCtl.HideValue()) + '/' + Format(Card.VarCtl.HideValue()) + '/' +
          Format(Card.CurrCtl.HideValue()) + '/' + Format(Card.OpenCtl.HideValue()) + '/' +
          Format(Card.NotCtl.HideValue()) + '/' + Format(Card.CmpCtl.HideValue()));
    end;

    // A (header, 0), B (not, 5), C (header, 7): the comparison differs from the flag on C.
    local procedure Seed(Rows: Integer)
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
