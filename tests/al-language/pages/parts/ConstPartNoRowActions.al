// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables, pages and tests (LT CNR A).
// Probe (al-runner issue 11290, reported by FBakkensen; review of its fix): actions on a const-linked part whose host stands
//   on no record. Every value comes from BC 28.5. In a value, "rows" is the line table as No.:Qty.
//   C_/L_      CardPart / ListPart.
//   N_P, F_P   Next() / First() reaches a row, then an action of the part. N_H: an action of the host.
//   Ref_       a typed key whose insert raises, Next(), then an action that changes Rec (Qty, QtyX: then Close) or renames it
//              (Key, KeyW: then a quantity typed).
// BC versions: 27, 28, 29

table 72922 "LT CNR A Head" { DataClassification = CustomerContent; fields { field(1; "No."; Code[10]) { } } keys { key(PK; "No.") { } } }
table 72923 "LT CNR A Line" { DataClassification = CustomerContent; fields { field(1; Head; Code[10]) { } field(2; "No."; Code[10]) { } field(3; Qty; Integer) { } } keys { key(PK; Head, "No.") { } } }
page 72924 "LT CNR A PartC" { PageType = CardPart; SourceTable = "LT CNR A Line"; ApplicationArea = All; layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } } }
 actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() begin end; } action(Chg) { ApplicationArea = All; trigger OnAction() begin Rec.Qty := 9; end; } action(Ren) { ApplicationArea = All; trigger OnAction() begin Rec."No." := 'K9'; end; } } }
 trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin if Rec."No." = 'K1' then Error('ins raised'); exit(true); end; }
page 72925 "LT CNR A HostC" { PageType = Card; SourceTable = "LT CNR A Head"; ApplicationArea = All; layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNR A PartC") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
 actions { area(Processing) { action(HAct) { ApplicationArea = All; trigger OnAction() begin end; } } } }
page 72926 "LT CNR A PartL" { PageType = ListPart; SourceTable = "LT CNR A Line"; ApplicationArea = All; layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } } } }
 actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() begin end; } action(Chg) { ApplicationArea = All; trigger OnAction() begin Rec.Qty := 9; end; } action(Ren) { ApplicationArea = All; trigger OnAction() begin Rec."No." := 'K9'; end; } } }
 trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin if Rec."No." = 'K1' then Error('ins raised'); exit(true); end; }
page 72927 "LT CNR A HostL" { PageType = Card; SourceTable = "LT CNR A Head"; ApplicationArea = All; layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNR A PartL") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
 actions { area(Processing) { action(HAct) { ApplicationArea = All; trigger OnAction() begin end; } } } }
codeunit 72928 "LT CNR Action Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure C_N_P()
    begin
        asserterror Run_C_N_P();
        Check(GetLastErrorText(), 'R= s:Yes b=A/1 a=/ x:Yes c=A/1 rows=/A:1/B:2');
    end;

    local procedure Run_C_N_P()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'A';
        L.Qty := 1;
        L.Insert();
        L.Head := 'H1';
        L."No." := 'B';
        L.Qty := 2;
        L.Insert();
        H.OpenEdit();
        A += ' s:' + Format(H.P.Next());
        A += ' b=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        H.P.Act.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' x:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure C_F_P()
    begin
        asserterror Run_C_F_P();
        Check(GetLastErrorText(), 'R= s:No b=/ a=/ x:Yes c=A/1 rows=/A:1/B:2');
    end;

    local procedure Run_C_F_P()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'A';
        L.Qty := 1;
        L.Insert();
        L.Head := 'H1';
        L."No." := 'B';
        L.Qty := 2;
        L.Insert();
        H.OpenEdit();
        A += ' s:' + Format(H.P.First());
        A += ' b=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        H.P.Act.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' x:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure C_N_H()
    begin
        asserterror Run_C_N_H();
        Check(GetLastErrorText(), 'R= s:Yes b=A/1 a=/ x:Yes c=A/1 rows=/A:1/B:2');
    end;

    local procedure Run_C_N_H()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'A';
        L.Qty := 1;
        L.Insert();
        L.Head := 'H1';
        L."No." := 'B';
        L.Qty := 2;
        L.Insert();
        H.OpenEdit();
        A += ' s:' + Format(H.P.Next());
        A += ' b=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        H.HAct.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' x:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure L_F_P()
    begin
        asserterror Run_L_F_P();
        Check(GetLastErrorText(), 'R= s:No b=/0 a=/0 x:No c=/0 rows=/A:1/B:2');
    end;

    local procedure Run_L_F_P()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostL";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'A';
        L.Qty := 1;
        L.Insert();
        L.Head := 'H1';
        L."No." := 'B';
        L.Qty := 2;
        L.Insert();
        H.OpenEdit();
        A += ' s:' + Format(H.P.First());
        A += ' b=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        H.P.Act.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' x:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure C_Ref_Qty()
    begin
        asserterror Run_C_Ref_Qty();
        Check(GetLastErrorText(), 'The row does not exist on the TestPage.');
    end;

    local procedure Run_C_Ref_Qty()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Chg.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' n2:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure C_Ref_QtyX()
    begin
        asserterror Run_C_Ref_QtyX();
        Check(GetLastErrorText(), 'The row does not exist on the TestPage.');
    end;

    local procedure Run_C_Ref_QtyX()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Chg.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        H.Close();
        A += ' closed';
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure C_Ref_Key()
    begin
        asserterror Run_C_Ref_Key();
        Check(GetLastErrorText(), 'The row does not exist on the TestPage.');
    end;

    local procedure Run_C_Ref_Key()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Ren.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' n2:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure C_Ref_KeyW()
    begin
        asserterror Run_C_Ref_KeyW();
        Check(GetLastErrorText(), 'The row does not exist on the TestPage.');
    end;

    local procedure Run_C_Ref_KeyW()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostC";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Ren.Invoke();
        H.P.Qty.SetValue(5);
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' n2:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure L_Ref_Qty()
    begin
        asserterror Run_L_Ref_Qty();
        Check(GetLastErrorText(), 'R= n:No a=K1/0 n2:No c=K1/0 rows=/L1:8');
    end;

    local procedure Run_L_Ref_Qty()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostL";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Chg.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' n2:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure L_Ref_QtyX()
    begin
        asserterror Run_L_Ref_QtyX();
        Check(GetLastErrorText(), 'R= n:No a=K1/0 closed rows=/L1:8');
    end;

    local procedure Run_L_Ref_QtyX()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostL";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Chg.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        H.Close();
        A += ' closed';
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure L_Ref_Key()
    begin
        asserterror Run_L_Ref_Key();
        Check(GetLastErrorText(), 'R= n:No a=K1/0 n2:No c=K1/0 rows=/L1:8');
    end;

    local procedure Run_L_Ref_Key()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostL";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Ren.Invoke();
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' n2:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    [Test]
    procedure L_Ref_KeyW()
    begin
        asserterror Run_L_Ref_KeyW();
        Check(GetLastErrorText(), 'R= n:No a=K1/5 n2:No c=K1/5 rows=/L1:8');
    end;

    local procedure Run_L_Ref_KeyW()
    var
        L: Record "LT CNR A Line";
        H: TestPage "LT CNR A HostL";
        A: Text;
    begin
        L.DeleteAll();
        L.Head := 'H1';
        L."No." := 'L1';
        L.Qty := 8;
        L.Insert();
        H.OpenEdit();
        H.P."No.".SetValue('K1');
        A += ' n:' + Format(H.P.Next());
        H.P.Ren.Invoke();
        H.P.Qty.SetValue(5);
        A += ' a=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        A += ' n2:' + Format(H.P.Next());
        A += ' c=' + H.P."No.".Value() + '/' + H.P.Qty.Value();
        Error('R=%1 rows=%2', A, Rows());
    end;

    local procedure Rows(): Text
    var
        L: Record "LT CNR A Line";
        T: Text;
    begin
        if L.FindSet() then repeat T += '/' + L."No." + ':' + Format(L.Qty); until L.Next() = 0; exit(T);
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('r', Actual);
        Observer.Expect('r', Expected);
        Observer.Verify();
    end;
}
