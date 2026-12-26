// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showmandatory-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 89760, pages 89761 to 89764, pageextension 89765, test codeunit 89766
// Probe (al-runner issue 12006), observe round: what TestPage.ShowMandatory() answers where the property is an expression.
// local object: the properties and triggers of the pages are what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

table 89760 "PGC ShowMand Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Needs; Boolean) { }
        field(3; Qty; Integer) { }
        field(4; A; Text[30]) { }
        field(5; B; Text[30]) { }
        field(6; C; Text[30]) { }
        field(7; D; Text[30]) { }
        field(8; E; Text[30]) { }
        field(9; F; Text[30]) { }
        field(10; G; Text[30]) { }
        field(11; H; Text[30]) { }
        field(12; I; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 89761 "PGC ShowMand Card"
{
    PageType = Card;
    SourceTable = "PGC ShowMand Row";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NeedsCtl; Rec.Needs)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    VarVal := Rec.Needs;
                end;
            }
            field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            field(VarCtl; Rec.A) { ApplicationArea = All; ShowMandatory = VarMand; }
            field(SibCtl; Rec.A) { ApplicationArea = All; }
            field(SibTrueCtl; Rec.B) { ApplicationArea = All; ShowMandatory = true; }
            field(SibTrueVarCtl; Rec.B) { ApplicationArea = All; ShowMandatory = VarMand; }
            field(SibFalseCtl; Rec.C) { ApplicationArea = All; ShowMandatory = false; }
            field(SibFalseVarCtl; Rec.C) { ApplicationArea = All; ShowMandatory = VarMand; }
            field(NotCtl; Rec.D) { ApplicationArea = All; ShowMandatory = not VarMand; }
            field(RecCtl; Rec.E) { ApplicationArea = All; ShowMandatory = Rec.Needs; }
            field(CmpCtl; Rec.F) { ApplicationArea = All; ShowMandatory = Rec.Qty > 0; }
            field(AndCtl; Rec.G) { ApplicationArea = All; ShowMandatory = VarMand and (Rec.Qty > 0); }
            field(CurrCtl; Rec.H) { ApplicationArea = All; ShowMandatory = VarCurr; }
            field(OpenCtl; Rec.I) { ApplicationArea = All; ShowMandatory = VarOpen; }
            field(NeverCtl; VarText) { ApplicationArea = All; ShowMandatory = VarNever; }
            field(VarSrcCtl; VarText2) { ApplicationArea = All; ShowMandatory = VarMand; }
            field(HiddenCtl; VarText3) { ApplicationArea = All; Visible = false; ShowMandatory = VarMand; }
            field(RoCtl; VarText7) { ApplicationArea = All; Editable = false; ShowMandatory = VarMand; }
            field(OffCtl; VarText8) { ApplicationArea = All; Enabled = false; ShowMandatory = VarMand; }
            field(ActCtl; VarText4) { ApplicationArea = All; ShowMandatory = VarAct; }
            field(ValCtl; VarText5) { ApplicationArea = All; ShowMandatory = VarVal; }
            field(OvrCtl; VarText6) { ApplicationArea = All; ShowMandatory = VarMand; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ToggleVar)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarMand := not VarMand;
                end;
            }
            action(ToggleRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Needs := not Rec.Needs;
                end;
            }
            action(SetAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarAct := true;
                end;
            }
            action(UpdateAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarMand := not Rec.Needs;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarOpen := true;
    end;

    trigger OnAfterGetRecord()
    begin
        VarMand := Rec.Needs;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        VarCurr := Rec.Needs;
    end;

    var
        VarMand: Boolean;
        VarCurr: Boolean;
        VarOpen: Boolean;
        VarNever: Boolean;
        VarText: Text[30];
        VarText2: Text[30];
        VarText3: Text[30];
        VarText4: Text[30];
        VarText5: Text[30];
        VarText6: Text[30];
        VarText7: Text[30];
        VarText8: Text[30];
        VarAct: Boolean;
        VarVal: Boolean;
}

page 89762 "PGC ShowMand List"
{
    PageType = List;
    SourceTable = "PGC ShowMand Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NeedsCtl; Rec.Needs) { ApplicationArea = All; }
                field(VarCtl; Rec.A) { ApplicationArea = All; ShowMandatory = VarMand; }
                field(NotCtl; Rec.D) { ApplicationArea = All; ShowMandatory = not VarMand; }
                field(RecCtl; Rec.E) { ApplicationArea = All; ShowMandatory = Rec.Needs; }
                field(CurrCtl; Rec.H) { ApplicationArea = All; ShowMandatory = VarCurr; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ToggleVar)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarMand := not VarMand;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarMand := Rec.Needs;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        VarCurr := Rec.Needs;
    end;

    var
        VarMand: Boolean;
        VarCurr: Boolean;
}

page 89763 "PGC ShowMand Lines"
{
    PageType = ListPart;
    SourceTable = "PGC ShowMand Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NeedsCtl; Rec.Needs) { ApplicationArea = All; }
                field(VarCtl; Rec.A) { ApplicationArea = All; ShowMandatory = VarMand; }
                field(RecCtl; Rec.E) { ApplicationArea = All; ShowMandatory = Rec.Needs; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarMand := Rec.Needs;
    end;

    var
        VarMand: Boolean;
}

page 89764 "PGC ShowMand Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "PGC ShowMand Lines") { ApplicationArea = All; }
        }
    }
}

pageextension 89765 "PGC ShowMand Card Ext" extends "PGC ShowMand Card"
{
    layout
    {
        modify(QtyCtl) { ShowMandatory = ExtMand; }
        modify(OvrCtl) { ShowMandatory = not ExtMand; }
        addlast(Content)
        {
            field(ExtCtl; ExtText) { ApplicationArea = All; ShowMandatory = ExtMand; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtMand := Rec.Needs;
    end;

    var
        ExtMand: Boolean;
        ExtText: Text[30];
}

codeunit 89766 "PGC ShowMand Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ShowMandatoryExpr_Card_OpenEdit_Rows()
    var
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Card.OpenEdit();
        Read('first', Card);
        Card.GoToKey('B');
        Read('B', Card);
        Card.GoToKey('A');
        Read('A', Card);
        Card.GoToKey('C');
        Read('C', Card);
        Card.Next();
        Read('nextC', Card);
        Card.Previous();
        Read('prev', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_OpenView_Rows()
    var
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Card.OpenView();
        Read('first', Card);
        Card.GoToKey('B');
        Read('B', Card);
        Card.GoToKey('A');
        Read('A', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_OpenNew()
    var
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Card.OpenNew();
        Read('new', Card);
        Card.NoCtl.SetValue('N');
        Read('no', Card);
        Card.NeedsCtl.SetValue(true);
        Read('needs', Card);
        Card.QtyCtl.SetValue(2);
        Read('qty', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_Writes()
    var
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey('B');
        Read('B', Card);
        Card.NeedsCtl.SetValue(true);
        Read('needsTrue', Card);
        Card.NeedsCtl.SetValue(false);
        Read('needsFalse', Card);
        Card.QtyCtl.SetValue(5);
        Read('qty5', Card);
        Card.NeedsCtl.SetValue(true);
        Card.VarCtl.SetValue('filled');
        Read('filled', Card);
        Card.VarCtl.SetValue('');
        Read('emptied', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_Actions()
    var
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey('B');
        Card.ToggleVar.Invoke();
        Read('toggleVar', Card);
        Card.ToggleVar.Invoke();
        Read('toggleVar2', Card);
        Card.UpdateAct.Invoke();
        Read('update', Card);
        Card.ToggleRec.Invoke();
        Read('toggleRec', Card);
        Card.SetAct.Invoke();
        Read('setAct', Card);
        Card.GoToKey('A');
        Read('A', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_Empty()
    var
        Row: Record "PGC ShowMand Row";
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Row.DeleteAll();
        Card.OpenView();
        Read('view', Card);
        Card.Close();
        Card.OpenEdit();
        Read('edit', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_Reopen()
    var
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey('B');
        Card.SetAct.Invoke();
        Read('set', Card);
        Card.Close();
        Card.OpenEdit();
        Read('reopenFirst', Card);
        Card.GoToKey('B');
        Read('reopenB', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure ShowMandatoryExpr_Card_RunModalHandler()
    var
        Row: Record "PGC ShowMand Row";
    begin
        Initialize();
        Row.Get('A');
        Page.RunModal(Page::"PGC ShowMand Card", Row);
        Row.Get('B');
        Page.RunModal(Page::"PGC ShowMand Card", Row);
        Observer.Finish();
    end;

    [ModalPageHandler]
    procedure CardHandler(var Card: TestPage "PGC ShowMand Card")
    begin
        Read('modal' + Format(Card.NoCtl.Value()), Card);
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_Trap()
    var
        Row: Record "PGC ShowMand Row";
        Card: TestPage "PGC ShowMand Card";
    begin
        Initialize();
        Row.Get('A');
        Card.Trap();
        Page.Run(Page::"PGC ShowMand Card", Row);
        Read('trapA', Card);
        Card.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_List_Moves()
    var
        List: TestPage "PGC ShowMand List";
    begin
        Initialize();
        List.OpenEdit();
        ReadList('open', List);
        List.GoToKey('B');
        ReadList('B', List);
        List.Next();
        ReadList('next', List);
        List.Previous();
        ReadList('prev', List);
        List.Last();
        ReadList('last', List);
        List.First();
        ReadList('first', List);
        List.GoToKey('A');
        ReadList('A', List);
        List.ToggleVar.Invoke();
        ReadList('toggle', List);
        List.Next();
        ReadList('toggleNext', List);
        List.Previous();
        ReadList('togglePrev', List);
        List.GoToKey('B');
        List.NeedsCtl.SetValue(true);
        ReadList('setB', List);
        List.GoToKey('A');
        ReadList('afterSetA', List);
        List.GoToKey('B');
        ReadList('afterSetB', List);
        List.Last();
        List.New();
        ReadList('new', List);
        List.GoToKey('A');
        ReadList('leftNew', List);
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_List_View()
    var
        Row: Record "PGC ShowMand Row";
        List: TestPage "PGC ShowMand List";
    begin
        Initialize();
        List.OpenView();
        ReadList('open', List);
        Row.Get('B');
        List.GoToRecord(Row);
        ReadList('rec B', List);
        Row.Get('A');
        List.GoToRecord(Row);
        ReadList('rec A', List);
        List.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ShowMandatoryExpr_ListPart()
    var
        Host: TestPage "PGC ShowMand Host";
    begin
        Initialize();
        Host.OpenEdit();
        ReadPart('open', Host);
        Host.Lines.GoToKey('B');
        ReadPart('B', Host);
        Host.Lines.GoToKey('A');
        ReadPart('A', Host);
        Host.Lines.Last();
        ReadPart('last', Host);
        Host.Lines.GoToKey('B');
        Host.Lines.NeedsCtl.SetValue(true);
        ReadPart('setB', Host);
        Host.Lines.GoToKey('A');
        ReadPart('afterSetA', Host);
        Host.Lines.New();
        ReadPart('new', Host);
        Host.Close();
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "PGC ShowMand Row";
    begin
        Row.DeleteAll();
        Insert('A', true, 1, '');
        Insert('B', false, 0, '');
        Insert('C', true, 0, 'x');
    end;

    local procedure Insert(No: Code[20]; Needs: Boolean; Qty: Integer; Value: Text[30])
    var
        Row: Record "PGC ShowMand Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Needs := Needs;
        Row.Qty := Qty;
        Row.A := Value;
        Row.Insert();
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure Read(Name: Text; var Card: TestPage "PGC ShowMand Card")
    var
        Main: Text;
        Sib: Text;
        Ext: Text;
    begin
        if not TryReadMain(Card, Main) then
            Observer.ObserveError(Name)
        else
            if not TryReadSibling(Card, Sib) then
                Observer.ObserveError(Name)
            else
                if not TryReadExtension(Card, Ext) then
                    Observer.ObserveError(Name)
                else
                    Observer.Observe(Name, Main + Sib + Ext);
    end;

    // Order: VarCtl, NotCtl, RecCtl, CmpCtl, AndCtl, CurrCtl, OpenCtl, NeverCtl, VarSrcCtl, ActCtl, ValCtl, RoCtl, OffCtl.
    [TryFunction]
    local procedure TryReadMain(var Card: TestPage "PGC ShowMand Card"; var Result: Text)
    begin
        Result := YN(Card.VarCtl.ShowMandatory()) + YN(Card.NotCtl.ShowMandatory()) + YN(Card.RecCtl.ShowMandatory()) +
            YN(Card.CmpCtl.ShowMandatory()) + YN(Card.AndCtl.ShowMandatory()) + YN(Card.CurrCtl.ShowMandatory()) +
            YN(Card.OpenCtl.ShowMandatory()) + YN(Card.NeverCtl.ShowMandatory()) + YN(Card.VarSrcCtl.ShowMandatory()) +
            YN(Card.ActCtl.ShowMandatory()) + YN(Card.ValCtl.ShowMandatory()) +
            YN(Card.RoCtl.ShowMandatory()) + YN(Card.OffCtl.ShowMandatory());
    end;

    // Order: SibCtl, SibTrueCtl, SibTrueVarCtl, SibFalseCtl, SibFalseVarCtl.
    [TryFunction]
    local procedure TryReadSibling(var Card: TestPage "PGC ShowMand Card"; var Result: Text)
    begin
        Result := YN(Card.SibCtl.ShowMandatory()) + YN(Card.SibTrueCtl.ShowMandatory()) + YN(Card.SibTrueVarCtl.ShowMandatory()) +
            YN(Card.SibFalseCtl.ShowMandatory()) + YN(Card.SibFalseVarCtl.ShowMandatory());
    end;

    // Order: QtyCtl (modify adds), ExtCtl (extension control), OvrCtl (modify replaces).
    [TryFunction]
    local procedure TryReadExtension(var Card: TestPage "PGC ShowMand Card"; var Result: Text)
    begin
        Result := YN(Card.QtyCtl.ShowMandatory()) + YN(Card.ExtCtl.ShowMandatory()) + YN(Card.OvrCtl.ShowMandatory());
    end;

    // Order: VarCtl, NotCtl, RecCtl, CurrCtl; the row the list stands on in front.
    local procedure ReadList(Name: Text; var List: TestPage "PGC ShowMand List")
    var
        Result: Text;
    begin
        if not TryReadList(List, Result) then
            Observer.ObserveError(Name)
        else
            Observer.Observe(Name, Result);
    end;

    [TryFunction]
    local procedure TryReadList(var List: TestPage "PGC ShowMand List"; var Result: Text)
    begin
        Result := List.NoCtl.Value() + ' ' + YN(List.VarCtl.ShowMandatory()) + YN(List.NotCtl.ShowMandatory()) +
            YN(List.RecCtl.ShowMandatory()) + YN(List.CurrCtl.ShowMandatory());
    end;

    local procedure ReadPart(Name: Text; var Host: TestPage "PGC ShowMand Host")
    var
        Result: Text;
    begin
        if not TryReadPart(Host, Result) then
            Observer.ObserveError(Name)
        else
            Observer.Observe(Name, Result);
    end;

    [TryFunction]
    local procedure TryReadPart(var Host: TestPage "PGC ShowMand Host"; var Result: Text)
    begin
        Result := Host.Lines.NoCtl.Value() + ' ' + YN(Host.Lines.VarCtl.ShowMandatory()) + YN(Host.Lines.RecCtl.ShowMandatory());
    end;

    [Test]
    procedure ShowMandatoryExpr_Card_HiddenControl()
    var
        Card: TestPage "PGC ShowMand Card";
        Result: Text;
    begin
        Initialize();
        Card.OpenEdit();
        if not TryReadHidden(Card, Result) then
            Observer.ObserveError('hidden')
        else
            Observer.Observe('hidden', Result);
        Card.Close();
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryReadHidden(var Card: TestPage "PGC ShowMand Card"; var Result: Text)
    begin
        Result := YN(Card.HiddenCtl.ShowMandatory());
    end;
}
