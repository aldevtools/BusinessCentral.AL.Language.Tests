// The calls of "REC G1D Writers Set". Every call starts from the same six committed rows with no group 1 filter,
// runs inside asserterror so its writes are undone, and takes the set back afterwards. Rows 2, 3 and 4 hold the
// "in" value of every field; Tag is 1 on rows 1 to 3.
codeunit 84601 "G1DCell"
{
    var
        Log: Codeunit "G1DLog";

    procedure Go(Name: Text): Text
    var
        E: Text;
    begin
        Setup();
        Log.Reset();
        ClearLastError();
        asserterror Body(Name);
        E := GetLastErrorText();
        if E <> 'OK' then
            Log.Add('|ERR ' + E);
        if TakeBack() then;
        exit(Log.Get());
    end;

    local procedure Body(Name: Text)
    var
        P: List of [Text];
    begin
        P := Name.Split('_');
        case P.Get(1) of
            'U':
                ViewWriter(P.Get(2), P.Get(3));
            'X':
                InPort(P.Get(2));
            'T':
                Trunc(P.Get(2));
            'TC':
                TruncCopy(P.Get(2));
            'S':
                Second(P.Get(2), P.Get(3));
            'H':
                Temp(P.Get(2), P.Get(3));
            'M':
                Forms(P.Get(2), P.Get(3));
        end;
        Error('OK');
    end;

    local procedure Note(L: Text; V: Text)
    begin
        Log.Add('|' + L + ' ' + V);
    end;

    [TryFunction]
    procedure TakeBack()
    var
        X: Record "R3 Row";
    begin
        X.FilterGroup(1);
        X.SetRange(Id);
        X.SetRange(Tag);
        X.SetRange(Cd);
        X.SetRange(Opt);
        X.SetRange(Gu);
        X.SetRange(Dur);
        X.SetRange(Big);
        X.SetRange(Tm);
        X.SetRange(Dec);
        X.SetRange(DTm);
        X.SetRange(Grp);
        X.SetRange(DF);
        X.SetRange(RId);
        X.SetRange(Txt);
        X.SetRange(FSum);
        X.SetRange(FCnt);
        X.SetRange(FMin);
        X.SetRange(FMax);
        X.SetRange(FAvg);
        X.SetRange(FOwn);
    end;

    local procedure Setup()
    var
        R: Record "R3 Row";
        C: Record "R3 Child";
        I: Integer;
    begin
        if TakeBack() then;
        R.DeleteAll();
        C.DeleteAll();
        for I := 1 to 6 do begin
            Child(I);
            Row(R, I);
            R.Insert();
        end;
        Commit();
    end;

    local procedure Child(I: Integer)
    var
        C: Record "R3 Child";
    begin
        C.P := 'C' + Format(I);
        if I in [2, 3, 4] then begin
            C.N := 1;
            C.Amt := 10;
            C.Insert();
            C.N := 2;
            C.Amt := 30;
            C.Insert();
        end else begin
            C.N := 1;
            C.Amt := 1;
            C.Insert();
        end;
    end;

    local procedure Gd(I: Integer): Guid
    var
        G: Guid;
    begin
        if I = 1 then
            Evaluate(G, '{11111111-1111-1111-1111-111111111111}')
        else
            Evaluate(G, '{22222222-2222-2222-2222-222222222222}');
        exit(G);
    end;

    local procedure Day(I: Integer): DateTime
    begin
        exit(CreateDateTime(DMY2Date(I, 1, 2026), 120000T));
    end;

    local procedure ChildId(P: Code[10]): RecordId
    var
        C: Record "R3 Child";
    begin
        C.P := P;
        C.N := 1;
        exit(C.RecordId());
    end;

    local procedure Row(var R: Record "R3 Row"; I: Integer)
    var
        InSet: Boolean;
    begin
        InSet := I in [2, 3, 4];
        R.Init();
        R.Id := I;
        R.Tag := (I + 2) div 3;
        R.Cd := 'C' + Format(I);
        R.Grp := 'Y' + Format(I);
        R.Opt := R.Opt::A;
        R.Gu := Gd(2);
        R.Dur := 1000;
        R.Big := 100;
        R.Tm := 080000T;
        R.Dec := 1.5;
        R.DTm := Day(1);
        Evaluate(R.DF, '<1W>');
        R.RId := ChildId('C1');
        R.Txt := 'zz' + Format(I);
        if InSet then begin
            R.Grp := 'X';
            R.Opt := R.Opt::B;
            R.Gu := Gd(1);
            R.Dur := 5000;
            R.Big := 500;
            R.Tm := 120000T;
            R.Dec := 2.5;
            R.DTm := Day(2);
            Evaluate(R.DF, '<1D>');
            R.RId := ChildId('C2');
        end;
        case I of
            2:
                R.Txt := 'abc';
            3:
                R.Txt := 'Abd';
            4:
                R.Txt := 'xay';
        end;
    end;

    // the filter that keeps rows 2, 3, 4 on one field
    local procedure Rng(F: Text; var X: Record "R3 Row")
    var
        D: DateFormula;
    begin
        case F of
            'Tag':
                X.SetRange(Tag, 1);
            'Opt':
                X.SetRange(Opt, X.Opt::B);
            'Gu':
                X.SetRange(Gu, Gd(1));
            'Dur':
                X.SetRange(Dur, 5000);
            'Big':
                X.SetRange(Big, 500);
            'Tm':
                X.SetRange(Tm, 120000T);
            'Dec':
                X.SetRange(Dec, 2.5);
            'DF':
                begin
                    Evaluate(D, '<1D>');
                    X.SetRange(DF, D);
                end;
            'RId':
                X.SetRange(RId, ChildId('C2'));
            'FSum':
                X.SetRange(FSum, 40);
            'FCnt':
                X.SetRange(FCnt, 2);
            'FMin':
                X.SetRange(FMin, 10);
            'FMax':
                X.SetRange(FMax, 30);
            'FAvg':
                X.SetRange(FAvg, 20);
            'FOwn':
                X.SetRange(FOwn, 3);
        end;
    end;

    local procedure Flt(F: Text; var X: Record "R3 Row")
    var
        D: DateFormula;
    begin
        case F of
            'Big':
                X.SetFilter(Big, '>%1', 200);
            'Tm':
                X.SetFilter(Tm, '>%1', 100000T);
            'DF':
                begin
                    Evaluate(D, '<1D>');
                    X.SetFilter(DF, '%1', D);
                end;
            'RId':
                X.SetFilter(RId, '%1', ChildId('C2'));
            'FOwn':
                X.SetFilter(FOwn, '>1');
        end;
    end;

    local procedure Cpy(F: Text; var X: Record "R3 Row")
    var
        S: Record "R3 Row";
    begin
        Rng(F, S);
        case F of
            'Big':
                S.CopyFilter(Big, X.Big);
            'Tm':
                S.CopyFilter(Tm, X.Tm);
            'Dec':
                S.CopyFilter(Dec, X.Dec);
            'DF':
                S.CopyFilter(DF, X.DF);
            'RId':
                S.CopyFilter(RId, X.RId);
            'FMax':
                S.CopyFilter(FMax, X.FMax);
            'FAvg':
                S.CopyFilter(FAvg, X.FAvg);
            'FOwn':
                S.CopyFilter(FOwn, X.FOwn);
        end;
    end;

    local procedure ViewOf(F: Text): Text
    var
        S: Record "R3 Row";
    begin
        Rng(F, S);
        exit(S.GetView(false));
    end;

    local procedure G1(var R: Record "R3 Row") T: Text
    var
        G: Integer;
    begin
        G := R.FilterGroup();
        R.FilterGroup(1);
        T := 'g1[' + R.GetFilters() + ']';
        R.FilterGroup(G);
    end;

    local procedure Ids(var R: Record "R3 Row") T: Text
    begin
        T := 'n' + Format(R.Count()) + ':';
        if R.FindSet() then
            repeat
                T += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    // a variable that never touched a filter
    local procedure Rd(L: Text)
    var
        C: Record "R3 Row";
        T: Text;
    begin
        T := Ids(C);
        Note(L, T + ' ' + G1(C));
    end;

    local procedure ViewTag(var A: Record "R3 Row")
    begin
        A.FilterGroup(1);
        A.SetView('where(Tag=filter(1))');
        A.FilterGroup(0);
    end;

    // a set of views, then a second writer on field F: SetView, CopyFilter or SetRecFilter
    local procedure ViewWriter(W: Text; F: Text)
    var
        A: Record "R3 Row";
        B: Record "R3 Row";
    begin
        ViewTag(A);
        B.FilterGroup(1);
        case W of
            'SV':
                B.SetView(ViewOf(F));
            'CF':
                Cpy(F, B);
            'RF':
                begin
                    B.FilterGroup(0);
                    B.Get(3);
                    B.FilterGroup(1);
                    B.SetRecFilter();
                end;
        end;
        B.FilterGroup(0);
        Rd('C');
        Note('A', G1(A) + ' n' + Format(A.Count()));
        Note('B', G1(B) + ' n' + Format(B.Count()));
    end;

    local procedure InPort(W: Text)
    var
        A: Record "R3 Row";
        H: Record "R3 Row" temporary;
        P: XmlPort "G1DPort";
        O: OutStream;
    begin
        H.Bl.CreateOutStream(O);
        Log.SetMode(W);
        ViewTag(A);
        P.SetDestination(O);
        P.Export();
        Rd('after');
        Note('A', G1(A) + ' n' + Format(A.Count()));
    end;

    procedure InExport(W: Text)
    var
        B: Record "R3 Row";
    begin
        Rd('pre');
        B.FilterGroup(1);
        case W of
            'SVDec':
                B.SetView(ViewOf('Dec'));
            'SVTag':
                B.SetView('where(Tag=filter(2))');
            'CFDec':
                Cpy('Dec', B);
            'SRDec':
                Rng('Dec', B);
        end;
        Note('B', G1(B));
        Rd('in');
    end;

    local procedure Trunc(F: Text)
    var
        A: Record "R3 Row";
        B: Record "R3 Row";
    begin
        A.FilterGroup(1);
        A.SetView(ViewOf(F));
        A.FilterGroup(0);
        Rd('C');
        ClearLastError();
        if not TryTrunc(B) then
            Note('TERR', GetLastErrorText())
        else
            Note('T', 'ok');
    end;

    local procedure TruncCopy(F: Text)
    var
        A: Record "R3 Row";
        B: Record "R3 Row";
    begin
        A.FilterGroup(1);
        Cpy(F, A);
        A.FilterGroup(0);
        Rd('C');
        ClearLastError();
        if not TryTrunc(B) then
            Note('TERR', GetLastErrorText())
        else
            Note('T', 'ok');
    end;

    [TryFunction]
    local procedure TryTrunc(var B: Record "R3 Row")
    var
        X: Record "R3 Row";
    begin
        B.Truncate();
        if TakeBack() then;
        Note('left', Ids(X));
    end;

    // a set of views, then a second writer that is SetRange or SetFilter
    local procedure Second(W: Text; F: Text)
    var
        A: Record "R3 Row";
        B: Record "R3 Row";
    begin
        ViewTag(A);
        B.FilterGroup(1);
        case W of
            'SR', 'SRn':
                Rng(F, B);
            'SF':
                Flt(F, B);
        end;
        B.FilterGroup(0);
        if W.EndsWith('n') then begin
            CountOnly(A, B);
            exit;
        end;
        Rd('C');
        Note('A', G1(A) + ' n' + Format(A.Count()));
        Note('B', G1(B) + ' n' + Format(B.Count()));
        Rd('C2');
    end;

    local procedure CountOnly(var A: Record "R3 Row"; var B: Record "R3 Row")
    var
        C: Record "R3 Row";
        D: Record "R3 Row";
        S: Text;
    begin
        Note('Cn', Format(C.Count()));
        if D.FindSet() then
            repeat
                S += Format(D.Id) + ',';
            until D.Next() = 0;
        Note('Cf', S);
        Note('Bn', Format(B.Count()));
        Note('An', Format(A.Count()));
    end;

    // a set of views, then a temporary record as the second writer and as a reader
    local procedure Temp(S: Text; W: Text)
    var
        A: Record "R3 Row";
        T: Record "R3 Row" temporary;
        I: Integer;
    begin
        for I := 1 to 6 do begin
            Row(T, I);
            T.Insert();
        end;
        A.FilterGroup(1);
        case S of
            'Tag':
                A.SetView('where(Tag=filter(1))');
            'Txt':
                A.SetView('where(Txt=filter(abc|Abd|zz5))');
        end;
        A.FilterGroup(0);
        T.FilterGroup(1);
        case W of
            'SRsame':
                T.SetRange(Tag, 2);
            'SRother':
                T.SetRange(Dec, 2.5);
            'SRclr':
                T.SetRange(Tag);
            'SRbig':
                T.SetRange(Big, 500);
            'NotCd':
                T.SetFilter(Cd, '<>@');
            'NotTxtN':
                T.SetFilter(Txt, '<>@');
            'SRflow':
                T.SetRange(FMax, 30);
        end;
        if W.EndsWith('N') then begin
            T.FilterGroup(0);
            CountOnly(A, A);
            exit;
        end;
        Note('Tg', G1(T));
        T.FilterGroup(0);
        Note('Tn', Ids(T));
        Rd('C');
        Note('A', G1(A) + ' n' + Format(A.Count()));
    end;

    local procedure Form(Fm: Text; var S: Record "R3 Row")
    begin
        case Fm of
            'TxtStar':
                S.SetFilter(Txt, '*a*');
            'TxtQm':
                S.SetFilter(Txt, 'ab?');
            'TxtAt':
                S.SetFilter(Txt, '@abd');
            'TxtAtStar':
                S.SetFilter(Txt, '@a*');
            'TxtNe':
                S.SetFilter(Txt, '<>abc');
            'TxtAnd':
                S.SetFilter(Txt, '>a&<y');
            'TxtOr':
                S.SetFilter(Txt, 'ab*|x*');
            'TxtNeStar':
                S.SetFilter(Txt, '<>*a*');
            'CdStar':
                S.SetFilter(Cd, '*3|*4');
            'CdNe':
                S.SetFilter(Cd, '<>C3&<>C4');
            'GuNe':
                S.SetFilter(Gu, '<>%1', Gd(2));
            'GuOr':
                S.SetFilter(Gu, '%1|%2', Gd(1), Gd(2));
            'DtNe':
                S.SetFilter(DTm, '<>%1', Day(1));
            'DtAnd':
                S.SetFilter(DTm, '>%1&<%2', Day(1), Day(3));
            'DurNe':
                S.SetFilter(Dur, '<>%1', 1000);
            'DurAnd':
                S.SetFilter(Dur, '>%1&<%2', 2000, 9000);
        end;
    end;

    local procedure CpyForm(Fm: Text; var X: Record "R3 Row")
    var
        S: Record "R3 Row";
    begin
        Form(Fm, S);
        if Fm.StartsWith('Txt') then
            S.CopyFilter(Txt, X.Txt);
        if Fm.StartsWith('Cd') then
            S.CopyFilter(Cd, X.Cd);
        if Fm.StartsWith('Gu') then
            S.CopyFilter(Gu, X.Gu);
        if Fm.StartsWith('Dt') then
            S.CopyFilter(DTm, X.DTm);
        if Fm.StartsWith('Dur') then
            S.CopyFilter(Dur, X.Dur);
    end;

    local procedure ByVal(C: Record "R3 Row")
    begin
        Note('byval', Ids(C) + ' ' + G1(C));
    end;

    // one filter form as the set (SetView, CopyFilter or SetFilter): read, pass by value, Truncate
    local procedure Forms(W: Text; Fm: Text)
    var
        A: Record "R3 Row";
        B: Record "R3 Row";
        C: Record "R3 Row";
        S: Record "R3 Row";
    begin
        A.FilterGroup(1);
        case W of
            'V':
                begin
                    Form(Fm, S);
                    A.SetView(S.GetView(false));
                end;
            'C':
                CpyForm(Fm, A);
            'F':
                Form(Fm, A);
        end;
        A.FilterGroup(0);
        Rd('C');
        ByVal(A);
        C.SetRange(Id, 1, 6);
        ByVal(C);
        if not TryTrunc(B) then
            Note('TERR', GetLastErrorText());
    end;
}
