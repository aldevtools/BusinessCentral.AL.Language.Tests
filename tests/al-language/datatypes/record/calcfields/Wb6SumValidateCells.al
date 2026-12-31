// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160).
// local object: the source tables' primary keys and the FlowFields' CalcFormulas are what is measured
// Probe (an outside suite, issue 6924): Validate on a Sum FlowField, one cell per CalcFormula condition kind, source key shape and
// FlowField type. It adds to Wb6SumValidateEmptySource.al, which holds the empty-source and the plain rows cells.
// Probe: written against BC 28.5 and 29.0 (standalone app, both gave the same result in every cell).
// Test names end in the cell kind: z0E / z0R = the value does not change (0 without source rows / the CalcFields result with rows),
// nE / nR = the value 100 is validated without / with source rows.
// Facts:
// - Value unchanged: no source row is written and no key or condition is checked. An Integer, BigInteger or Duration sum (also
//   negated, or on a record switched to another company) raises its type error even then.
// - Such a sum with a TableRelation: an unmet relation raises first. A field OnValidate runs before the type error.
// - A changed value: the new source row gets the values of field() (a parent FlowField is calculated) and const() conditions, the
//   lowest value of a FlowFilter or field(filter()) filter, and the upper bound of field(upperlimit()).
// - A filter without an inclusive range ('<>A', '*', two filter groups that do not overlap) raises the filter error. A condition on a
//   source FlowField raises that FlowField's type error.
// - A source primary key that is not one Integer field raises the key error.
// - Two conditions on one source field: const('A') with filter('A|B') writes A, two field() conditions with A and B report 'B&A',
//   field() with filter(<>'X') reports '<>X'.
// BC versions: 27, 28, 29

table 70054 "C Cfg"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Kind; Code[10]) { }
    }
    keys { key(PK; "No.") { } }
}

table 70055 "C S"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Parent No."; Integer) { }
        field(3; Amount; Decimal) { }
        field(4; Kind; Code[10]) { }
        field(5; Num; Integer) { }
        field(6; Opt; Option) { OptionMembers = A,B,C; }
        field(7; "Post Date"; Date) { }
        field(8; Flag; Boolean) { }
        field(9; SKind; Code[10]) { FieldClass = FlowField; CalcFormula = lookup("C Cfg".Kind where("No." = field("Entry No."))); }
    }
    keys { key(PK; "Entry No.") { } }
}

table 70056 "C P"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; PKind; Code[10]) { }
        field(3; PKind2; Code[10]) { }
        field(4; CfgNo; Integer) { }
        field(5; Tot; Code[20]) { }
        field(6; PKindFlow; Code[10]) { FieldClass = FlowField; CalcFormula = lookup("C Cfg".Kind where("No." = field(CfgNo))); }
        field(10; Flow; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = field("Kind Filter"))); }
        field(11; ParentFF; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = field(PKindFlow))); }
        field(12; Upper; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), "Post Date" = field(upperlimit("Date Filter")))); }
        field(13; FltFld; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = field(filter(Tot)))); }
        field(14; CInt; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Num = const(7))); }
        field(15; COpt; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Opt = const(B))); }
        field(16; CBool; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Flag = const(false))); }
        field(17; Wild; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = filter('A*'))); }
        field(18; Star; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = filter('*'))); }
        field(19; SrcFF; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), SKind = const('A'))); }
        field(20; TwoC; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = const('A'), Kind = filter('A|B'))); }
        field(21; TwoF; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = field(PKind), Kind = field(PKind2))); }
        field(22; Mix; Decimal) { FieldClass = FlowField; CalcFormula = sum("C S".Amount where("Parent No." = field("No."), Kind = field(PKind), Kind = filter(<> 'X'))); }
        field(30; "Kind Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(31; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "No.") { } }
}

table 70057 "W RI" { DataClassification = SystemMetadata; fields { field(1; K; Integer) { } } keys { key(PK; K) { } } }
table 70058 "W RB" { DataClassification = SystemMetadata; fields { field(1; K; BigInteger) { } } keys { key(PK; K) { } } }
table 70059 "W RD" { DataClassification = SystemMetadata; fields { field(1; K; Duration) { } } keys { key(PK; K) { } } }

table 70060 "W S"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Parent No."; Integer) { }
        field(4; IA; Integer) { }
        field(5; BA; BigInteger) { }
        field(6; DA; Duration) { }
    }
    keys { key(PK; "Entry No.") { } }
}

table 70061 "W P"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(11; SumInt; Integer) { FieldClass = FlowField; CalcFormula = sum("W S".IA where("Parent No." = field("No."))); }
        field(12; SumBig; BigInteger) { FieldClass = FlowField; CalcFormula = sum("W S".BA where("Parent No." = field("No."))); }
        field(13; SumDur; Duration) { FieldClass = FlowField; CalcFormula = sum("W S".DA where("Parent No." = field("No."))); }
        field(14; NegInt; Integer) { FieldClass = FlowField; CalcFormula = - sum("W S".IA where("Parent No." = field("No."))); }
        field(15; NegBig; BigInteger) { FieldClass = FlowField; CalcFormula = - sum("W S".BA where("Parent No." = field("No."))); }
        field(16; NegDur; Duration) { FieldClass = FlowField; CalcFormula = - sum("W S".DA where("Parent No." = field("No."))); }
        field(17; RInt; Integer) { FieldClass = FlowField; CalcFormula = sum("W S".IA where("Parent No." = field("No."))); TableRelation = "W RI"; }
        field(18; RBig; BigInteger) { FieldClass = FlowField; CalcFormula = sum("W S".BA where("Parent No." = field("No."))); TableRelation = "W RB"; }
        field(19; RDur; Duration) { FieldClass = FlowField; CalcFormula = sum("W S".DA where("Parent No." = field("No."))); TableRelation = "W RD"; }
        field(20; HInt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("W S".IA where("Parent No." = field("No.")));
            trigger OnValidate()
            begin
                Error('OnValidate ran %1', HInt);
            end;
        }
    }
    keys { key(PK; "No.") { } }
}

table 70062 "K Three" { DataClassification = SystemMetadata; fields { field(1; K1; Integer) { } field(2; K2; Integer) { } field(3; K3; Integer) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1, K2, K3) { } } }
table 70063 "K Four" { DataClassification = SystemMetadata; fields { field(1; K1; Integer) { } field(2; K2; Code[10]) { } field(3; K3; Date) { } field(4; K4; Integer) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1, K2, K3, K4) { } } }
table 70066 "K DateInt" { DataClassification = SystemMetadata; fields { field(1; K1; Date) { } field(2; K2; Integer) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1, K2) { } } }
table 70067 "K GuidInt" { DataClassification = SystemMetadata; fields { field(1; K1; Guid) { } field(2; K2; Integer) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1, K2) { } } }
table 70068 "K CodeInt" { DataClassification = SystemMetadata; fields { field(1; K1; Code[10]) { } field(2; K2; Integer) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1, K2) { } } }
table 70069 "K Date" { DataClassification = SystemMetadata; fields { field(1; K1; Date) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1) { } } }
table 70070 "K Text" { DataClassification = SystemMetadata; fields { field(1; K1; Text[10]) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1) { } } }
table 70071 "K Dec" { DataClassification = SystemMetadata; fields { field(1; K1; Decimal) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1) { } } }
table 70072 "K Bool" { DataClassification = SystemMetadata; fields { field(1; K1; Boolean) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1) { } } }
table 70073 "K DateTime" { DataClassification = SystemMetadata; fields { field(1; K1; DateTime) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1) { } } }
table 70074 "K Time" { DataClassification = SystemMetadata; fields { field(1; K1; Time) { } field(20; "Parent No."; Integer) { } field(21; Amount; Decimal) { } } keys { key(PK; K1) { } } }

table 70075 "K P"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(11; Three; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Three".Amount where("Parent No." = field("No."))); }
        field(12; Four; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Four".Amount where("Parent No." = field("No."))); }
        field(13; DateInt; Decimal) { FieldClass = FlowField; CalcFormula = sum("K DateInt".Amount where("Parent No." = field("No."))); }
        field(14; GuidInt; Decimal) { FieldClass = FlowField; CalcFormula = sum("K GuidInt".Amount where("Parent No." = field("No."))); }
        field(15; CodeInt; Decimal) { FieldClass = FlowField; CalcFormula = sum("K CodeInt".Amount where("Parent No." = field("No."))); }
        field(16; DateKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Date".Amount where("Parent No." = field("No."))); }
        field(17; TextKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Text".Amount where("Parent No." = field("No."))); }
        field(18; DecKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Dec".Amount where("Parent No." = field("No."))); }
        field(19; BoolKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Bool".Amount where("Parent No." = field("No."))); }
        field(20; DateTimeKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("K DateTime".Amount where("Parent No." = field("No."))); }
        field(21; TimeKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("K Time".Amount where("Parent No." = field("No."))); }
    }
    keys { key(PK; "No.") { } }
}

codeunit 70102 "WB6 Sum Validate Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Done: Boolean;
        After: Text;
        OtherCompanyTok: Label 'WB6 SUMVAL CO', Locked = true;

    local procedure Seed(N: Integer; K: Code[10]; A: Decimal; Nm: Integer; O: Option A,B,C; D: Date; Fl: Boolean)
    var
        S: Record "C S";
    begin
        S.Init();
        S."Entry No." := N;
        S."Parent No." := 1;
        S.Kind := K;
        S.Amount := A;
        S.Num := Nm;
        S.Opt := O;
        S."Post Date" := D;
        S.Flag := Fl;
        S.Insert();
    end;

    local procedure Rows() T: Text
    var
        S: Record "C S";
    begin
        T := 'n=' + Format(S.Count());
        if S.FindSet() then
            repeat
                T += ';' + Format(S."Entry No.") + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + '|' + S.Kind + '|' + Format(S.Num) + '|' + Format(S.Opt, 0, 2) + '|' + Format(S."Post Date", 0, 9) + '|' + Format(S.Flag, 0, 9);
            until S.Next() = 0;
    end;

    local procedure Calc(var P: Record "C P"; F: Integer): Decimal
    begin
        case F of
            10: begin P.CalcFields(Flow); exit(P.Flow); end;
            11: begin P.CalcFields(ParentFF); exit(P.ParentFF); end;
            12: begin P.CalcFields(Upper); exit(P.Upper); end;
            13: begin P.CalcFields(FltFld); exit(P.FltFld); end;
            14: begin P.CalcFields(CInt); exit(P.CInt); end;
            15: begin P.CalcFields(COpt); exit(P.COpt); end;
            16: begin P.CalcFields(CBool); exit(P.CBool); end;
            17: begin P.CalcFields(Wild); exit(P.Wild); end;
            18: begin P.CalcFields(Star); exit(P.Star); end;
            19: begin P.CalcFields(SrcFF); exit(P.SrcFF); end;
            20: begin P.CalcFields(TwoC); exit(P.TwoC); end;
            21: begin P.CalcFields(TwoF); exit(P.TwoF); end;
            22: begin P.CalcFields(Mix); exit(P.Mix); end;
        end;
    end;

    local procedure Value(var P: Record "C P"; F: Integer): Decimal
    begin
        case F of
            10: exit(P.Flow);
            11: exit(P.ParentFF);
            12: exit(P.Upper);
            13: exit(P.FltFld);
            14: exit(P.CInt);
            15: exit(P.COpt);
            16: exit(P.CBool);
            17: exit(P.Wild);
            18: exit(P.Star);
            19: exit(P.SrcFF);
            20: exit(P.TwoC);
            21: exit(P.TwoF);
            22: exit(P.Mix);
        end;
    end;

    local procedure Val(var P: Record "C P"; F: Integer; V: Decimal)
    begin
        case F of
            10: P.Validate(Flow, V);
            11: P.Validate(ParentFF, V);
            12: P.Validate(Upper, V);
            13: P.Validate(FltFld, V);
            14: P.Validate(CInt, V);
            15: P.Validate(COpt, V);
            16: P.Validate(CBool, V);
            17: P.Validate(Wild, V);
            18: P.Validate(Star, V);
            19: P.Validate(SrcFF, V);
            20: P.Validate(TwoC, V);
            21: P.Validate(TwoF, V);
            22: P.Validate(Mix, V);
        end;
    end;

    // K = 'z0E' | 'z0R' | 'nE' | 'nR': value unchanged or not, source rows or not.
    local procedure Cell(F: Integer; K: Text; Mode: Text): Text
    var
        P: Record "C P";
        S: Record "C S";
        Cfg: Record "C Cfg";
        V: Decimal;
        M: Text;
    begin
        S.DeleteAll();
        Cfg.DeleteAll();
        P.DeleteAll();
        Cfg."No." := 1;
        Cfg.Kind := 'A';
        Cfg.Insert();
        Cfg."No." := 2;
        Cfg.Kind := 'B';
        Cfg.Insert();
        P.Init();
        P."No." := 1;
        P.PKind := 'A';
        P.PKind2 := 'A';
        P.CfgNo := 1;
        P.Tot := 'A|B';
        P.Insert();
        if K in ['z0R', 'nR'] then begin
            Seed(1, 'A', 5, 7, 1, 20260110D, true);
            Seed(2, 'B', 3, 8, 0, 20260220D, false);
        end;
        Commit();
        case Mode of
            'one': P.SetRange("Kind Filter", 'A');
            'ne': P.SetFilter("Kind Filter", '<>A');
            'nene': P.SetFilter("Kind Filter", '<>A&<>B');
            'or': P.SetFilter("Kind Filter", 'B|A');
            'rng': P.SetRange("Kind Filter", 'A', 'B');
            'g2o':
                begin
                    P.SetFilter("Kind Filter", 'A|B');
                    P.FilterGroup(2);
                    P.SetFilter("Kind Filter", 'B|C');
                    P.FilterGroup(0);
                end;
            'g2d':
                begin
                    P.SetFilter("Kind Filter", 'A');
                    P.FilterGroup(2);
                    P.SetFilter("Kind Filter", 'B');
                    P.FilterGroup(0);
                end;
            'drng': P.SetRange("Date Filter", 20260101D, 20260131D);
            'done': P.SetRange("Date Filter", 20260110D);
            'tA': P.Tot := 'A';
            'tblank': P.Tot := '';
            'tne': P.Tot := '<>A';
            'calc': begin P.CfgNo := 2; P.CalcFields(PKindFlow); end;
            'cfg2': P.CfgNo := 2;
            'stale': begin P.CfgNo := 2; P.PKindFlow := 'A'; end;
            'cfg9': P.CfgNo := 9;
            'diff': P.PKind2 := 'B';
        end;
        if K = 'z0R' then
            V := Calc(P, F);
        if K in ['nE', 'nR'] then
            V := 100;
        Done := false;
        After := '';
        asserterror
        begin
            Val(P, F, V);
            Done := true;
            After := 'v=' + Format(Value(P, F), 0, 9) + ' calc=' + Format(Calc(P, F), 0, 9) + ' ' + Rows();
            Error('NOERR');
        end;
        if Done then
            M := 'ok in=' + Format(V, 0, 9) + ' ' + After
        else
            M := 'err in=' + Format(V, 0, 9) + ' v=' + Format(Value(P, F), 0, 9) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        exit(M);
    end;

    local procedure WholeRows() T: Text
    var
        S: Record "W S";
    begin
        T := 'n=' + Format(S.Count());
        if S.FindSet() then
            repeat
                T += ';' + Format(S."Entry No.") + '|' + Format(S."Parent No.") + '|' + Format(S.IA) + '|' + Format(S.BA) + '|' + Format(S.DA / 1, 0, 9);
            until S.Next() = 0;
    end;

    local procedure WholeValue(var P: Record "W P"; F: Integer): Decimal
    begin
        case F of
            11: exit(P.SumInt);
            12: exit(P.SumBig);
            13: exit(P.SumDur / 1);
            14: exit(P.NegInt);
            15: exit(P.NegBig);
            16: exit(P.NegDur / 1);
            17: exit(P.RInt);
            18: exit(P.RBig);
            19: exit(P.RDur / 1);
            20: exit(P.HInt);
        end;
    end;

    local procedure WholeVal(var P: Record "W P"; F: Integer; V: Integer)
    var
        B: BigInteger;
        D: Duration;
    begin
        B := V;
        D := V;
        case F of
            11: P.Validate(SumInt, V);
            12: P.Validate(SumBig, B);
            13: P.Validate(SumDur, D);
            14: P.Validate(NegInt, V);
            15: P.Validate(NegBig, B);
            16: P.Validate(NegDur, D);
            17: P.Validate(RInt, V);
            18: P.Validate(RBig, B);
            19: P.Validate(RDur, D);
            20: P.Validate(HInt, V);
        end;
    end;

    local procedure WholeCell(F: Integer; HasRows: Boolean; V: Integer; OtherCompany: Boolean): Text
    var
        P: Record "W P";
        S: Record "W S";
        RI: Record "W RI";
        RB: Record "W RB";
        RD: Record "W RD";
        Company: Record Company;
        M: Text;
    begin
        S.DeleteAll();
        P.DeleteAll();
        RI.DeleteAll();
        RB.DeleteAll();
        RD.DeleteAll();
        RI.K := 5;
        RI.Insert();
        RB.K := 5;
        RB.Insert();
        RD.K := 5;
        RD.Insert();
        P.Init();
        P."No." := 1;
        P.Insert();
        if HasRows then begin
            S.Init();
            S."Entry No." := 1;
            S."Parent No." := 1;
            S.IA := 5;
            S.BA := 5;
            S.DA := 5;
            S.Insert();
        end;
        if OtherCompany then begin
            if Company.Get(OtherCompanyTok) then
                Company.Delete(true);
            Company.Init();
            Company.Name := OtherCompanyTok;
            Company.Insert();
        end;
        Commit();
        if OtherCompany then
            P.ChangeCompany(OtherCompanyTok);
        Done := false;
        After := '';
        asserterror
        begin
            WholeVal(P, F, V);
            Done := true;
            After := 'v=' + Format(WholeValue(P, F), 0, 9) + ' ' + WholeRows();
            Error('NOERR');
        end;
        if Done then
            M := 'ok in=' + Format(V) + ' ' + After
        else
            M := 'err in=' + Format(V) + ' v=' + Format(WholeValue(P, F), 0, 9) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if OtherCompany then begin
            Company.Get(OtherCompanyTok);
            Company.Delete(true);
        end;
        exit(M);
    end;

    local procedure Reset(HasRows: Boolean)
    var
        T3: Record "K Three";
        T4: Record "K Four";
        DI: Record "K DateInt";
        GI: Record "K GuidInt";
        CI: Record "K CodeInt";
        DK: Record "K Date";
        TK: Record "K Text";
        NK: Record "K Dec";
        BK: Record "K Bool";
        DT: Record "K DateTime";
        TM: Record "K Time";
    begin
        T3.DeleteAll();
        T4.DeleteAll();
        DI.DeleteAll();
        GI.DeleteAll();
        CI.DeleteAll();
        DK.DeleteAll();
        TK.DeleteAll();
        NK.DeleteAll();
        BK.DeleteAll();
        DT.DeleteAll();
        TM.DeleteAll();
        if not HasRows then
            exit;
        T3."Parent No." := 1;
        T3.Amount := 5;
        T3.Insert();
        T4."Parent No." := 1;
        T4.Amount := 5;
        T4.Insert();
        DI."Parent No." := 1;
        DI.Amount := 5;
        DI.Insert();
        GI."Parent No." := 1;
        GI.Amount := 5;
        GI.Insert();
        CI."Parent No." := 1;
        CI.Amount := 5;
        CI.Insert();
        DK."Parent No." := 1;
        DK.Amount := 5;
        DK.Insert();
    end;

    local procedure KeyRows(F: Integer) T: Text
    var
        T3: Record "K Three";
        T4: Record "K Four";
        DI: Record "K DateInt";
        GI: Record "K GuidInt";
        CI: Record "K CodeInt";
        DK: Record "K Date";
    begin
        case F of
            11: begin T := 'n=' + Format(T3.Count()); if T3.FindSet() then repeat T += ';' + Format(T3.K1) + '|' + Format(T3.K2) + '|' + Format(T3.K3) + '|' + Format(T3."Parent No.") + '|' + Format(T3.Amount, 0, 9); until T3.Next() = 0; end;
            12: begin T := 'n=' + Format(T4.Count()); if T4.FindSet() then repeat T += ';' + Format(T4.K1) + '|' + T4.K2 + '|' + Format(T4.K3) + '|' + Format(T4.K4) + '|' + Format(T4.Amount, 0, 9); until T4.Next() = 0; end;
            13: begin T := 'n=' + Format(DI.Count()); if DI.FindSet() then repeat T += ';' + Format(DI.K1) + '|' + Format(DI.K2) + '|' + Format(DI.Amount, 0, 9); until DI.Next() = 0; end;
            14: begin T := 'n=' + Format(GI.Count()); if GI.FindSet() then repeat T += ';' + Format(GI.K1) + '|' + Format(GI.K2) + '|' + Format(GI.Amount, 0, 9); until GI.Next() = 0; end;
            15: begin T := 'n=' + Format(CI.Count()); if CI.FindSet() then repeat T += ';' + CI.K1 + '|' + Format(CI.K2) + '|' + Format(CI.Amount, 0, 9); until CI.Next() = 0; end;
            16: begin T := 'n=' + Format(DK.Count()); if DK.FindSet() then repeat T += ';' + Format(DK.K1) + '|' + Format(DK.Amount, 0, 9); until DK.Next() = 0; end;
        end;
    end;

    local procedure KeyCalc(var P: Record "K P"; F: Integer): Decimal
    begin
        case F of
            11: begin P.CalcFields(Three); exit(P.Three); end;
            12: begin P.CalcFields(Four); exit(P.Four); end;
            13: begin P.CalcFields(DateInt); exit(P.DateInt); end;
            14: begin P.CalcFields(GuidInt); exit(P.GuidInt); end;
            15: begin P.CalcFields(CodeInt); exit(P.CodeInt); end;
            16: begin P.CalcFields(DateKey); exit(P.DateKey); end;
        end;
    end;

    local procedure KeyValue(var P: Record "K P"; F: Integer): Decimal
    begin
        case F of
            11: exit(P.Three);
            12: exit(P.Four);
            13: exit(P.DateInt);
            14: exit(P.GuidInt);
            15: exit(P.CodeInt);
            16: exit(P.DateKey);
            17: exit(P.TextKey);
            18: exit(P.DecKey);
            19: exit(P.BoolKey);
            20: exit(P.DateTimeKey);
            21: exit(P.TimeKey);
        end;
    end;

    local procedure KeyVal(var P: Record "K P"; F: Integer; V: Decimal)
    begin
        case F of
            11: P.Validate(Three, V);
            12: P.Validate(Four, V);
            13: P.Validate(DateInt, V);
            14: P.Validate(GuidInt, V);
            15: P.Validate(CodeInt, V);
            16: P.Validate(DateKey, V);
            17: P.Validate(TextKey, V);
            18: P.Validate(DecKey, V);
            19: P.Validate(BoolKey, V);
            20: P.Validate(DateTimeKey, V);
            21: P.Validate(TimeKey, V);
        end;
    end;

    local procedure KeyCell(F: Integer; K: Text): Text
    var
        P: Record "K P";
        V: Decimal;
        M: Text;
    begin
        P.DeleteAll();
        P.Init();
        P."No." := 1;
        P.Insert();
        Reset(K in ['z0R', 'nR']);
        Commit();
        if K = 'z0R' then
            V := KeyCalc(P, F);
        if K in ['nE', 'nR'] then
            V := 100;
        Done := false;
        After := '';
        asserterror
        begin
            KeyVal(P, F, V);
            Done := true;
            After := 'v=' + Format(KeyValue(P, F), 0, 9) + ' ' + KeyRows(F);
            Error('NOERR');
        end;
        if Done then
            M := 'ok in=' + Format(V, 0, 9) + ' ' + After
        else
            M := 'err in=' + Format(V, 0, 9) + ' v=' + Format(KeyValue(P, F), 0, 9) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        exit(M);
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('r', Actual);
        Observer.Expect('r', Expected);
        Observer.Verify();
    end;

    // field() on a FlowFilter
    [Test] procedure Flow_unset_z0E() begin Check(Cell(10, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_unset_z0R() begin Check(Cell(10, 'z0R', ''), 'ok in=8 v=8 calc=8 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Flow_unset_nR() begin Check(Cell(10, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|92||0|0||false'); end;
    [Test] procedure Flow_one_z0E() begin Check(Cell(10, 'z0E', 'one'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_one_nR() begin Check(Cell(10, 'nR', 'one'), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|95|A|0|0||false'); end;
    [Test] procedure Flow_ne_z0E() begin Check(Cell(10, 'z0E', 'ne'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_ne_nR() begin Check(Cell(10, 'nR', 'ne'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<>A'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Flow_nene_z0E() begin Check(Cell(10, 'z0E', 'nene'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_nene_z0R() begin Check(Cell(10, 'z0R', 'nene'), 'ok in=0 v=0 calc=0 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Flow_nene_nE() begin Check(Cell(10, 'nE', 'nene'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<>A&<>B'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Flow_nene_nR() begin Check(Cell(10, 'nR', 'nene'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<>A&<>B'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Flow_or_z0E() begin Check(Cell(10, 'z0E', 'or'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_or_nE() begin Check(Cell(10, 'nE', 'or'), 'ok in=100 v=100 calc=100 n=1;1|1|100|A|0|0||false'); end;
    [Test] procedure Flow_or_nR() begin Check(Cell(10, 'nR', 'or'), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|92|A|0|0||false'); end;
    [Test] procedure Flow_rng_z0E() begin Check(Cell(10, 'z0E', 'rng'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_rng_nR() begin Check(Cell(10, 'nR', 'rng'), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|92|A|0|0||false'); end;

    // a FlowFilter filtered in two filter groups, overlapping (g2o) and not (g2d)
    [Test] procedure Flow_g2o_z0E() begin Check(Cell(10, 'z0E', 'g2o'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_g2o_z0R() begin Check(Cell(10, 'z0R', 'g2o'), 'ok in=3 v=3 calc=3 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Flow_g2o_nE() begin Check(Cell(10, 'nE', 'g2o'), 'ok in=100 v=100 calc=100 n=1;1|1|100|B|0|0||false'); end;
    [Test] procedure Flow_g2o_nR() begin Check(Cell(10, 'nR', 'g2o'), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|97|B|0|0||false'); end;
    [Test] procedure Flow_g2d_z0E() begin Check(Cell(10, 'z0E', 'g2d'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Flow_g2d_z0R() begin Check(Cell(10, 'z0R', 'g2d'), 'ok in=0 v=0 calc=0 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Flow_g2d_nE() begin Check(Cell(10, 'nE', 'g2d'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<><>'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Flow_g2d_nR() begin Check(Cell(10, 'nR', 'g2d'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<><>'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;

    // field() on a parent FlowField
    [Test] procedure ParentFF_z0E() begin Check(Cell(11, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure ParentFF_z0R() begin Check(Cell(11, 'z0R', ''), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure ParentFF_nE() begin Check(Cell(11, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100|A|0|0||false'); end;
    [Test] procedure ParentFF_nR() begin Check(Cell(11, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|95|A|0|0||false'); end;
    [Test] procedure ParentFF_cfg2_nE() begin Check(Cell(11, 'nE', 'cfg2'), 'ok in=100 v=100 calc=100 n=1;1|1|100|B|0|0||false'); end;
    [Test] procedure ParentFF_calc_nE() begin Check(Cell(11, 'nE', 'calc'), 'ok in=100 v=100 calc=100 n=1;1|1|100|B|0|0||false'); end;
    [Test] procedure ParentFF_stale_nE() begin Check(Cell(11, 'nE', 'stale'), 'ok in=100 v=100 calc=100 n=1;1|1|100|B|0|0||false'); end;
    [Test] procedure ParentFF_cfg9_nE() begin Check(Cell(11, 'nE', 'cfg9'), 'ok in=100 v=100 calc=100 n=1;1|1|100||0|0||false'); end;

    // field(upperlimit())
    [Test] procedure Upper_unset_z0E() begin Check(Cell(12, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Upper_unset_z0R() begin Check(Cell(12, 'z0R', ''), 'ok in=8 v=8 calc=8 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Upper_unset_nE() begin Check(Cell(12, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100||0|0||false'); end;
    [Test] procedure Upper_unset_nR() begin Check(Cell(12, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|92||0|0||false'); end;
    [Test] procedure Upper_rng_z0E() begin Check(Cell(12, 'z0E', 'drng'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Upper_rng_z0R() begin Check(Cell(12, 'z0R', 'drng'), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Upper_rng_nE() begin Check(Cell(12, 'nE', 'drng'), 'ok in=100 v=100 calc=100 n=1;1|1|100||0|0|2026-01-31|false'); end;
    [Test] procedure Upper_rng_nR() begin Check(Cell(12, 'nR', 'drng'), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|95||0|0|2026-01-31|false'); end;
    [Test] procedure Upper_one_nE() begin Check(Cell(12, 'nE', 'done'), 'ok in=100 v=100 calc=100 n=1;1|1|100||0|0|2026-01-10|false'); end;

    // field(filter())
    [Test] procedure FltFld_z0E() begin Check(Cell(13, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure FltFld_z0R() begin Check(Cell(13, 'z0R', ''), 'ok in=8 v=8 calc=8 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure FltFld_nE() begin Check(Cell(13, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100|A|0|0||false'); end;
    [Test] procedure FltFld_nR() begin Check(Cell(13, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|92|A|0|0||false'); end;
    [Test] procedure FltFld_tA_nE() begin Check(Cell(13, 'nE', 'tA'), 'ok in=100 v=100 calc=100 n=1;1|1|100|A|0|0||false'); end;
    [Test] procedure FltFld_tblank_z0E() begin Check(Cell(13, 'z0E', 'tblank'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure FltFld_tblank_nE() begin Check(Cell(13, 'nE', 'tblank'), 'ok in=100 v=100 calc=100 n=1;1|1|100||0|0||false'); end;
    [Test] procedure FltFld_tne_nE() begin Check(Cell(13, 'nE', 'tne'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<>A'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;

    // const() on Integer, Option and Boolean
    [Test] procedure CInt_z0E() begin Check(Cell(14, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure CInt_z0R() begin Check(Cell(14, 'z0R', ''), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure CInt_nE() begin Check(Cell(14, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100||7|0||false'); end;
    [Test] procedure CInt_nR() begin Check(Cell(14, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|95||7|0||false'); end;
    [Test] procedure COpt_z0E() begin Check(Cell(15, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure COpt_z0R() begin Check(Cell(15, 'z0R', ''), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure COpt_nE() begin Check(Cell(15, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100||0|1||false'); end;
    [Test] procedure COpt_nR() begin Check(Cell(15, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|95||0|1||false'); end;
    [Test] procedure CBool_z0R() begin Check(Cell(16, 'z0R', ''), 'ok in=3 v=3 calc=3 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;

    // filter() with a wildcard
    [Test] procedure Wild_z0E() begin Check(Cell(17, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Wild_z0R() begin Check(Cell(17, 'z0R', ''), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Star_z0E() begin Check(Cell(18, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Star_z0R() begin Check(Cell(18, 'z0R', ''), 'ok in=8 v=8 calc=8 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Star_nE() begin Check(Cell(18, 'nE', ''), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''*'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Star_nR() begin Check(Cell(18, 'nR', ''), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''*'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;

    // a condition on a source FlowField
    [Test] procedure SrcFF_z0E() begin Check(Cell(19, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure SrcFF_z0R() begin Check(Cell(19, 'z0R', ''), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure SrcFF_nE() begin Check(Cell(19, 'nE', ''), 'err in=100 v=0 code=FlowFieldValidation text=The type of the SKind FlowField in the C S table must be Decimal.'); end;
    [Test] procedure SrcFF_nR() begin Check(Cell(19, 'nR', ''), 'err in=100 v=0 code=FlowFieldValidation text=The type of the SKind FlowField in the C S table must be Decimal.'); end;

    // two conditions on one source field
    [Test] procedure TwoC_z0E() begin Check(Cell(20, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure TwoC_z0R() begin Check(Cell(20, 'z0R', ''), 'ok in=8 v=8 calc=8 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure TwoC_nE() begin Check(Cell(20, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100|A|0|0||false'); end;
    [Test] procedure TwoC_nR() begin Check(Cell(20, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|92|A|0|0||false'); end;
    [Test] procedure TwoF_z0E() begin Check(Cell(21, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure TwoF_z0R() begin Check(Cell(21, 'z0R', ''), 'ok in=5 v=5 calc=5 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure TwoF_nE() begin Check(Cell(21, 'nE', ''), 'ok in=100 v=100 calc=100 n=1;1|1|100|A|0|0||false'); end;
    [Test] procedure TwoF_nR() begin Check(Cell(21, 'nR', ''), 'ok in=100 v=100 calc=100 n=3;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false;3|1|95|A|0|0||false'); end;
    [Test] procedure TwoF_diff_z0E() begin Check(Cell(21, 'z0E', 'diff'), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure TwoF_diff_nE() begin Check(Cell(21, 'nE', 'diff'), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''B&A'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Mix_z0E() begin Check(Cell(22, 'z0E', ''), 'ok in=0 v=0 calc=0 n=0'); end;
    [Test] procedure Mix_z0R() begin Check(Cell(22, 'z0R', ''), 'ok in=8 v=8 calc=8 n=2;1|1|5|A|7|1|2026-01-10|true;2|1|3|B|8|0|2026-02-20|false'); end;
    [Test] procedure Mix_nE() begin Check(Cell(22, 'nE', ''), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<>X'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;
    [Test] procedure Mix_nR() begin Check(Cell(22, 'nR', ''), 'err in=100 v=0 code=DB:Ok text=Cannot validate FlowField. The expression ''<>X'' must be a single value or an inclusive range of permitted values such as A..Z.'); end;

    // Integer, BigInteger and Duration sums: unchanged, negated, TableRelation, another company, OnValidate
    [Test] procedure SumInt_z0E() begin Check(WholeCell(11, false, 0, false), 'err in=0 v=0 code=FlowFieldValidation text=The type of the SumInt FlowField in the W P table must be Decimal.'); end;
    [Test] procedure SumInt_z0R() begin Check(WholeCell(11, true, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the SumInt FlowField in the W P table must be Decimal.'); end;
    [Test] procedure SumBig_z0E() begin Check(WholeCell(12, false, 0, false), 'err in=0 v=0 code=FlowFieldValidation text=The type of the SumBig FlowField in the W P table must be Decimal.'); end;
    [Test] procedure SumBig_z0R() begin Check(WholeCell(12, true, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the SumBig FlowField in the W P table must be Decimal.'); end;
    [Test] procedure SumDur_z0E() begin Check(WholeCell(13, false, 0, false), 'err in=0 v=0 code=FlowFieldValidation text=The type of the SumDur FlowField in the W P table must be Decimal.'); end;
    [Test] procedure SumDur_z0R() begin Check(WholeCell(13, true, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the SumDur FlowField in the W P table must be Decimal.'); end;
    [Test] procedure NegInt_nE() begin Check(WholeCell(14, false, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the NegInt FlowField in the W P table must be Decimal.'); end;
    [Test] procedure NegBig_nE() begin Check(WholeCell(15, false, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the NegBig FlowField in the W P table must be Decimal.'); end;
    [Test] procedure NegDur_nE() begin Check(WholeCell(16, false, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the NegDur FlowField in the W P table must be Decimal.'); end;
    [Test] procedure RInt_met() begin Check(WholeCell(17, false, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the RInt FlowField in the W P table must be Decimal.'); end;
    [Test] procedure RInt_unmet() begin Check(WholeCell(17, false, 6, false), 'err in=6 v=0 code=DB:PrimRecordNotFound text=The field RInt of table W P contains a value (6) that cannot be found in the related table (W RI).'); end;
    [Test] procedure RBig_met() begin Check(WholeCell(18, false, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the RBig FlowField in the W P table must be Decimal.'); end;
    [Test] procedure RBig_unmet() begin Check(WholeCell(18, false, 6, false), 'err in=6 v=0 code=DB:PrimRecordNotFound text=The field RBig of table W P contains a value (6) that cannot be found in the related table (W RB).'); end;
    [Test] procedure RDur_met() begin Check(WholeCell(19, false, 5, false), 'err in=5 v=0 code=FlowFieldValidation text=The type of the RDur FlowField in the W P table must be Decimal.'); end;
    [Test] procedure RDur_unmet() begin Check(WholeCell(19, false, 6, false), 'err in=6 v=0 code=DB:PrimRecordNotFound text=The field RDur of table W P contains a value (6 milliseconds) that cannot be found in the related table (W RD).'); end;
    [Test] procedure CompInt_nE() begin Check(WholeCell(11, false, 5, true), 'err in=5 v=0 code=FlowFieldValidation text=The type of the SumInt FlowField in the W P table must be Decimal.'); end;
    [Test] procedure CompBig_nE() begin Check(WholeCell(12, false, 5, true), 'err in=5 v=0 code=FlowFieldValidation text=The type of the SumBig FlowField in the W P table must be Decimal.'); end;
    [Test] procedure CompDur_nE() begin Check(WholeCell(13, false, 5, true), 'err in=5 v=0 code=FlowFieldValidation text=The type of the SumDur FlowField in the W P table must be Decimal.'); end;
    [Test] procedure CompInt_z0E() begin Check(WholeCell(11, false, 0, true), 'err in=0 v=0 code=FlowFieldValidation text=The type of the SumInt FlowField in the W P table must be Decimal.'); end;
    [Test] procedure HookInt_nE() begin Check(WholeCell(20, false, 5, false), 'err in=5 v=0 code=Dialog text=OnValidate ran 5'); end;

    // source primary keys that are not one Integer field
    [Test] procedure Three_z0E() begin Check(KeyCell(11, 'z0E'), 'ok in=0 v=0 n=0'); end;
    [Test] procedure Three_z0R() begin Check(KeyCell(11, 'z0R'), 'ok in=5 v=5 n=1;0|0|0|1|5'); end;
    [Test] procedure Three_nE() begin Check(KeyCell(11, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Three table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure Three_nR() begin Check(KeyCell(11, 'nR'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Three table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure Four_z0E() begin Check(KeyCell(12, 'z0E'), 'ok in=0 v=0 n=0'); end;
    [Test] procedure Four_z0R() begin Check(KeyCell(12, 'z0R'), 'ok in=5 v=5 n=1;0|||0|5'); end;
    [Test] procedure Four_nE() begin Check(KeyCell(12, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Four table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure Four_nR() begin Check(KeyCell(12, 'nR'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Four table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure DateInt_z0E() begin Check(KeyCell(13, 'z0E'), 'ok in=0 v=0 n=0'); end;
    [Test] procedure DateInt_z0R() begin Check(KeyCell(13, 'z0R'), 'ok in=5 v=5 n=1;|0|5'); end;
    [Test] procedure DateInt_nE() begin Check(KeyCell(13, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K DateInt table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure DateInt_nR() begin Check(KeyCell(13, 'nR'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K DateInt table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure GuidInt_z0E() begin Check(KeyCell(14, 'z0E'), 'ok in=0 v=0 n=0'); end;
    [Test] procedure GuidInt_z0R() begin Check(KeyCell(14, 'z0R'), 'ok in=5 v=5 n=1;{00000000-0000-0000-0000-000000000000}|0|5'); end;
    [Test] procedure GuidInt_nE() begin Check(KeyCell(14, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K GuidInt table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure GuidInt_nR() begin Check(KeyCell(14, 'nR'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K GuidInt table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure CodeInt_z0E() begin Check(KeyCell(15, 'z0E'), 'ok in=0 v=0 n=0'); end;
    [Test] procedure CodeInt_z0R() begin Check(KeyCell(15, 'z0R'), 'ok in=5 v=5 n=1;|0|5'); end;
    [Test] procedure CodeInt_nR() begin Check(KeyCell(15, 'nR'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K CodeInt table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure DateKey_z0E() begin Check(KeyCell(16, 'z0E'), 'ok in=0 v=0 n=0'); end;
    [Test] procedure DateKey_z0R() begin Check(KeyCell(16, 'z0R'), 'ok in=5 v=5 n=1;|5'); end;
    [Test] procedure DateKey_nE() begin Check(KeyCell(16, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Date table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure DateKey_nR() begin Check(KeyCell(16, 'nR'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Date table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure TextKey_nE() begin Check(KeyCell(17, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Text table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure DecKey_nE() begin Check(KeyCell(18, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Dec table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure BoolKey_nE() begin Check(KeyCell(19, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Bool table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure DateTimeKey_nE() begin Check(KeyCell(20, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K DateTime table can contain only one field, and its type must be Integer.'); end;
    [Test] procedure TimeKey_nE() begin Check(KeyCell(21, 'nE'), 'err in=100 v=0 code=FlowFieldValidation text=The primary key in the K Time table can contain only one field, and its type must be Integer.'); end;
}
