// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showmandatory-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 89700, page 89701, test codeunit 89702
// Probe (al-runner issue 12006): what ShowMandatory() answers when several controls of one table field state an expression,
// and what a later control of that field without the property answers after two and after five of them.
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

codeunit 89702 "PGC ShowMandSib Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    // CLAIM: each computed control answers its own expression, and the control without the property answers No, after two or
    // five computed controls of its field, all true, all false or mixed.
    procedure ShowMandSib_Card_SeveralExpressionsOnOneField()
    var
        Row: Record "PGC ShowMandSib Row";
        P: TestPage "PGC ShowMandSib Card";
        Result: Text;
    begin
        Clear(Observer);
        Row.DeleteAll();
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

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}
