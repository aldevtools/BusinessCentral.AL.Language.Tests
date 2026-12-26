// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showmandatory-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 89760, pages 89761 to 89764, pageextension 89765, test codeunit 89766, pages 89767 to 89769
// Probe (al-runner issue 12006): what TestPage.ShowMandatory() answers where the property is an expression.
// Result (27.5, 28.5, 29.0): the value follows the page variables and the row's record after each page interaction (open, row
//   move, validate, action), per row in a repeater; an earlier-declared control of the same field with ShowMandatory = true makes it
//   Yes. A Card or Document with a control bound to a page variable whose expression names a record field does not open ("The
//   identifier 'Qty' could not be found."); a Worksheet repeater does, and the operators are pinned there.
// Not measured: request pages, a variable-bound control in a List repeater that names a record field, `xor`, a control with an
//   expression declared before the ShowMandatory = true control of the same field, a read with no page interaction since a change.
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
        field(13; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("PGC ShowMand Row");
        }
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

page 89767 "PGC ShowMand Ops"
{
    PageType = Card;
    SourceTable = "PGC ShowMand Row";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NeedsFld; Rec.Needs) { ApplicationArea = All; }
            field(QtyFld; Rec.Qty) { ApplicationArea = All; }
            field(AFld; Rec.A) { ApplicationArea = All; }
            field(CntFld; Rec.Cnt) { ApplicationArea = All; }
            field(OrCtl; VarOr) { ApplicationArea = All; ShowMandatory = VarA or VarB; }
            field(NeCtl; VarNe) { ApplicationArea = All; ShowMandatory = Rec.Qty <> 1; }
            field(LtCtl; VarLt) { ApplicationArea = All; ShowMandatory = Rec.Qty < 1; }
            field(LeCtl; VarLe) { ApplicationArea = All; ShowMandatory = Rec.Qty <= 0; }
            field(GeCtl; VarGe) { ApplicationArea = All; ShowMandatory = Rec.Qty >= 1; }
            field(IntVarCtl; VarIntVar) { ApplicationArea = All; ShowMandatory = VarInt = Rec.Qty; }
            field(TextVarCtl; VarTextVar) { ApplicationArea = All; ShowMandatory = VarTxt <> ''; }
            field(LitCtl; VarLit) { ApplicationArea = All; ShowMandatory = true and Rec.Needs; }
            field(FlowCtl; VarFlow) { ApplicationArea = All; ShowMandatory = Rec.Cnt > 0; }
            field(XRecCtl; VarXRec) { ApplicationArea = All; ShowMandatory = xRec.Needs; }
            field(QuotedCtl; VarQuoted) { ApplicationArea = All; ShowMandatory = Rec."Needs"; }
            field(ParenCtl; VarParen) { ApplicationArea = All; ShowMandatory = (VarA or VarB) and not Rec.Needs; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarA := Rec.Needs;
        VarB := Rec.Qty > 0;
        VarInt := 1;
        VarTxt := Rec.A;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarInt: Integer;
        VarTxt: Text;
        VarOr: Text[30];
        VarNe: Text[30];
        VarLt: Text[30];
        VarLe: Text[30];
        VarGe: Text[30];
        VarLit: Text[30];
        VarFlow: Text[30];
        VarXRec: Text[30];
        VarQuoted: Text[30];
        VarParen: Text[30];
        VarIntVar: Text[30];
        VarTextVar: Text[30];
}

page 89768 "PGC ShowMand Sheet"
{
    PageType = Worksheet;
    SourceTable = "PGC ShowMand Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NeedsFld; Rec.Needs) { ApplicationArea = All; }
            field(QtyFld; Rec.Qty) { ApplicationArea = All; }
            field(AFld; Rec.A) { ApplicationArea = All; }
            field(CntFld; Rec.Cnt) { ApplicationArea = All; }
            field(OrCtl; VarOr) { ApplicationArea = All; ShowMandatory = VarA or VarB; }
            field(EqCtl; VarEq) { ApplicationArea = All; ShowMandatory = Rec.A = 'x'; }
            field(NeCtl; VarNe) { ApplicationArea = All; ShowMandatory = Rec.Qty <> 1; }
            field(LtCtl; VarLt) { ApplicationArea = All; ShowMandatory = Rec.Qty < 1; }
            field(LeCtl; VarLe) { ApplicationArea = All; ShowMandatory = Rec.Qty <= 0; }
            field(GeCtl; VarGe) { ApplicationArea = All; ShowMandatory = Rec.Qty >= 1; }
            field(IntVarCtl; VarIntVar) { ApplicationArea = All; ShowMandatory = VarInt = Rec.Qty; }
            field(TextVarCtl; VarTextVar) { ApplicationArea = All; ShowMandatory = VarTxt <> ''; }
            field(LitCtl; VarLit) { ApplicationArea = All; ShowMandatory = true and Rec.Needs; }
            field(FlowCtl; VarFlow) { ApplicationArea = All; ShowMandatory = Rec.Cnt > 0; }
            field(XRecCtl; VarXRec) { ApplicationArea = All; ShowMandatory = xRec.Needs; }
            field(QuotedCtl; VarQuoted) { ApplicationArea = All; ShowMandatory = Rec."Needs"; }
            field(ParenCtl; VarParen) { ApplicationArea = All; ShowMandatory = (VarA or VarB) and not Rec.Needs; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarA := Rec.Needs;
        VarB := Rec.Qty > 0;
        VarInt := 1;
        VarTxt := Rec.A;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarInt: Integer;
        VarTxt: Text;
        VarOr: Text[30];
        VarEq: Text[30];
        VarNe: Text[30];
        VarLt: Text[30];
        VarLe: Text[30];
        VarGe: Text[30];
        VarLit: Text[30];
        VarFlow: Text[30];
        VarXRec: Text[30];
        VarQuoted: Text[30];
        VarParen: Text[30];
        VarIntVar: Text[30];
        VarTextVar: Text[30];
}

page 89769 "PGC ShowMand Doc"
{
    PageType = Document;
    SourceTable = "PGC ShowMand Row";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NeedsFld; Rec.Needs) { ApplicationArea = All; }
            field(QtyFld; Rec.Qty) { ApplicationArea = All; }
            field(AFld; Rec.A) { ApplicationArea = All; }
            field(CntFld; Rec.Cnt) { ApplicationArea = All; }
            field(OrCtl; VarOr) { ApplicationArea = All; ShowMandatory = VarA or VarB; }
            field(NeCtl; VarNe) { ApplicationArea = All; ShowMandatory = Rec.Qty <> 1; }
            field(LtCtl; VarLt) { ApplicationArea = All; ShowMandatory = Rec.Qty < 1; }
            field(LeCtl; VarLe) { ApplicationArea = All; ShowMandatory = Rec.Qty <= 0; }
            field(GeCtl; VarGe) { ApplicationArea = All; ShowMandatory = Rec.Qty >= 1; }
            field(IntVarCtl; VarIntVar) { ApplicationArea = All; ShowMandatory = VarInt = Rec.Qty; }
            field(TextVarCtl; VarTextVar) { ApplicationArea = All; ShowMandatory = VarTxt <> ''; }
            field(LitCtl; VarLit) { ApplicationArea = All; ShowMandatory = true and Rec.Needs; }
            field(FlowCtl; VarFlow) { ApplicationArea = All; ShowMandatory = Rec.Cnt > 0; }
            field(XRecCtl; VarXRec) { ApplicationArea = All; ShowMandatory = xRec.Needs; }
            field(QuotedCtl; VarQuoted) { ApplicationArea = All; ShowMandatory = Rec."Needs"; }
            field(ParenCtl; VarParen) { ApplicationArea = All; ShowMandatory = (VarA or VarB) and not Rec.Needs; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarA := Rec.Needs;
        VarB := Rec.Qty > 0;
        VarInt := 1;
        VarTxt := Rec.A;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarInt: Integer;
        VarTxt: Text;
        VarOr: Text[30];
        VarNe: Text[30];
        VarLt: Text[30];
        VarLe: Text[30];
        VarGe: Text[30];
        VarLit: Text[30];
        VarFlow: Text[30];
        VarXRec: Text[30];
        VarQuoted: Text[30];
        VarParen: Text[30];
        VarIntVar: Text[30];
        VarTextVar: Text[30];
}

codeunit 89766 "PGC ShowMand Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    // CLAIM: on a Card opened for edit the value follows the record of the row moved to.
    procedure ShowMandatoryExpr_Card_OpenEdit_Rows_FollowsTheRowOnMoves()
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
        Observer.Expect('first', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Expect('B', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('A', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Expect('C', 'YNYNNYYNYNNYYNYYNYYYN');
        Observer.Expect('nextC', 'YNYNNYYNYNNYYNYYNYYYN');
        Observer.Expect('prev', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: on a Card opened for view the value follows the record of the row moved to.
    procedure ShowMandatoryExpr_Card_OpenView_Rows_FollowsTheRowOnMoves()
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
        Observer.Expect('first', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Expect('B', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('A', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: on a new Card record the value follows each validated field.
    procedure ShowMandatoryExpr_Card_OpenNew_FollowsValidatedValues()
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
        Observer.Expect('new', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('no', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('needs', 'NYYNNNYNNNYNNNYYNNNNY');
        Observer.Expect('qty', 'NYYYNNYNNNYNNNYYNNNNY');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: after a validate the value follows the record's new values.
    procedure ShowMandatoryExpr_Card_Writes_FollowsValidatedValues()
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
        Observer.Expect('B', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('needsTrue', 'NYYNNNYNNNYNNNYYNNNNY');
        Observer.Expect('needsFalse', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('qty5', 'NYNYNNYNNNNNNNYYNNNNY');
        Observer.Expect('filled', 'NYYYNNYNNNYNNNYYNNNNY');
        Observer.Expect('emptied', 'NYYYNNYNNNYNNNYYNNNNY');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: after an action the value follows the page variables and the record.
    procedure ShowMandatoryExpr_Card_Actions_FollowsVariablesAfterActions()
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
        Observer.Expect('toggleVar', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('toggleVar2', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('update', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('toggleRec', 'YNYNNYYNYNNYYNYYNYYYN');
        Observer.Expect('setAct', 'YNYNNYYNYYNYYNYYNYYYN');
        Observer.Expect('A', 'YNYYYYYNYYNYYNYYNYYYN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Card with no row reads the values of the blank record.
    procedure ShowMandatoryExpr_Card_Empty_ReadsTheBlankRecordsValues()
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
        Observer.Expect('view', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Expect('edit', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a reopened page starts from fresh variables.
    procedure ShowMandatoryExpr_Card_Reopen_ResetsTheVariables()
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
        Observer.Expect('set', 'NYNNNNYNNYNNNNYYNNNNY');
        Observer.Expect('reopenFirst', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Expect('reopenB', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    // CLAIM: a Card handled by a ModalPageHandler reads the value of its row.
    procedure ShowMandatoryExpr_Card_RunModalHandler_FollowsTheRow()
    var
        Row: Record "PGC ShowMand Row";
    begin
        Initialize();
        Row.Get('A');
        Page.RunModal(Page::"PGC ShowMand Card", Row);
        Row.Get('B');
        Page.RunModal(Page::"PGC ShowMand Card", Row);
        Observer.Expect('modalA', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Expect('modalB', 'NYNNNNYNNNNNNNYYNNNNY');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CardHandler(var Card: TestPage "PGC ShowMand Card")
    begin
        Read('modal' + Format(Card.NoCtl.Value()), Card);
    end;

    [Test]
    // CLAIM: a trapped Card reads the value of its row.
    procedure ShowMandatoryExpr_Card_Trap_ReadsTheRow()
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
        Observer.Expect('trapA', 'YNYYYYYNYNNYYNYYNYYYN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: in a List repeater the value is that of the current row.
    procedure ShowMandatoryExpr_List_Moves_IsPerRow()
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
        List.Close();
        Observer.Expect('open', 'A YNYY');
        Observer.Expect('B', 'B NYNN');
        Observer.Expect('next', 'C YNYY');
        Observer.Expect('prev', 'B NYNN');
        Observer.Expect('last', 'C YNYY');
        Observer.Expect('first', 'A YNYY');
        Observer.Expect('A', 'A YNYY');
        Observer.Expect('toggle', 'A YNYY');
        Observer.Expect('toggleNext', 'B NYNN');
        Observer.Expect('togglePrev', 'A YNYY');
        Observer.Expect('setB', 'B NYYN');
        Observer.Expect('afterSetA', 'A YNYY');
        Observer.Expect('afterSetB', 'B YNYY');
        Observer.Expect('new', ' YNNN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: in a List opened for view the value is that of the current row.
    procedure ShowMandatoryExpr_List_View_IsPerRow()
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
        Observer.Expect('open', 'A YNYY');
        Observer.Expect('rec B', 'B NYNN');
        Observer.Expect('rec A', 'A YNYY');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: in a ListPart the value is that of the current row.
    procedure ShowMandatoryExpr_ListPart_IsPerRow()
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
        Host.Close();
        Observer.Expect('open', 'A YY');
        Observer.Expect('B', 'B NN');
        Observer.Expect('A', 'A YY');
        Observer.Expect('last', 'C YY');
        Observer.Expect('setB', 'B NY');
        Observer.Expect('afterSetA', 'A YY');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "PGC ShowMand Row";
    begin
        Clear(Observer);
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
    // CLAIM: reading a control with Visible = false raises TestFieldNotFound.
    procedure ShowMandatoryExpr_Card_HiddenControl_RaisesTestFieldNotFound()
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
        Observer.Expect('hidden|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('hidden|code', 'TestFieldNotFound');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadHidden(var Card: TestPage "PGC ShowMand Card"; var Result: Text)
    begin
        Result := YN(Card.HiddenCtl.ShowMandatory());
    end;

    [Test]
    // CLAIM: a Card with a variable-bound control whose expression names a record field does not open.
    procedure ShowMandatoryExpr_Card_Operators_DoesNotOpen()
    var
        P: TestPage "PGC ShowMand Ops";
    begin
        // A control bound to a page variable whose ShowMandatory names a field of the record: the card does not open.
        Initialize();
        asserterror P.OpenEdit();
        Observer.Observe('open|text', GetLastErrorText());
        Observer.Expect('open|text', 'The identifier ''Qty'' could not be found.');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Worksheet repeater evaluates the operators, record fields included.
    procedure ShowMandatoryExpr_Worksheet_Operators_EvaluatesTheOperators()
    var
        P: TestPage "PGC ShowMand Sheet";
    begin
        Initialize();
        Insert('D', false, 1, '');
        P.OpenEdit();
        ReadOpsSheet('A', P);
        P.GoToKey('B');
        ReadOpsSheet('B', P);
        P.GoToKey('C');
        ReadOpsSheet('C', P);
        P.GoToKey('D');
        ReadOpsSheet('D', P);
        P.Close();
        Observer.Expect('A', 'YNNNNYYNYYYYN');
        Observer.Expect('B', 'NNYYYNNNNYNNN');
        Observer.Expect('C', 'YYYYYNNYYYYYN');
        Observer.Expect('D', 'YNNNNYYNNYNNY');
        Observer.Verify();
    end;

    local procedure ReadOpsSheet(Name: Text; var P: TestPage "PGC ShowMand Sheet")
    var
        Result: Text;
    begin
        if not TryReadOpsSheet(P, Result) then
            Observer.ObserveError(Name)
        else
            Observer.Observe(Name, Result);
    end;

    // Order: Or, Eq, Ne, Lt, Le, Ge, IntVar, TextVar, Lit, Flow, XRec, Quoted, Paren.
    [TryFunction]
    local procedure TryReadOpsSheet(var P: TestPage "PGC ShowMand Sheet"; var Result: Text)
    begin
        Result := YN(P.OrCtl.ShowMandatory()) +
            YN(P.EqCtl.ShowMandatory()) +
            YN(P.NeCtl.ShowMandatory()) +
            YN(P.LtCtl.ShowMandatory()) +
            YN(P.LeCtl.ShowMandatory()) +
            YN(P.GeCtl.ShowMandatory()) +
            YN(P.IntVarCtl.ShowMandatory()) +
            YN(P.TextVarCtl.ShowMandatory()) +
            YN(P.LitCtl.ShowMandatory()) +
            YN(P.FlowCtl.ShowMandatory()) +
            YN(P.XRecCtl.ShowMandatory()) +
            YN(P.QuotedCtl.ShowMandatory()) +
            YN(P.ParenCtl.ShowMandatory());
    end;

    [Test]
    // CLAIM: a Document with a variable-bound control whose expression names a record field does not open.
    procedure ShowMandatoryExpr_Document_Operators_DoesNotOpen()
    var
        P: TestPage "PGC ShowMand Doc";
    begin
        // A control bound to a page variable whose ShowMandatory names a field of the record: the document does not open.
        Initialize();
        asserterror P.OpenEdit();
        Observer.Observe('open|text', GetLastErrorText());
        Observer.Expect('open|text', 'The identifier ''Qty'' could not be found.');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: on a new ListPart line the value follows the new record.
    procedure ShowMandatoryExpr_ListPart_New_ReadsTheNewLinesValues()
    var
        Host: TestPage "PGC ShowMand Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.New();
        ReadPart('new', Host);
        Host.Close();
        Observer.Expect('new', ' YN');
        Observer.Verify();
    end;
}
