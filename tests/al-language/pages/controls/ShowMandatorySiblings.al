// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showmandatory-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 89700 and 67298, pages 89701, 67299 and 67324, test codeunit 89702
// Probe (al-runner issue 12006): what ShowMandatory() answers when several controls of one table field state an
// expression, and what a later control of that field without the property answers after two and after five of them. The
// second page asks the same of fields with no such later control, after OpenView, OpenNew, on an empty table, after row
// moves and after writes, and with a computed control that is not editable or not enabled and a control bound to a page
// variable between. Page 67324 asks what a later control without the property answers when it is itself not editable or
// not enabled.
// local object: the controls of one field are what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

table 89700 "PGC ShowMandSib Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; A; Text[10]) { }
        field(3; B; Text[10]) { }
        field(4; C; Text[10]) { }
        field(5; D; Text[10]) { }
        field(6; E; Text[10]) { }
        field(7; F; Text[10]) { }
        field(8; G; Text[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 89701 "PGC ShowMandSib Card"
{
    PageType = Card;
    SourceTable = "PGC ShowMandSib Row";

    layout
    {
        area(Content)
        {
            field(A1; Rec.A) { ApplicationArea = All; ShowMandatory = VarF; }
            field(A2; Rec.A) { ApplicationArea = All; ShowMandatory = VarF; }
            field(APlain; Rec.A) { ApplicationArea = All; }
            field(B1; Rec.B) { ApplicationArea = All; ShowMandatory = VarT; }
            field(B2; Rec.B) { ApplicationArea = All; ShowMandatory = VarT; }
            field(BPlain; Rec.B) { ApplicationArea = All; }
            field(C1; Rec.C) { ApplicationArea = All; ShowMandatory = VarF; }
            field(C2; Rec.C) { ApplicationArea = All; ShowMandatory = VarT; }
            field(CPlain; Rec.C) { ApplicationArea = All; }
            field(D1; Rec.D) { ApplicationArea = All; ShowMandatory = VarT; }
            field(D2; Rec.D) { ApplicationArea = All; ShowMandatory = VarF; }
            field(DPlain; Rec.D) { ApplicationArea = All; }
            field(E1; Rec.E) { ApplicationArea = All; ShowMandatory = VarF; }
            field(E2; Rec.E) { ApplicationArea = All; ShowMandatory = VarT; }
            field(E3; Rec.E) { ApplicationArea = All; ShowMandatory = VarF; }
            field(E4; Rec.E) { ApplicationArea = All; ShowMandatory = VarT; }
            field(E5; Rec.E) { ApplicationArea = All; ShowMandatory = VarF; }
            field(EPlain; Rec.E) { ApplicationArea = All; }
            field(F1; Rec.F) { ApplicationArea = All; ShowMandatory = VarT; }
            field(F2; Rec.F) { ApplicationArea = All; ShowMandatory = VarT; }
            field(F3; Rec.F) { ApplicationArea = All; ShowMandatory = VarT; }
            field(F4; Rec.F) { ApplicationArea = All; ShowMandatory = VarT; }
            field(F5; Rec.F) { ApplicationArea = All; ShowMandatory = VarT; }
            field(FPlain; Rec.F) { ApplicationArea = All; }
            field(G1; Rec.G) { ApplicationArea = All; ShowMandatory = VarF; }
            field(G2; Rec.G) { ApplicationArea = All; ShowMandatory = VarF; }
            field(G3; Rec.G) { ApplicationArea = All; ShowMandatory = VarF; }
            field(G4; Rec.G) { ApplicationArea = All; ShowMandatory = VarF; }
            field(G5; Rec.G) { ApplicationArea = All; ShowMandatory = VarF; }
            field(GPlain; Rec.G) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        VarT := true;
    end;

    var
        VarT: Boolean;
        VarF: Boolean;
}

table 67298 "PGC ShowMandState Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Flag; Boolean) { }
        field(3; A; Text[10]) { }
        field(4; B; Text[10]) { }
        field(5; C; Text[10]) { }
        field(6; D; Text[10]) { }
        field(7; E; Text[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 67299 "PGC ShowMandState Card"
{
    PageType = Card;
    SourceTable = "PGC ShowMandState Row";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(FlagCtl; Rec.Flag)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    SetVars();
                end;
            }
            field(A1; Rec.A) { ApplicationArea = All; ShowMandatory = VarA; }
            field(A2; Rec.A) { ApplicationArea = All; ShowMandatory = VarB; }
            field(B1; Rec.B) { ApplicationArea = All; ShowMandatory = VarA; }
            field(B2; Rec.B) { ApplicationArea = All; ShowMandatory = VarB; }
            field(B3; Rec.B) { ApplicationArea = All; ShowMandatory = VarA; }
            field(B4; Rec.B) { ApplicationArea = All; ShowMandatory = VarB; }
            field(B5; Rec.B) { ApplicationArea = All; ShowMandatory = VarA; }
            field(C1; Rec.C) { ApplicationArea = All; ShowMandatory = VarA; }
            field(C2; Rec.C) { ApplicationArea = All; ShowMandatory = VarB; }
            field(CPlain; Rec.C) { ApplicationArea = All; }
            field(D1; Rec.D) { ApplicationArea = All; ShowMandatory = VarA; }
            field(D2; Rec.D) { ApplicationArea = All; ShowMandatory = VarB; }
            field(D3; Rec.D) { ApplicationArea = All; ShowMandatory = VarA; }
            field(D4; Rec.D) { ApplicationArea = All; ShowMandatory = VarB; }
            field(D5; Rec.D) { ApplicationArea = All; ShowMandatory = VarA; }
            field(DPlain; Rec.D) { ApplicationArea = All; }
            field(E1; Rec.E) { ApplicationArea = All; ShowMandatory = VarA; Editable = false; }
            field(E2; Rec.E) { ApplicationArea = All; ShowMandatory = VarB; Enabled = false; }
            field(Between; VarText) { ApplicationArea = All; }
            field(EPlain; Rec.E) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    trigger OnAfterGetRecord()
    begin
        SetVars();
    end;

    local procedure SetVars()
    begin
        VarA := Rec.Flag;
        VarB := not Rec.Flag;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[10];
}

page 67324 "PGC ShowMandPlain Card"
{
    PageType = Card;
    SourceTable = "PGC ShowMandState Row";

    layout
    {
        area(Content)
        {
            field(A1; Rec.A) { ApplicationArea = All; ShowMandatory = VarT; }
            field(APlain; Rec.A) { ApplicationArea = All; Editable = false; }
            field(B1; Rec.B) { ApplicationArea = All; ShowMandatory = VarF; }
            field(B2; Rec.B) { ApplicationArea = All; ShowMandatory = VarT; }
            field(BPlain; Rec.B) { ApplicationArea = All; Enabled = false; }
        }
    }

    trigger OnOpenPage()
    begin
        VarT := true;
    end;

    var
        VarT: Boolean;
        VarF: Boolean;
}

codeunit 89702 "PGC ShowMandSib Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Assert: Codeunit Assert;

    [Test]
    // CLAIM: each computed control answers its own expression, and the control without the property answers No, after two or
    // five computed controls of its field, all true, all false or mixed.
    procedure ShowMandSib_Card_SeveralExpressionsOnOneField()
    var
        Row: Record "PGC ShowMandSib Row";
        P: TestPage "PGC ShowMandSib Card";
        Result: Text;
    begin
        Initialize();
        Row."No." := 'A';
        Row.Insert();
        P.OpenEdit();
        if not TryReadA(P, Result) then
            Observer.ObserveError('A')
        else
            Observer.Observe('A', Result);
        if not TryReadB(P, Result) then
            Observer.ObserveError('B')
        else
            Observer.Observe('B', Result);
        if not TryReadC(P, Result) then
            Observer.ObserveError('C')
        else
            Observer.Observe('C', Result);
        if not TryReadD(P, Result) then
            Observer.ObserveError('D')
        else
            Observer.Observe('D', Result);
        if not TryReadE(P, Result) then
            Observer.ObserveError('E')
        else
            Observer.Observe('E', Result);
        if not TryReadF(P, Result) then
            Observer.ObserveError('F')
        else
            Observer.Observe('F', Result);
        if not TryReadG(P, Result) then
            Observer.ObserveError('G')
        else
            Observer.Observe('G', Result);
        P.Close();
        Observer.Expect('A', 'NNN');
        Observer.Expect('B', 'YYN');
        Observer.Expect('C', 'NYN');
        Observer.Expect('D', 'YNN');
        Observer.Expect('E', 'NYNYNN');
        Observer.Expect('F', 'YYYYYN');
        Observer.Expect('G', 'NNNNNN');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadA(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.A1.ShowMandatory()) +
            YN(P.A2.ShowMandatory()) +
            YN(P.APlain.ShowMandatory());
    end;

    [TryFunction]
    local procedure TryReadB(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.B1.ShowMandatory()) +
            YN(P.B2.ShowMandatory()) +
            YN(P.BPlain.ShowMandatory());
    end;

    [TryFunction]
    local procedure TryReadC(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.C1.ShowMandatory()) +
            YN(P.C2.ShowMandatory()) +
            YN(P.CPlain.ShowMandatory());
    end;

    [TryFunction]
    local procedure TryReadD(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.D1.ShowMandatory()) +
            YN(P.D2.ShowMandatory()) +
            YN(P.DPlain.ShowMandatory());
    end;

    [TryFunction]
    local procedure TryReadE(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.E1.ShowMandatory()) +
            YN(P.E2.ShowMandatory()) +
            YN(P.E3.ShowMandatory()) +
            YN(P.E4.ShowMandatory()) +
            YN(P.E5.ShowMandatory()) +
            YN(P.EPlain.ShowMandatory());
    end;

    [TryFunction]
    local procedure TryReadF(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.F1.ShowMandatory()) +
            YN(P.F2.ShowMandatory()) +
            YN(P.F3.ShowMandatory()) +
            YN(P.F4.ShowMandatory()) +
            YN(P.F5.ShowMandatory()) +
            YN(P.FPlain.ShowMandatory());
    end;

    [TryFunction]
    local procedure TryReadG(var P: TestPage "PGC ShowMandSib Card"; var Result: Text)
    begin
        Result := YN(P.G1.ShowMandatory()) +
            YN(P.G2.ShowMandatory()) +
            YN(P.G3.ShowMandatory()) +
            YN(P.G4.ShowMandatory()) +
            YN(P.G5.ShowMandatory()) +
            YN(P.GPlain.ShowMandatory());
    end;

    [Test]
    // CLAIM: after OpenEdit and after row moves, each computed control answers its own expression for the row the card
    // stands on, with or without a later control of the field that states no property.
    procedure ShowMandState_Card_OpenEdit_Moves()
    var
        P: TestPage "PGC ShowMandState Card";
    begin
        Initialize();
        InsertRows();
        P.OpenEdit();
        ObserveState(P, 'first');
        P.Next();
        ObserveState(P, 'next');
        P.Previous();
        ObserveState(P, 'previous');
        P.Close();
        Observer.Expect('first', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Expect('next', 'NY.NYNYN.NYN.NYNYNN.NYN');
        Observer.Expect('previous', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: after OpenView and a row move each computed control answers its own expression for the row the card stands on, and
    // a control without the property answers No.
    procedure ShowMandState_Card_OpenView_Moves()
    var
        P: TestPage "PGC ShowMandState Card";
    begin
        Initialize();
        InsertRows();
        P.OpenView();
        ObserveState(P, 'first');
        P.Next();
        ObserveState(P, 'next');
        P.Close();
        Observer.Expect('first', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Expect('next', 'NY.NYNYN.NYN.NYNYNN.NYN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: on a new record each computed control answers its variable as OnOpenPage left it, and after validated
    // writes its expression's new value; a control without the property answers No.
    procedure ShowMandState_Card_OpenNew_Writes()
    var
        P: TestPage "PGC ShowMandState Card";
    begin
        Initialize();
        P.OpenNew();
        ObserveState(P, 'new');
        P.NoCtl.SetValue('N');
        P.FlagCtl.SetValue(false);
        ObserveState(P, 'false');
        P.FlagCtl.SetValue(true);
        ObserveState(P, 'true');
        P.Close();
        Observer.Expect('new', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Expect('false', 'NY.NYNYN.NYN.NYNYNN.NYN');
        Observer.Expect('true', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: on a card with no row each computed control answers its variable as OnOpenPage left it, and a control
    // without the property answers No.
    procedure ShowMandState_Card_Empty()
    var
        P: TestPage "PGC ShowMandState Card";
    begin
        Initialize();
        P.OpenEdit();
        ObserveState(P, 'empty');
        P.Close();
        Observer.Expect('empty', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: after a validated write each computed control answers its expression's new value.
    procedure ShowMandState_Card_OpenEdit_Writes()
    var
        P: TestPage "PGC ShowMandState Card";
    begin
        Initialize();
        InsertRows();
        P.OpenEdit();
        P.FlagCtl.SetValue(false);
        ObserveState(P, 'false');
        P.FlagCtl.SetValue(true);
        ObserveState(P, 'true');
        P.Close();
        Observer.Expect('false', 'NY.NYNYN.NYN.NYNYNN.NYN');
        Observer.Expect('true', 'YN.YNYNY.YNN.YNYNYN.YNN');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a control without the property that states Editable = false or Enabled = false answers No after a computed
    // control of its field, as an editable and enabled one does.
    procedure ShowMandState_ShowMandatory_PlainNotEditableOrEnabled_IsNo()
    var
        P: TestPage "PGC ShowMandPlain Card";
        Result: Text;
    begin
        Initialize();
        P.OpenEdit();
        Result := YN(P.A1.ShowMandatory()) + YN(P.APlain.ShowMandatory()) + '.' +
            YN(P.B1.ShowMandatory()) + YN(P.B2.ShowMandatory()) + YN(P.BPlain.ShowMandatory());
        P.Close();
        Assert.AreEqual('YN.NYN', Result, 'ShowMandatory of A1, APlain, B1, B2, BPlain');
    end;

    local procedure Initialize()
    var
        Row: Record "PGC ShowMandSib Row";
        StateRow: Record "PGC ShowMandState Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
        StateRow.DeleteAll();
    end;

    local procedure InsertRows()
    var
        Row: Record "PGC ShowMandState Row";
    begin
        Row."No." := 'A';
        Row.Flag := true;
        Row.Insert();
        Row."No." := 'B';
        Row.Flag := false;
        Row.Insert();
    end;

    local procedure ObserveState(var P: TestPage "PGC ShowMandState Card"; Step: Text)
    var
        Result: Text;
    begin
        if not TryReadState(P, Result) then
            Observer.ObserveError(Step)
        else
            Observer.Observe(Step, Result);
    end;

    [TryFunction]
    local procedure TryReadState(var P: TestPage "PGC ShowMandState Card"; var Result: Text)
    begin
        Result := YN(P.A1.ShowMandatory()) + YN(P.A2.ShowMandatory()) + '.' +
            YN(P.B1.ShowMandatory()) + YN(P.B2.ShowMandatory()) + YN(P.B3.ShowMandatory()) +
            YN(P.B4.ShowMandatory()) + YN(P.B5.ShowMandatory()) + '.' +
            YN(P.C1.ShowMandatory()) + YN(P.C2.ShowMandatory()) + YN(P.CPlain.ShowMandatory()) + '.' +
            YN(P.D1.ShowMandatory()) + YN(P.D2.ShowMandatory()) + YN(P.D3.ShowMandatory()) +
            YN(P.D4.ShowMandatory()) + YN(P.D5.ShowMandatory()) + YN(P.DPlain.ShowMandatory()) + '.' +
            YN(P.E1.ShowMandatory()) + YN(P.E2.ShowMandatory()) + YN(P.EPlain.ShowMandatory());
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}
