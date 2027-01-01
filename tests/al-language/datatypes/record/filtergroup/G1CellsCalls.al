// The calls of the G1CellsXxx test codeunits. Every call starts from the same committed rows with no group 1 filter,
// runs inside asserterror so its writes are undone, and takes the set back afterwards.
codeunit 84000 "G1CCell"
{
    var
        Rd: Codeunit "G1CRd";
        Out: TextBuilder;

    // Name is <family>_<writer or call>_<field or table>. The result is the observed parts, each starting with '|'.
    procedure Go(Name: Text): Text
    begin
        Clear(Out);
        Setup();
        ClearLastError();
        asserterror Body(Name);
        if GetLastErrorText() <> 'OK' then
            Out.Append(StrSubstNo('|ERR %1', GetLastErrorText()));
        if TakeBack() then;
        exit(Out.ToText());
    end;

    local procedure Body(Name: Text)
    var
        P: List of [Text];
    begin
        P := Name.Split('_');
        case P.Get(1) of
            'W':
                Writer(P.Get(2), P.Get(3));
            'H':
                KeyCell(P.Get(2), P.Get(3));
            'R':
                Reader(P.Get(2), P.Get(3));
            'X':
                AtSet(P.Get(2), P.Get(3));
            'G':
                if P.Get(3) = 'CK' then
                    OneCK(P.Get(2))
                else
                    OneGK(P.Get(2));
        end;
        Error('OK');
    end;

    procedure Note(L: Text; V: Text)
    begin
        Out.Append('|' + L + ' ' + V);
    end;

    [TryFunction]
    procedure TakeBack()
    var
        X: Record "G1CRow";
        C: Record "G1CCK";
        T: Record "G1CTK";
        G: Record "G1CGK";
        M: Record "G1CMK";
    begin
        X.FilterGroup(1);
        X.SetRange(Id);
        X.SetRange(Tag);
        X.SetRange(Dec);
        X.SetRange(Txt);
        X.SetRange(Dur);
        X.SetRange(Dt);
        X.SetRange(Flag);
        X.SetRange(Cd);
        X.SetRange(FSum);
        X.SetRange(FCount);
        X.SetRange(FExist);
        X.SetRange(LkCode);
        X.SetRange(LkText);
        X.SetRange(LkDec);
        X.SetRange(LkDate);
        X.SetRange(LkEnum);
        X.SetRange(LkBool);
        X.SetRange(LkOpt);
        X.SetRange(SLk);
        X.SetRange(SEx);
        C.FilterGroup(1);
        C.SetRange(K);
        C.SetRange(Tag);
        T.FilterGroup(1);
        T.SetRange(K);
        T.SetRange(Tag);
        G.FilterGroup(1);
        G.SetRange(K);
        G.SetRange(Tag);
        M.FilterGroup(1);
        M.SetRange(K);
        M.SetRange(L);
        M.SetRange(Tag);
    end;

    procedure Setup()
    var
        R: Record "G1CRow";
        Par: Record "G1CPar";
        Ch: Record "G1CChild";
        Mk: Record "G1CMark";
        C: Record "G1CCK";
        T: Record "G1CTK";
        G: Record "G1CGK";
        M: Record "G1CMK";
        I: Integer;
        J: Integer;
    begin
        if TakeBack() then;
        R.DeleteAll();
        Par.DeleteAll();
        Ch.DeleteAll();
        Mk.DeleteAll();
        C.DeleteAll();
        T.DeleteAll();
        G.DeleteAll();
        M.DeleteAll();
        for I := 1 to 6 do begin
            Row(R, I);
            R.Insert();
            Par.Init();
            Par.Code := 'P' + Format(I);
            Par.Cd := 'C' + Format(I);
            Par.Txt := 'T' + Format(I);
            Par.Dec := I + 0.5;
            Par.Dt := DMY2Date(I, 1, 2026);
            Par.Kind := Enum::"G1CKind".FromInteger((I - 1) mod 3 + 1);
            Par.Flag := (I mod 2) = 1;
            Par.Opt := (I - 1) mod 3 + 1;
            Par.Insert();
            for J := 1 to I do begin
                Ch.P := Par.Code;
                Ch.N := J;
                Ch.Amt := 10;
                Ch.Insert();
            end;
            if (I mod 2) = 1 then begin
                Mk.P := Par.Code;
                Mk.Insert();
            end;
        end;
        for I := 1 to 3 do begin
            C.K := 'K' + Format(I);
            C.Tag := I;
            C.Insert();
            T.K := 'K' + Format(I);
            T.Tag := I;
            T.Insert();
            G.K := Gd(I);
            G.Tag := I;
            G.Insert();
            M.K := 'K' + Format(I);
            M.L := I;
            M.Tag := I;
            M.Insert();
        end;
        Commit();
    end;

    local procedure Row(var R: Record "G1CRow"; I: Integer)
    begin
        R.Init();
        R.Id := I;
        R.Tag := I;
        R.Dec := I + 0.5;
        R.Txt := 'T' + Format(I);
        R.Dur := I * 1000;
        R.Dt := DMY2Date(I, 1, 2026);
        R.Flag := (I mod 2) = 1;
        R.Cd := 'C' + Format(I);
        R.Link := I + 1;
        R.PCode := 'P' + Format(I);
    end;

    local procedure Gd(I: Integer) G: Guid
    begin
        Evaluate(G, '{00000000-0000-0000-0000-00000000000' + Format(I) + '}');
    end;

    local procedure FillTemp(var Tm: Record "G1CRow" temporary)
    var
        I: Integer;
    begin
        for I := 1 to 6 do begin
            Row(Tm, I);
            Tm.Insert();
        end;
    end;

    local procedure TempSeen(var Tm: Record "G1CRow" temporary) T: Text
    begin
        T := Format(Tm.Count()) + ':';
        if Tm.FindSet() then
            repeat
                T += Format(Tm.Id) + ',';
            until Tm.Next() = 0;
    end;

    local procedure ByVal(R: Record "G1CRow"): Text
    var
        B: Record "G1CRow";
        T: Text;
    begin
        T := Format(R.Count()) + ':';
        if R.FindSet() then
            repeat
                T += Format(R.Id) + ',';
            until R.Next() = 0;
        exit(T + ' other ' + Format(B.Count()));
    end;

    // filters on field Kind that keep a proper subset of rows 1..6
    local procedure SetSrc(var S: Record "G1CRow"; F: Text)
    var
        D1: Duration;
        D3: Duration;
        D5: Duration;
    begin
        D1 := 1000;
        D3 := 3000;
        D5 := 5000;
        case F of
            'Tag':
                S.SetFilter(Tag, '1|3|5');
            'DecR':
                S.SetRange(Dec, 3.5, 5.5);
            'TxtE':
                S.SetRange(Txt, 'T3');
            'Dec':
                S.SetFilter(Dec, '%1|%2|%3', 1.5, 3.5, 5.5);
            'Txt':
                S.SetFilter(Txt, 'T1|T3|T5');
            'Dur':
                S.SetFilter(Dur, '%1|%2|%3', D1, D3, D5);
            'Dt':
                S.SetFilter(Dt, '%1|%2|%3', DMY2Date(1, 1, 2026), DMY2Date(3, 1, 2026), DMY2Date(5, 1, 2026));
            'Flag':
                S.SetFilter(Flag, '%1', true);
            'FSum':
                S.SetFilter(FSum, '10|30|50');
            'FCount':
                S.SetFilter(FCount, '1|3|5');
            'FExist':
                S.SetFilter(FExist, '%1', true);
            'LkCode':
                S.SetFilter(LkCode, 'C1|C3|C5');
            'LkText':
                S.SetFilter(LkText, 'T1|T3|T5');
            'LkDec':
                S.SetFilter(LkDec, '%1|%2|%3', 1.5, 3.5, 5.5);
            'LkDate':
                S.SetFilter(LkDate, '%1|%2|%3', DMY2Date(1, 1, 2026), DMY2Date(3, 1, 2026), DMY2Date(5, 1, 2026));
            'LkEnum':
                S.SetFilter(LkEnum, '%1|%2', Enum::"G1CKind"::A, Enum::"G1CKind"::C);
            'LkBool':
                S.SetFilter(LkBool, '%1', true);
            'LkOpt':
                S.SetFilter(LkOpt, '%1|%2', S.LkOpt::A, S.LkOpt::C);
        end;
    end;

    local procedure RangeSrc(var S: Record "G1CRow"; F: Text)
    var
        D3: Duration;
        D5: Duration;
    begin
        D3 := 3000;
        D5 := 5000;
        case F of
            'Dec':
                S.SetRange(Dec, 3.5, 5.5);
            'Txt':
                S.SetRange(Txt, 'T3', 'T5');
            'Dur':
                S.SetRange(Dur, D3, D5);
            'Dt':
                S.SetRange(Dt, DMY2Date(3, 1, 2026), DMY2Date(5, 1, 2026));
            'Flag':
                S.SetRange(Flag, true);
            'FSum':
                S.SetRange(FSum, 30, 50);
            'FCount':
                S.SetRange(FCount, 3, 5);
            'FExist':
                S.SetRange(FExist, true);
            'LkCode':
                S.SetRange(LkCode, 'C3', 'C5');
            'LkText':
                S.SetRange(LkText, 'T3', 'T5');
            'LkDec':
                S.SetRange(LkDec, 3.5, 5.5);
            'LkDate':
                S.SetRange(LkDate, DMY2Date(3, 1, 2026), DMY2Date(5, 1, 2026));
            'LkEnum':
                S.SetRange(LkEnum, Enum::"G1CKind"::C);
            'LkBool':
                S.SetRange(LkBool, true);
            'LkOpt':
                S.SetRange(LkOpt, S.LkOpt::C);
        end;
    end;

    local procedure CopyF(var S: Record "G1CRow"; var A: Record "G1CRow"; F: Text)
    begin
        case F of
            'Tag':
                S.CopyFilter(Tag, A.Tag);
            'Dec':
                S.CopyFilter(Dec, A.Dec);
            'Txt':
                S.CopyFilter(Txt, A.Txt);
            'Cd':
                S.CopyFilter(Cd, A.Cd);
            'Dur':
                S.CopyFilter(Dur, A.Dur);
            'Dt':
                S.CopyFilter(Dt, A.Dt);
            'Flag':
                S.CopyFilter(Flag, A.Flag);
            'FSum':
                S.CopyFilter(FSum, A.FSum);
            'FCount':
                S.CopyFilter(FCount, A.FCount);
            'FExist':
                S.CopyFilter(FExist, A.FExist);
            'LkCode':
                S.CopyFilter(LkCode, A.LkCode);
            'LkText':
                S.CopyFilter(LkText, A.LkText);
            'LkDec':
                S.CopyFilter(LkDec, A.LkDec);
            'LkDate':
                S.CopyFilter(LkDate, A.LkDate);
            'LkEnum':
                S.CopyFilter(LkEnum, A.LkEnum);
            'LkBool':
                S.CopyFilter(LkBool, A.LkBool);
            'LkOpt':
                S.CopyFilter(LkOpt, A.LkOpt);
        end;
    end;

    // writer W (V SetView, C CopyFilter, R SetRange, F SetFilter) in group 1 of variable A on field F
    local procedure Writer(W: Text; F: Text)
    var
        A: Record "G1CRow";
        B: Record "G1CRow";
        S: Record "G1CRow";
        Tm: Record "G1CRow" temporary;
        V: Text;
    begin
        FillTemp(Tm);
        Note('pre', Format(B.Count()));
        if W in ['V', 'C'] then
            SetSrc(S, F);
        if W = 'V' then
            V := S.GetView();
        A.FilterGroup(1);
        case W of
            'V':
                A.SetView(V);
            'C':
                CopyF(S, A, F);
            'R':
                RangeSrc(A, F);
            'F':
                SetSrc(A, F);
        end;
        A.FilterGroup(0);
        Note('B', Rd.Seen());
        Note('tmp', TempSeen(Tm));
        Note('val', ByVal(A));
        Note('A', Format(A.Count()));
        Note('B2', Format(B.Count()));
    end;

    local procedure KeyCell(W: Text; T: Text)
    begin
        case T of
            'CK':
                KeyCK(W);
            'TK':
                KeyTK(W);
            'GK':
                KeyGK(W);
            'MK':
                KeyMK(W);
        end;
    end;

    local procedure KeyCK(W: Text)
    var
        A: Record "G1CCK";
        B: Record "G1CCK";
        S: Record "G1CCK";
        X: Record "G1CCK";
        Tm: Record "G1CCK" temporary;
        V: Text;
    begin
        S.SetRange(K, 'K2');
        V := S.GetView();
        case W of
            'RF', 'TRF':
                if W = 'RF' then begin
                    A.Get('K2');
                    A.FilterGroup(1);
                    A.SetRecFilter();
                end else begin
                    Tm.K := 'K2';
                    Tm.Insert();
                    Tm.FilterGroup(1);
                    Tm.SetRecFilter();
                end;
            'SV':
                begin
                    A.FilterGroup(1);
                    A.SetView(V);
                end;
            'CF':
                begin
                    A.FilterGroup(1);
                    S.CopyFilter(K, A.K);
                end;
        end;
        Note('n', Format(B.Count()));
        if B.FindSet() then
            repeat
                Note('r', B.K);
            until B.Next() = 0;
        Note('get1', Format(B.Get('K1')));
        Note('get2', Format(B.Get('K2')));
        B.Init();
        B.K := 'K4';
        B.Tag := 4;
        Note('ins', Format(B.Insert()));
        Note('n', Format(B.Count()));
        B.K := 'K1';
        B.Tag := 9;
        Note('mod', Format(B.Modify()));
        B.K := 'K3';
        Note('del', Format(B.Delete()));
        Note('n', Format(B.Count()));
        X.FilterGroup(1);
        Note('g1', X.GetFilters());
        X.SetRange(K);
        X.FilterGroup(0);
        if X.FindSet() then
            repeat
                Note('raw', StrSubstNo('%1=%2', X.K, X.Tag));
            until X.Next() = 0;
    end;

    local procedure KeyTK(W: Text)
    var
        A: Record "G1CTK";
        B: Record "G1CTK";
        S: Record "G1CTK";
        X: Record "G1CTK";
        Tm: Record "G1CTK" temporary;
        V: Text;
    begin
        S.SetRange(K, 'K2');
        V := S.GetView();
        case W of
            'RF', 'TRF':
                if W = 'RF' then begin
                    A.Get('K2');
                    A.FilterGroup(1);
                    A.SetRecFilter();
                end else begin
                    Tm.K := 'K2';
                    Tm.Insert();
                    Tm.FilterGroup(1);
                    Tm.SetRecFilter();
                end;
            'SV':
                begin
                    A.FilterGroup(1);
                    A.SetView(V);
                end;
            'CF':
                begin
                    A.FilterGroup(1);
                    S.CopyFilter(K, A.K);
                end;
        end;
        Note('n', Format(B.Count()));
        if B.FindSet() then
            repeat
                Note('r', B.K);
            until B.Next() = 0;
        Note('get1', Format(B.Get('K1')));
        Note('get2', Format(B.Get('K2')));
        B.Init();
        B.K := 'K4';
        B.Tag := 4;
        Note('ins', Format(B.Insert()));
        Note('n', Format(B.Count()));
        B.K := 'K1';
        B.Tag := 9;
        Note('mod', Format(B.Modify()));
        B.K := 'K3';
        Note('del', Format(B.Delete()));
        Note('n', Format(B.Count()));
        X.FilterGroup(1);
        Note('g1', X.GetFilters());
        X.SetRange(K);
        X.FilterGroup(0);
        if X.FindSet() then
            repeat
                Note('raw', StrSubstNo('%1=%2', X.K, X.Tag));
            until X.Next() = 0;
    end;

    local procedure KeyGK(W: Text)
    var
        A: Record "G1CGK";
        B: Record "G1CGK";
        S: Record "G1CGK";
        X: Record "G1CGK";
        Tm: Record "G1CGK" temporary;
        V: Text;
    begin
        S.SetRange(K, Gd(2));
        V := S.GetView();
        case W of
            'RF', 'TRF':
                if W = 'RF' then begin
                    A.Get(Gd(2));
                    A.FilterGroup(1);
                    A.SetRecFilter();
                end else begin
                    Tm.K := Gd(2);
                    Tm.Insert();
                    Tm.FilterGroup(1);
                    Tm.SetRecFilter();
                end;
            'SV':
                begin
                    A.FilterGroup(1);
                    A.SetView(V);
                end;
            'CF':
                begin
                    A.FilterGroup(1);
                    S.CopyFilter(K, A.K);
                end;
        end;
        Note('n', Format(B.Count()));
        if B.FindSet() then
            repeat
                Note('r', Format(B.Tag));
            until B.Next() = 0;
        Note('get1', Format(B.Get(Gd(1))));
        Note('get2', Format(B.Get(Gd(2))));
        B.Init();
        B.K := Gd(4);
        B.Tag := 4;
        Note('ins', Format(B.Insert()));
        Note('n', Format(B.Count()));
        B.K := Gd(1);
        B.Tag := 9;
        Note('mod', Format(B.Modify()));
        B.K := Gd(3);
        Note('del', Format(B.Delete()));
        Note('n', Format(B.Count()));
        X.FilterGroup(1);
        Note('g1', X.GetFilters());
        X.SetRange(K);
        X.FilterGroup(0);
        if X.FindSet() then
            repeat
                Note('raw', Format(X.Tag));
            until X.Next() = 0;
    end;

    local procedure KeyMK(W: Text)
    var
        A: Record "G1CMK";
        B: Record "G1CMK";
        S: Record "G1CMK";
        X: Record "G1CMK";
        Tm: Record "G1CMK" temporary;
        V: Text;
    begin
        S.SetRange(K, 'K2');
        V := S.GetView();
        case W of
            'RF', 'TRF':
                if W = 'RF' then begin
                    A.Get('K2', 2);
                    A.FilterGroup(1);
                    A.SetRecFilter();
                end else begin
                    Tm.K := 'K2';
                    Tm.L := 2;
                    Tm.Insert();
                    Tm.FilterGroup(1);
                    Tm.SetRecFilter();
                end;
            'SV':
                begin
                    A.FilterGroup(1);
                    A.SetView(V);
                end;
            'CF':
                begin
                    A.FilterGroup(1);
                    S.CopyFilter(K, A.K);
                end;
        end;
        Note('n', Format(B.Count()));
        if B.FindSet() then
            repeat
                Note('r', B.K);
            until B.Next() = 0;
        Note('get1', Format(B.Get('K1', 1)));
        Note('get2', Format(B.Get('K2', 2)));
        B.Init();
        B.K := 'K4';
        B.L := 4;
        B.Tag := 4;
        Note('ins', Format(B.Insert()));
        Note('n', Format(B.Count()));
        B.K := 'K1';
        B.L := 1;
        B.Tag := 9;
        Note('mod', Format(B.Modify()));
        B.K := 'K3';
        B.L := 3;
        Note('del', Format(B.Delete()));
        Note('n', Format(B.Count()));
        X.FilterGroup(1);
        Note('g1', X.GetFilters());
        X.SetRange(K);
        X.SetRange(L);
        X.FilterGroup(0);
        if X.FindSet() then
            repeat
                Note('raw', StrSubstNo('%1,%2=%3', X.K, X.L, X.Tag));
            until X.Next() = 0;
    end;

    // one call alone from a second variable after SetRecFilter in group 1
    local procedure OneCK(C: Text)
    var
        A: Record "G1CCK";
        B: Record "G1CCK";
    begin
        A.Get('K2');
        A.FilterGroup(1);
        A.SetRecFilter();
        case C of
            'Get':
                Note('get1', Format(B.Get('K1')));
            'Ins':
                begin
                    B.K := 'K4';
                    Note('ins', Format(B.Insert()));
                end;
            'Mod':
                begin
                    B.K := 'K1';
                    B.Tag := 9;
                    Note('mod', Format(B.Modify()));
                end;
            'Del':
                begin
                    B.K := 'K3';
                    Note('del', Format(B.Delete()));
                end;
            'Count':
                Note('n', Format(B.Count()));
        end;
    end;

    local procedure OneGK(C: Text)
    var
        A: Record "G1CGK";
        B: Record "G1CGK";
    begin
        A.Get(Gd(2));
        A.FilterGroup(1);
        A.SetRecFilter();
        case C of
            'Get':
                Note('get1', Format(B.Get(Gd(1))));
            'Ins':
                begin
                    B.K := Gd(4);
                    Note('ins', Format(B.Insert()));
                end;
            'Mod':
                begin
                    B.K := Gd(1);
                    B.Tag := 9;
                    Note('mod', Format(B.Modify()));
                end;
            'Del':
                begin
                    B.K := Gd(3);
                    Note('del', Format(B.Delete()));
                end;
            'Count':
                Note('n', Format(B.Count()));
        end;
    end;

    local procedure Raw()
    var
        X: Record "G1CRow";
        T: Text;
    begin
        if TakeBack() then;
        if X.FindSet() then
            repeat
                T += StrSubstNo('%1/%2,', X.Id, X.Tag);
            until X.Next() = 0;
        Note('raw', T);
    end;

    // call C under a set on field F made by variable A with SetFilter
    local procedure Reader(C: Text; F: Text)
    var
        A: Record "G1CRow";
        B: Record "G1CRow";
        Tm: Record "G1CRow" temporary;
    begin
        FillTemp(Tm);
        A.FilterGroup(1);
        SetSrc(A, F);
        A.FilterGroup(0);
        case C of
            'Get':
                begin
                    Note('get2', Format(B.Get(2)));
                    Note('get3', Format(B.Get(3)));
                    Note('n', Format(B.Count()));
                end;
            'FindLast':
                begin
                    Note('found', Format(B.FindLast()));
                    Note('id', Format(B.Id));
                    Note('prev', Format(B.Next(-1)));
                    Note('id', Format(B.Id));
                    Note('first', Format(B.FindFirst()));
                    Note('id', Format(B.Id));
                end;
            'Modify':
                begin
                    B.Get(2);
                    B.Tag := 92;
                    Note('mod', Format(B.Modify()));
                    Note('seen', Rd.Seen());
                    Raw();
                end;
            'Validate':
                begin
                    B.Get(2);
                    B.Validate(Tag, 92);
                    Note('tag', Format(B.Tag));
                    B.Validate(Dec, 1.5);
                    B.Validate(Txt, 'T1');
                    Note('mod', Format(B.Modify(true)));
                    Note('seen', Rd.Seen());
                    Raw();
                end;
            'Rename':
                begin
                    B.Get(2);
                    Note('ren', Format(B.Rename(20)));
                    Note('seen', Rd.Seen());
                    Raw();
                end;
            'GetView':
                begin
                    Note('view0', B.GetView());
                    Note('filters0', B.GetFilters());
                    B.FilterGroup(1);
                    Note('view1', B.GetView());
                    Note('filters1', B.GetFilters());
                    B.FilterGroup(0);
                    Note('n', Format(B.Count()));
                end;
            'Count':
                begin
                    Note('n', Format(B.Count()));
                    Note('empty', Format(B.IsEmpty()));
                    B.SetRange(Id, 2);
                    Note('n2', Format(B.Count()));
                    Note('empty2', Format(B.IsEmpty()));
                end;
            'Temp':
                begin
                    Note('tmp', TempSeen(Tm));
                    Row(Tm, 8);
                    Note('ins', Format(Tm.Insert()));
                    Note('tmp', TempSeen(Tm));
                    Note('get2', Format(Tm.Get(2)));
                    Tm.Reset();
                    Note('reset', TempSeen(Tm));
                end;
            'ByVal':
                begin
                    Note('b', ByVal(B));
                    Note('holder', ByVal(A));
                end;
            'SetFilterSame':
                begin
                    B.FilterGroup(1);
                    case CopyStr(F, 1, 3) of
                        'Dec':
                            B.SetFilter(Dec, '%1|%2', 2.5, 3.5);
                        'Txt':
                            B.SetFilter(Txt, 'T2|T3');
                    end;
                    B.FilterGroup(0);
                    Note('seen', Rd.Seen());
                end;
            'SetFilterOther':
                begin
                    B.FilterGroup(1);
                    B.SetFilter(Tag, '2..5');
                    B.FilterGroup(0);
                    Note('seen', Rd.Seen());
                end;
            'TempSetRange':
                begin
                    Tm.FilterGroup(1);
                    case CopyStr(F, 1, 3) of
                        'Dec':
                            Tm.SetRange(Dec, 2.5, 3.5);
                        'Txt':
                            Tm.SetRange(Txt, 'T2', 'T3');
                    end;
                    Tm.FilterGroup(0);
                    Note('seen', Rd.Seen());
                    Note('tmp', TempSeen(Tm));
                end;
            'TempAt':
                begin
                    Tm.FilterGroup(1);
                    Tm.SetFilter(Txt, '<>@');
                    Tm.FilterGroup(0);
                    Note('seen', Rd.Seen());
                    Note('tmp', TempSeen(Tm));
                    Note('seen2', Rd.Seen());
                end;
            'TempAtCd':
                begin
                    Tm.FilterGroup(1);
                    Tm.SetFilter(Cd, '<>@');
                    Tm.FilterGroup(0);
                    Note('seen', Rd.Seen());
                    Note('tmp', TempSeen(Tm));
                    Note('seen2', Rd.Seen());
                end;
        end;
    end;

    // writers onto a set that already holds '<>@' on field F
    local procedure AtSet(W: Text; F: Text)
    var
        H: Record "G1CRow";
        A: Record "G1CRow";
        B: Record "G1CRow";
        S: Record "G1CRow";
        Tm: Record "G1CRow" temporary;
        V: Text;
    begin
        FillTemp(Tm);
        H.FilterGroup(1);
        if F = 'Txt' then
            H.SetFilter(Txt, '<>@')
        else
            H.SetFilter(Cd, '<>@');
        H.FilterGroup(0);
        case W of
            'CFother', 'SVother':
                S.SetFilter(Tag, '1|3|5');
            'CFsame', 'SVsame':
                if F = 'Txt' then
                    S.SetFilter(Txt, 'T1|T3|T5')
                else
                    S.SetFilter(Cd, 'C1|C3|C5');
        end;
        V := S.GetView();
        A.FilterGroup(1);
        case W of
            'SVother', 'SVsame':
                A.SetView(V);
            'CFother':
                S.CopyFilter(Tag, A.Tag);
            'CFsame':
                CopyF(S, A, F);
            'RF':
                begin
                    if A.Get(3) then;
                    A.SetRecFilter();
                end;
            'SR':
                A.SetRange(Tag, 3, 5);
        end;
        A.FilterGroup(0);
        Note('g1', Rd.G1());
        Note('n', Format(B.Count()));
        Note('ids', Rd.Ids());
        Note('n', Format(B.Count()));
        Note('get2', Format(B.Get(2)));
        Note('tmp', TempSeen(Tm));
        Note('after', Rd.Seen());
    end;
}
