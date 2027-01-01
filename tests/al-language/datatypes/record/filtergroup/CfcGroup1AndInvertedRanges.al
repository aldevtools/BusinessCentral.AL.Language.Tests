// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Facts (al-runner 12562): a filter that a variable of a table sets in filter group 1 applies to the FlowFields of other tables over that
//   table, whichever variable or codeunit reads them. Reset, Clear, ClearAll and the end of the setter's scope keep it; SetRange or a blank
//   SetFilter of the same field in group 1 removes it; the last writer of a field wins; Validate of a sum treats it as a condition.
// Facts (al-runner 12836): Validate of a sum FlowField whose formula filter holds an inverted (empty) range, from a literal, a FlowFilter
//   or a field(filter()) holder.
// Left out because they raise a platform NullReferenceException that asserterror does not catch: Validate with an unset FlowFilter,
//   and CalcFields or Validate with an empty field(filter()) holder.
// Not measured: Validate that inserts a row under a group 1 set, report and query readers, a FlowFilter set that a formula uses, CalcSums;
//   Count, Exist and Lookup CalcFields over inverted filters, unquoted integer filter(10 .. 5) forms.

table 88753 "CFC Set"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Owner; Code[10]) { }
        field(3; V; Decimal) { }
        field(4; Cat; Code[10]) { }
        field(5; Name; Text[20]) { FieldClass = FlowField; CalcFormula = lookup("CFC Name".Name where(Code = field(Cat))); }
        field(6; DF; Date) { FieldClass = FlowFilter; }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88754 "CFC Name"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[20]) { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

table 88755 "CFC Par"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("CFC Set" where(Owner = field(PK))); }
        field(3; Ex; Boolean) { FieldClass = FlowField; CalcFormula = exist("CFC Set" where(Owner = field(PK))); }
        field(4; Sm; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFC Set".V where(Owner = field(PK))); }
        field(5; Mn; Decimal) { FieldClass = FlowField; CalcFormula = min("CFC Set".V where(Owner = field(PK))); }
        field(6; Mx; Decimal) { FieldClass = FlowField; CalcFormula = max("CFC Set".V where(Owner = field(PK))); }
        field(7; Av; Decimal) { FieldClass = FlowField; CalcFormula = average("CFC Set".V where(Owner = field(PK))); }
        field(8; Lk; Decimal) { FieldClass = FlowField; CalcFormula = lookup("CFC Set".V where(Owner = field(PK))); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 88754 "CFC Setter"
{
    trigger OnRun()
    var
        S: Record "CFC Set";
    begin
        S.FilterGroup(1);
        S.SetFilter(V, '>15');
        S.FilterGroup(0);
    end;
}

page 88771 "CFC Card"
{
    PageType = Card;
    SourceTable = "CFC Par";

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
            field(Cnt; Rec.Cnt) { ApplicationArea = All; }
            field(Sm; Rec.Sm) { ApplicationArea = All; }
        }
    }
}

codeunit 88752 "CFC Group1 Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Out: Text;

    [Test]
    procedure Makers_WhichGroup1FiltersReachFlowFields()
    var
        S: Record "CFC Set";
        Form: Integer;
    begin
        Seed();
        ReadAll('none');
        for Form := 1 to 11 do begin
            ClearSet();
            Clear(S);
            Make(Form, S);
            ReadAll('m' + Format(Form));
        end;
        ClearSet();
        ReadAll('after');
        Assert.AreEqual(
            'none=3,true,90,10,60,30,10;m1=2,true,80,20,60,40,20;m2=2,true,80,20,60,40,20;m3=2,true,80,20,60,40,20;' +
            'm4=3,true,90,10,60,30,10;m5=3,true,90,10,60,30,10;m6=1,true,20,20,20,20,20;m7=3,true,90,10,60,30,10;' +
            'm8=1,true,20,20,20,20,20;m9=3,true,90,10,60,30,10;m10=3,true,90,10,60,30,10;m11=0,false,0,0,0,0,0;after=3,true,90,10,60,30,10;',
            Out, 'Cnt,Ex,Sm,Mn,Mx,Av,Lk per maker');
    end;

    [Test]
    procedure Set_StaysAfterResetAndClear_LastWriterWins()
    var
        S: Record "CFC Set";
        S2: Record "CFC Set";
    begin
        Seed();
        SetV(S, '>15');
        Read('set');
        S.Reset();
        Read('reset');
        ClearSet();
        Read('cleared');
        SetV(S, '>15');
        Clear(S);
        Read('clear');
        ClearSet();
        SetV(S, '>15');
        S.FilterGroup(1);
        S.SetRange(V);
        S.FilterGroup(0);
        Read('setrange-same');
        SetV(S, '>15');
        S2.Reset();
        Read('reset-other');
        SetV(S, '>15');
        SetV(S2, '<15');
        Read('two-writers');
        S.Reset();
        Read('two-reset-first');
        ClearSet();
        SetV(S, '>15');
        S.Copy(S2);
        Read('copy-over-setter');
        ClearSet();
        SetV(S, '>15');
        SetV(S, '');
        Read('setfilter-blank');
        ClearSet();
        Assert.AreEqual(
            'set=2,80;reset=2,80;cleared=3,90;clear=2,80;setrange-same=3,90;reset-other=2,80;two-writers=1,10;two-reset-first=1,10;copy-over-setter=2,80;setfilter-blank=3,90;',
            Out, 'Cnt,Sm');
    end;

    [Test]
    procedure Set_StaysAfterClearAll()
    var
        S: Record "CFC Set";
    begin
        Seed();
        SetV(S, '>15');
        ClearAll();
        Read('clearall');
        ClearSet();
        Assert.AreEqual('clearall=2,80;', Out, 'Cnt,Sm');
    end;

    [Test]
    procedure Set_StaysAfterScopeEnd_AndFromAnotherCodeunit()
    begin
        Seed();
        LocalSetter();
        Read('scope');
        ClearSet();
        Codeunit.Run(Codeunit::"CFC Setter");
        Read('codeunit');
        ClearSet();
        Assert.AreEqual('scope=2,80;codeunit=2,80;', Out, 'Cnt,Sm');
    end;

    [Test]
    procedure Set_FromATemporaryVariableApplies()
    var
        T: Record "CFC Set" temporary;
    begin
        Seed();
        Read('pre');
        T.FilterGroup(1);
        T.SetFilter(V, '>15');
        T.FilterGroup(0);
        Read('tempset');
        ClearSet();
        Read('post');
        Assert.AreEqual('pre=3,90;tempset=2,80;post=3,90;', Out, 'Cnt,Sm');
    end;

    [Test]
    procedure Set_AppliesToSetAutoCalcFields()
    var
        S: Record "CFC Set";
        P: Record "CFC Par";
    begin
        Seed();
        P.PK := 'Q';
        P.Insert();
        Make(2, S);
        P.Reset();
        P.SetAutoCalcFields(Cnt, Sm);
        if P.FindSet() then
            repeat
                Out += StrSubstNo('auto %1=%2,%3;', P.PK, P.Cnt, Format(P.Sm, 0, 9));
            until P.Next() = 0;
        ClearSet();
        Assert.AreEqual('auto P=2,80;auto Q=0,0;', Out, 'Cnt,Sm per row');
    end;

    [Test]
    procedure Set_AppliesToFiltersOnFlowFields()
    var
        S: Record "CFC Set";
        P: Record "CFC Par";
    begin
        Seed();
        SetV(S, '>15');
        P.SetRange(Cnt, 2);
        Out += StrSubstNo('cnt2=%1;', P.Count());
        P.Reset();
        P.SetRange(Cnt, 3);
        Out += StrSubstNo('cnt3=%1;', P.Count());
        P.Reset();
        P.SetRange(Sm, 90);
        Out += StrSubstNo('sm90=%1;', P.Count());
        P.Reset();
        P.SetRange(Sm, 80);
        Out += StrSubstNo('sm80=%1;', Format(P.FindFirst(), 0, 9));
        P.Reset();
        P.SetRange(Ex, true);
        Out += StrSubstNo('ex=%1;', P.Count());
        ClearSet();
        Assert.AreEqual('cnt2=1;cnt3=0;sm90=0;sm80=true;ex=1;', Out, 'filters on FlowFields');
    end;

    [Test]
    procedure Set_AppliesOnAPage()
    var
        S: Record "CFC Set";
        Card: TestPage "CFC Card";
    begin
        Seed();
        Make(2, S);
        Card.OpenView();
        Out := StrSubstNo('%1,%2', Card.Cnt.Value(), Card.Sm.Value());
        Card.Close();
        ClearSet();
        Assert.AreEqual('2,80.00', Out, 'page values');
    end;

    [Test]
    procedure Validate_FilterOfTheSetCountsAsACondition()
    begin
        Seed();
        Vld('ne', '<>20', 100);
        Vld('atleast', '>100', 5);
        Vld('single', '20', 100);
        Vld('unchanged', '>15', 80);
        ClearSet();
        Assert.AreEqual(
            'ne=DB:Ok:Cannot validate FlowField. The expression ''<>20'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            'atleast=DB:Ok:Cannot validate FlowField. The expression ''>100'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            'single=FlowFieldValidation:E-range;unchanged=ok;',
            Out, 'Validate under the set');
    end;

    local procedure Vld(Label_: Text; F: Text; NewValue: Decimal)
    var
        S: Record "CFC Set";
        Src: Record "CFC Set";
        P: Record "CFC Par";
        R: Text;
        Done: Boolean;
    begin
        ClearSet();
        SetV(S, F);
        P.Get('P');
        ClearLastError();
        asserterror
        begin
            P.Validate(Sm, NewValue);
            R := 'ok';
            ClearSet();
            Src.SetFilter(PK, '<>1&<>2&<>3');
            if Src.FindSet() then
                repeat
                    R += ' [' + Src.PK + '|' + Src.Owner + '|' + Format(Src.V, 0, 9) + ']';
                until Src.Next() = 0;
            Done := true;
            Error('#');
        end;
        if not Done then begin
            R := GetLastErrorText();
            if StrPos(R, 'falls outside the range permitted') > 0 then
                R := 'E-range';
            R := GetLastErrorCode() + ':' + R;
        end;
        Out += Label_ + '=' + R + ';';
    end;

    local procedure Make(Form: Integer; var S: Record "CFC Set")
    var
        O: Record "CFC Set";
        View: Text;
    begin
        case Form of
            1:
                begin
                    S.FilterGroup(1);
                    S.SetRange(V, 20, 60);
                    S.FilterGroup(0);
                end;
            2:
                SetV(S, '>15');
            3:
                begin
                    O.SetFilter(V, '>15');
                    View := O.GetView();
                    S.FilterGroup(1);
                    S.SetView(View);
                    S.FilterGroup(0);
                end;
            4:
                begin
                    O.Get('2');
                    S.FilterGroup(1);
                    O.SetRecFilter();
                    S.CopyFilters(O);
                    S.FilterGroup(0);
                end;
            5:
                begin
                    O.SetFilter(V, '>15');
                    S.FilterGroup(1);
                    S.CopyFilters(O);
                    S.FilterGroup(0);
                end;
            6:
                begin
                    S.FilterGroup(1);
                    S.SetFilter(Name, 'why');
                    S.FilterGroup(0);
                end;
            7:
                begin
                    S.FilterGroup(1);
                    S.SetRange(DF, 20260101D);
                    S.FilterGroup(0);
                end;
            8:
                begin
                    S.Get('2');
                    S.FilterGroup(1);
                    S.SetRecFilter();
                    S.FilterGroup(0);
                end;
            9:
                begin
                    S.FilterGroup(2);
                    S.SetFilter(V, '>15');
                    S.FilterGroup(0);
                end;
            10:
                S.SetFilter(V, '>15');
            11:
                SetV(S, '>100');
        end;
    end;

    local procedure SetV(var S: Record "CFC Set"; F: Text)
    begin
        S.FilterGroup(1);
        S.SetFilter(V, F);
        S.FilterGroup(0);
    end;

    local procedure LocalSetter()
    var
        S: Record "CFC Set";
    begin
        SetV(S, '>15');
    end;

    local procedure ClearSet()
    var
        S: Record "CFC Set";
    begin
        S.FilterGroup(1);
        S.SetRange(V);
        S.SetRange(Name);
        S.SetRange(DF);
        S.SetRange(PK);
        S.SetRange(Cat);
        S.FilterGroup(0);
    end;

    local procedure Read(Label_: Text)
    var
        P: Record "CFC Par";
    begin
        P.Get('P');
        P.CalcFields(Cnt, Sm);
        Out += StrSubstNo('%1=%2,%3;', Label_, P.Cnt, Format(P.Sm, 0, 9));
    end;

    local procedure ReadAll(Label_: Text)
    var
        P: Record "CFC Par";
    begin
        P.Get('P');
        P.CalcFields(Cnt, Ex, Sm, Mn, Mx, Av, Lk);
        Out += StrSubstNo('%1=%2,%3,%4,%5,%6,%7,%8;', Label_, P.Cnt, Format(P.Ex, 0, 9), Format(P.Sm, 0, 9), Format(P.Mn, 0, 9), Format(P.Mx, 0, 9), Format(P.Av, 0, 9), Format(P.Lk, 0, 9));
    end;

    local procedure Add(K: Code[10]; V: Decimal; Cat: Code[10])
    var
        S: Record "CFC Set";
    begin
        S.PK := K;
        S.Owner := 'P';
        S.V := V;
        S.Cat := Cat;
        S.Insert();
    end;

    local procedure Seed()
    var
        S: Record "CFC Set";
        P: Record "CFC Par";
        N: Record "CFC Name";
    begin
        Out := '';
        ClearSet();
        S.DeleteAll();
        P.DeleteAll();
        N.DeleteAll();
        N.Code := 'X';
        N.Name := 'ex';
        N.Insert();
        N.Code := 'Y';
        N.Name := 'why';
        N.Insert();
        P.PK := 'P';
        P.Insert();
        Add('1', 10, 'X');
        Add('2', 20, 'Y');
        Add('3', 60, 'X');
        Commit();
    end;
}

table 88756 "CFD Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Entry; Integer) { }
        field(3; C; Code[20]) { }
        field(4; T; Text[20]) { }
        field(5; I; Integer) { }
        field(6; D; Date) { }
        field(7; Amt; Decimal) { }
    }

    keys { key(PK; Entry) { Clustered = true; } }
}

table 88757 "CFD Par"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; CF; Code[20]) { FieldClass = FlowFilter; }
        field(3; TF; Text[20]) { FieldClass = FlowFilter; }
        field(4; IF_; Integer) { FieldClass = FlowFilter; }
        field(5; DF; Date) { FieldClass = FlowFilter; }
        field(6; Holder; Text[100]) { }
        field(10; FCode; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = field(CF))); }
        field(11; FText; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(T = field(TF))); }
        field(12; FInt; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(I = field(IF_))); }
        field(13; FDate; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(D = field(DF))); }
        field(14; HCode; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = field(filter(Holder)))); }
        field(15; HInt; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(I = field(filter(Holder)))); }
        field(20; Q1; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = filter('A-B..AB&<>A-B'))); }
        field(21; Q2; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = filter('(A-B..AB)&<>A-B'))); }
        field(22; Q3; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = filter('(..A-B|AB)'))); }
        field(23; Q4; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = filter('A-B..AB'))); }
        field(24; Q5; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = filter('A-B..AB|C'))); }
        field(25; Q6; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(T = filter('B..A'))); }
        field(26; Q7; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(I = filter('10..5'))); }
        field(27; Q8; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(D = filter('2026-02-01..2026-01-01'))); }
        field(30; U1; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(C = filter('A-B' .. 'AB'))); }
        field(31; U2; Decimal) { FieldClass = FlowField; CalcFormula = sum("CFD Src".Amt where(T = filter('B' .. 'A'))); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 88753 "CFD Inverted Range Tests"
{
    Subtype = Test;

    // Each cell: name=CalcFields value,Validate(100) result. A successful Validate lists the inserted rows as [C|T|I|D|Amt].
    var
        Assert: Codeunit Assert;
        Out: Text;

    [Test]
    procedure FormulaLiteral_InvertedRange()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Both('f20', P, 20);
        Both('f21', P, 21);
        Both('f23', P, 23);
        Both('f24', P, 24);
        Both('f25', P, 25);
        Both('f26', P, 26);
        Both('f27', P, 27);
        Both('f30', P, 30);
        Both('f31', P, 31);
        Assert.AreEqual(
            'f20=0,FlowFieldValidation:E-range;f21=0,FlowFieldValidation:E-range;f23=0,FlowFieldValidation:E-range;f24=0,FlowFieldValidation:E-range;' +
            'f25=0,FlowFieldValidation:E-range;f26=0,FlowFieldValidation:E-range;f27=0,FlowFieldValidation:E-range;f30=0,FlowFieldValidation:E-range;' +
            'f31=0,FlowFieldValidation:E-range;',
            Out, 'formula literals');
    end;

    [Test]
    procedure FormulaLiteral_RangeUpToAB_IsServed()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Both('f22', P, 22);
        Assert.AreEqual('f22=7,ok[A-B||0||93];', Out, 'filter((..A-B|AB))');
    end;

    [Test]
    procedure FormulaLiteral_ValidateOfTheUnchangedSum()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Out += 'q1zero=';
        Val(P, 20, 0);
        Out += ';q1neg=';
        Val(P, 20, -3);
        P.SetFilter(CF, 'B..A');
        Out += ';ffzero=';
        Val(P, 10, 0);
        Clear(P);
        P.Get('P');
        Out += ';q4zero=';
        Val(P, 23, 0);
        Assert.AreEqual('q1zero=ok;q1neg=FlowFieldValidation:E-range;ffzero=ok;q4zero=ok', Out, 'Validate 0 and -3');
    end;

    [Test]
    procedure FlowFilterCode_InvertedRanges()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Code1('AB..A', P);
        Code1('(B..A)', P);
        Code1('B..A&<>AB', P);
        Code1('B..A|AB', P);
        Code1('B|A-B..AB', P);
        Code1('A-B..AB|B', P);
        Code1('B..A|B..A', P);
        Code1('AB|B..A', P);
        Code1('<>B', P);
        Code1('>A&<A', P);
        P.SetRange(CF, 'B', 'A');
        Both('range', P, 10);
        Assert.AreEqual(
            'AB..A=0,FlowFieldValidation:E-range;(B..A)=0,FlowFieldValidation:E-range;B..A&<>AB=0,FlowFieldValidation:E-range;B..A|AB=2,ok[AB||0||98];' +
            'B|A-B..AB=8,FlowFieldValidation:E-range;A-B..AB|B=8,FlowFieldValidation:E-range;B..A|B..A=0,FlowFieldValidation:E-range;AB|B..A=2,ok[AB||0||98];' +
            '<>B=7,DB:Ok:Cannot validate FlowField. The expression ''<>B'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            '>A&<A=0,DB:Ok:Cannot validate FlowField. The expression ''<><>'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            'range=0,FlowFieldValidation:E-range;',
            Out, 'Code FlowFilter');
    end;

    [Test]
    procedure FlowFilterCode_BlankValue()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Code1('''''', P);
        Assert.AreEqual('''''=0,ok[||0||100];', Out, 'blank');
    end;

    [Test]
    procedure FlowFilterText_InvertedRanges()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        P.SetFilter(TF, 'B..A');
        Both('B..A', P, 11);
        P.SetFilter(TF, 'B..A|B');
        Both('B..A|B', P, 11);
        P.SetFilter(TF, 'B..A&<>A');
        Both('B..A&<>A', P, 11);
        Assert.AreEqual('B..A=0,FlowFieldValidation:E-range;B..A|B=8,ok[|B|0||92];B..A&<>A=0,FlowFieldValidation:E-range;', Out, 'Text FlowFilter');
    end;

    [Test]
    procedure FlowFilterInteger_InvertedRanges()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Int1('10..5', P);
        Int1('10..5|7', P);
        Int1('7|10..5', P);
        Int1('10..5&<>7', P);
        Int1('10..5|20..15', P);
        Int1('10..5&7', P);
        Int1('>10&<5', P);
        Int1('>=7&<=7', P);
        Int1('>7&<8', P);
        Int1('>=10&<=5', P);
        Int1('10..5|12..20', P);
        Int1('12..20|10..5', P);
        Assert.AreEqual(
            '10..5=0,FlowFieldValidation:E-range;10..5|7=2,ok[||7||98];7|10..5=2,ok[||7||98];10..5&<>7=0,FlowFieldValidation:E-range;' +
            '10..5|20..15=0,FlowFieldValidation:E-range;10..5&7=0,FlowFieldValidation:E-range;' +
            '>10&<5=0,DB:Ok:Cannot validate FlowField. The expression ''<><>'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            '>=7&<=7=2,ok[||7||98];' +
            '>7&<8=0,DB:Ok:Cannot validate FlowField. The expression ''<><>'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            '>=10&<=5=0,DB:Ok:Cannot validate FlowField. The expression ''<><>'' must be a single value or an inclusive range of permitted values such as A..Z.;' +
            '10..5|12..20=8,FlowFieldValidation:E-range;12..20|10..5=8,FlowFieldValidation:E-range;',
            Out, 'Integer FlowFilter');
    end;

    [Test]
    procedure FlowFilterDate_InvertedRanges()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        P.SetRange(DF, 20260201D, 20260101D);
        Both('inv', P, 13);
        P.SetFilter(DF, '%1..%2|%3', 20260201D, 20260101D, 20260301D);
        Both('inv|', P, 13);
        P.SetFilter(DF, '%1..%2&<>%3', 20260201D, 20260101D, 20260301D);
        Both('inv&', P, 13);
        Assert.AreEqual('inv=0,FlowFieldValidation:E-range;inv|=8,FlowFieldValidation:E-range;inv&=0,FlowFieldValidation:E-range;', Out, 'Date FlowFilter');
    end;

    [Test]
    procedure Holder_InvertedRanges()
    var
        P: Record "CFD Par";
    begin
        Open(P);
        Holder1('B..A', 14, P);
        Holder1('A-B..AB|B', 14, P);
        Holder1('B..A&<>AB', 14, P);
        Holder1('10..5', 15, P);
        Holder1('10..5|7', 15, P);
        Holder1('10..5&<>7', 15, P);
        Assert.AreEqual(
            'HB..A=0,FlowFieldValidation:E-range;HA-B..AB|B=8,FlowFieldValidation:E-range;HB..A&<>AB=0,FlowFieldValidation:E-range;' +
            'H10..5=0,FlowFieldValidation:E-range;H10..5|7=2,ok[||7||98];H10..5&<>7=0,FlowFieldValidation:E-range;',
            Out, 'field(filter()) holder');
    end;

    local procedure Written() R: Text
    var
        S: Record "CFD Src";
    begin
        S.SetFilter(Entry, '0|9..');
        if S.FindSet() then
            repeat
                R += StrSubstNo('[%1|%2|%3|%4|%5]', S.C, S.T, S.I, Format(S.D, 0, 9), Format(S.Amt, 0, 9));
            until S.Next() = 0;
    end;

    local procedure Val(var P: Record "CFD Par"; No: Integer; New_: Decimal)
    var
        R: Text;
        Ref: RecordRef;
        F: FieldRef;
        Done: Boolean;
    begin
        ClearLastError();
        Ref.GetTable(P);
        F := Ref.Field(No);
        asserterror
        begin
            F.Validate(New_);
            R := 'ok' + Written();
            Done := true;
            Error('#');
        end;
        if not Done then begin
            R := GetLastErrorText();
            if StrPos(R, 'falls outside the range permitted') > 0 then
                R := 'E-range';
            R := GetLastErrorCode() + ':' + R;
        end;
        Out += R;
    end;

    local procedure Both(Label_: Text; var P: Record "CFD Par"; No: Integer)
    var
        Ref: RecordRef;
        F: FieldRef;
    begin
        Ref.GetTable(P);
        F := Ref.Field(No);
        F.CalcField();
        Out += Label_ + '=' + Format(F.Value, 0, 9) + ',';
        Val(P, No, 100);
        Out += ';';
    end;

    local procedure Code1(S: Text; var P: Record "CFD Par")
    begin
        P.SetFilter(CF, S);
        Both(S, P, 10);
    end;

    local procedure Int1(S: Text; var P: Record "CFD Par")
    begin
        P.SetFilter(IF_, S);
        Both(S, P, 12);
    end;

    local procedure Holder1(S: Text; No: Integer; var P: Record "CFD Par")
    begin
        P.Holder := CopyStr(S, 1, 100);
        Both('H' + S, P, No);
    end;

    local procedure Add(E: Integer; C: Code[20]; I: Integer; D: Date)
    var
        S: Record "CFD Src";
    begin
        S.Entry := E;
        S.C := C;
        S.T := C;
        S.I := I;
        S.D := D;
        S.Amt := E;
        S.Insert();
    end;

    local procedure Open(var P: Record "CFD Par")
    var
        S: Record "CFD Src";
    begin
        Out := '';
        S.DeleteAll();
        P.DeleteAll();
        P.PK := 'P';
        P.Insert();
        Add(1, 'A', 5, 20260101D);
        Add(2, 'AB', 7, 20260115D);
        Add(4, 'A-B', 10, 20260201D);
        Add(8, 'B', 12, 20260301D);
        Commit();
        Clear(P);
        P.Get('P');
    end;
}
