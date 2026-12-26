// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
// local object: the cells need their own Blob fields, pages and procedures; no shared fixture has them.
// Probe: the two variables after one hands its Blob to the other, per state of the Blob and per temporary or stored holder.
// Every way a record or a Blob field value goes from one holder (S, the giver) to another (T, the receiver), per state of
// the giver's Blob, per temporary or stored holder and per Blob kind. S holds row 1. States: l loaded by CalcFields,
// s loaded and saved by Modify, w written and not saved ('W'), n never loaded, e an empty value loaded, f an empty value
// saved. After the hand-over a sequence runs: each step is a side (s, t) and an action: c CalcFields, x CalcFields after
// a third variable stored 'xyz' in the row, w CreateOutStream and a write of 'Q', z Clear of the field, m Modify, a the
// field := the other's field, v Validate with the other's field. A cell reads, per holder, the Blob against row 2
// ('wxyz') unread, row 3 ('abc') unread, row 3 loaded and row 4 (empty) unread, then both contents: SSSS/TTTT:s|t.
// A step that raises an error gives the cell 'ERR' and the start of the text.

codeunit 97626 "LT Y49 Blob States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT Y49 Blob State Lib";
        Given: Record "LT Y49 Blob State Row";
        GivenT: Record "LT Y49 Blob State Row" temporary;
        HSeq: Text;
        HGot: Text;
        HF: Integer;
        HTemp: Boolean;

    local procedure SeedText(St: Text): Text
    begin
        if St in ['e', 'f'] then
            exit('');
        exit('abc');
    end;

    local procedure OpenRec(var S: Record "LT Y49 Blob State Row"; St: Text; F: Integer)
    begin
        Lib.Seed(SeedText(St));
        if S.IsTemporary() then
            Lib.FillTemp(S, SeedText(St))
        else
            Clear(S);
        S.Get(1);
        case St of
            'l', 'e':
                Lib.CalcF(S, F);
            's', 'f':
                begin
                    Lib.CalcF(S, F);
                    S.Modify();
                end;
            'w':
                Lib.WriteF(S, F, 'W');
        end;
        Commit();
    end;

    // The written state of a RecordRef is a field write from a record that wrote 'W'.
    local procedure OpenRef(var R: RecordRef; St: Text; F: Integer; Temp: Boolean; var Base: Record "LT Y49 Blob State Row")
    var
        Tmp: Record "LT Y49 Blob State Row";
    begin
        Lib.Seed(SeedText(St));
        if Temp then begin
            Lib.FillTemp(Base, SeedText(St));
            R.GetTable(Base);
        end else
            R.Open(Database::"LT Y49 Blob State Row");
        R.Field(1).Value := 1;
        R.Find('=');
        case St of
            'l', 'e':
                R.Field(F).CalcField();
            's', 'f':
                begin
                    R.Field(F).CalcField();
                    R.Modify();
                end;
            'w':
                begin
                    Lib.WriteF(Tmp, F, 'W');
                    Lib.SetFR(R, Tmp, F);
                end;
        end;
        Commit();
    end;

    local procedure Give(var S: Record "LT Y49 Blob State Row"): Record "LT Y49 Blob State Row"
    begin
        exit(S);
    end;

    local procedure ByValue(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text): Text
    begin
        Lib.RunRR(Seq, F, S, P);
        exit(Lib.PairRR(F, S, P));
    end;

    local procedure DoRR(Route: Text; St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"; var C: Record "LT Y49 Blob State Row"): Text
    var
        Arr: array[2] of Record "LT Y49 Blob State Row";
        P: Page "LT Y49 Blob State Card";
        PT: Page "LT Y49 Blob State Temp Card";
        V: Variant;
    begin
        OpenRec(S, St, F);
        if C.IsTemporary() then
            Lib.FillTemp(C, SeedText(St));
        case Route of
            'none':
                C.Get(1);
            'assign':
                C := S;
            'copy':
                C.Copy(S);
            'transfer':
                C.TransferFields(S);
            'variant':
                begin
                    V := S;
                    C := V;
                end;
            'result':
                C := Give(S);
            'getrecord':
                begin
                    P.SetRecord(S);
                    P.GetRecord(C);
                end;
            'param':
                exit(ByValue(S, S, F, Seq));
            'array':
                begin
                    Arr[1] := S;
                    Lib.RunRR(Seq, F, S, Arr[1]);
                    exit(Lib.PairRR(F, S, Arr[1]));
                end;
            'setrecord':
                begin
                    P.SetRecord(S);
                    exit(P.RunSeq(Seq, F, S));
                end;
            'setrecordtemp':
                begin
                    PT.Prep(SeedText(St));
                    PT.SetRecord(S);
                    exit(PT.RunSeq(Seq, F, S));
                end;
            else
                Error('no route %1', Route);
        end;
        Lib.RunRR(Seq, F, S, C);
        exit(Lib.PairRR(F, S, C));
    end;

    local procedure RecRec(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    var
        S: Record "LT Y49 Blob State Row";
        C: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        CTmp: Record "LT Y49 Blob State Row" temporary;
    begin
        if TS and TT then
            exit(DoRR(Route, St, F, Seq, STmp, CTmp));
        if TS then
            exit(DoRR(Route, St, F, Seq, STmp, C));
        if TT then
            exit(DoRR(Route, St, F, Seq, S, CTmp));
        exit(DoRR(Route, St, F, Seq, S, C));
    end;

    local procedure DoRF(Route: Text; St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"): Text
    var
        T: RecordRef;
        V: Variant;
    begin
        OpenRec(S, St, F);
        case Route of
            'gettable':
                T.GetTable(S);
            'gettablevar':
                begin
                    V := S;
                    T.GetTable(V);
                end;
            else
                Error('no route %1', Route);
        end;
        Lib.RunRF(Seq, F, S, T);
        exit(Lib.PairRF(F, S, T));
    end;

    local procedure RecRef(Route: Text; St: Text; F: Integer; TS: Boolean; Seq: Text): Text
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
    begin
        if TS then
            exit(DoRF(Route, St, F, Seq, STmp));
        exit(DoRF(Route, St, F, Seq, S));
    end;

    local procedure DoFR(Route: Text; St: Text; F: Integer; TS: Boolean; Seq: Text; var C: Record "LT Y49 Blob State Row"): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        S: RecordRef;
    begin
        OpenRef(S, St, F, TS, Base);
        if C.IsTemporary() then
            Lib.FillTemp(C, SeedText(St));
        case Route of
            'refnone':
                C.Get(1);
            'settable':
                S.SetTable(C);
            'settablefalse':
                S.SetTable(C, false);
            else
                Error('no route %1', Route);
        end;
        Lib.RunFR(Seq, F, S, C, Base);
        exit(Lib.PairFR(F, S, C));
    end;

    local procedure RefRec(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    var
        C: Record "LT Y49 Blob State Row";
        CTmp: Record "LT Y49 Blob State Row" temporary;
    begin
        if TT then
            exit(DoFR(Route, St, F, TS, Seq, CTmp));
        exit(DoFR(Route, St, F, TS, Seq, C));
    end;

    local procedure RefRef(Route: Text; St: Text; F: Integer; TS: Boolean; Seq: Text): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        S: RecordRef;
        T: RecordRef;
        V: Variant;
    begin
        OpenRef(S, St, F, TS, Base);
        case Route of
            'refrefnone':
                begin
                    T.Open(Database::"LT Y49 Blob State Row");
                    T.Field(1).Value := 1;
                    T.Find('=');
                end;
            'duplicate':
                T := S.Duplicate();
            'refassign':
                T := S;
            'gettablevarref':
                begin
                    V := S;
                    T.GetTable(V);
                end;
            else
                Error('no route %1', Route);
        end;
        Lib.RunFF(Seq, F, S, T, Base);
        exit(Lib.PairFF(F, S, T));
    end;

    local procedure Typed(St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    begin
        if TS then
            OpenRec(GivenT, St, F)
        else
            OpenRec(Given, St, F);
        HSeq := Seq;
        HF := F;
        HTemp := TS;
        HGot := SeedText(St);
        if TT then
            Page.Run(Page::"LT Y49 Blob State Temp Card")
        else
            Page.Run(Page::"LT Y49 Blob State Card");
        exit(HGot);
    end;

    [PageHandler]
    procedure StateCard(var P: Page "LT Y49 Blob State Card")
    begin
        if HTemp then begin
            P.SetRecord(GivenT);
            HGot := P.RunSeq(HSeq, HF, GivenT);
        end else begin
            P.SetRecord(Given);
            HGot := P.RunSeq(HSeq, HF, Given);
        end;
    end;

    [PageHandler]
    procedure StateTempCard(var P: Page "LT Y49 Blob State Temp Card")
    begin
        P.Prep(HGot);
        if HTemp then begin
            P.SetRecord(GivenT);
            HGot := P.RunSeq(HSeq, HF, GivenT);
        end else begin
            P.SetRecord(Given);
            HGot := P.RunSeq(HSeq, HF, Given);
        end;
    end;

    local procedure Raw(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    begin
        case Route of
            'typed':
                exit(Typed(St, F, TS, TT, Seq));
            'gettable', 'gettablevar':
                exit(RecRef(Route, St, F, TS, Seq));
            'refnone', 'settable', 'settablefalse':
                exit(RefRec(Route, St, F, TS, TT, Seq));
            'refrefnone', 'duplicate', 'refassign', 'gettablevarref':
                exit(RefRef(Route, St, F, TS, Seq));
        end;
        exit(RecRec(Route, St, F, TS, TT, Seq));
    end;

    local procedure Cell(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    var
        Res: Text;
    begin
        asserterror begin
            Res := Raw(Route, St, F, TS, TT, Seq);
            Error('ok');
        end;
        if GetLastErrorText() <> 'ok' then
            exit('ERR' + ConvertStr(CopyStr(GetLastErrorText(), 1, 40), ' ', '_'));
        exit(Res);
    end;

    local procedure Matrix(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seqs: Text; Expected: Text)
    var
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            Res += Seq + '=' + Cell(Route, St, F, TS, TT, Seq) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    [Test]
    procedure St_none_l_2_00()
    begin
        Matrix('none', 'l', 2, false, false, 'ta,tv,tasx,tatx,tasw,tatw,tvsx,tvtw', 'ta=FFTF/FFTF:abc|abc tv=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tasw=FFFF/FFTF:Qbc|abc tatw=FFTF/FFFF:abc|Qbc tvsx=FFFF/FFTF:xyz|abc tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_s_2_00()
    begin
        Matrix('none', 's', 2, false, false, 'ta,tv,tasx,tatx,tasw,tatw,tvsx,tvtw', 'ta=TTTF/FFTF:abc|abc tv=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tasw=FFFF/FFTF:Qbc|abc tatw=TTTF/FFFF:abc|Qbc tvsx=FFFF/FFTF:xyz|abc tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_w_2_00()
    begin
        Matrix('none', 'w', 2, false, false, 'ta,tv,tasx,tatx,tasw,tatw,tvsx,tvtw', 'ta=FFFF/FFFF:W|W tv=FFFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tasw=FFFF/FFFF:Q|W tatw=FFFF/FFFF:W|Q tvsx=FFFF/FFFF:xyz|W tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_none_n_2_00()
    begin
        Matrix('none', 'n', 2, false, false, 'ta,tv,tasx,tatx,tasw,tatw,tvsx,tvtw', 'ta=TTFF/FFFT:|- tv=TTFF/FFFT:|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tasw=FFFF/FFFT:Q|- tatw=TTFF/FFFF:|Q tvsx=FFFF/FFFT:xyz|- tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_none_e_2_00()
    begin
        Matrix('none', 'e', 2, false, false, 'ta,tv,tasx,tatx,tasw,tatw,tvsx,tvtw', 'ta=FFFT/FFFT:-|- tv=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tasw=FFFF/FFFT:Q|- tatw=FFFT/FFFF:-|Q tvsx=FFFF/FFFT:xyz|- tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_none_f_2_00()
    begin
        Matrix('none', 'f', 2, false, false, 'ta,tv,tasx,tatx,tasw,tatw,tvsx,tvtw', 'ta=FFFT/FFFT:-|- tv=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tasw=FFFF/FFFT:Q|- tatw=FFFT/FFFF:-|Q tvsx=FFFF/FFFT:xyz|- tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_none_l_4_00()
    begin
        Matrix('none', 'l', 4, false, false, 'ta,tasx,tatx,tatw', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tatw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_s_4_00()
    begin
        Matrix('none', 's', 4, false, false, 'ta,tasx,tatx,tatw', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tatw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_l_97600_00()
    begin
        Matrix('none', 'l', 97600, false, false, 'ta,tasx,tatx,tatw', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tatw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_s_97600_00()
    begin
        Matrix('none', 's', 97600, false, false, 'ta,tasx,tatx,tatw', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tatw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_l_2_10()
    begin
        Matrix('none', 'l', 2, true, false, 'ta,tasx,tatx,tatw', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tatw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_s_2_10()
    begin
        Matrix('none', 's', 2, true, false, 'ta,tasx,tatx,tatw', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tatw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_l_2_01()
    begin
        Matrix('none', 'l', 2, false, true, 'ta,tasx,tatx,tatw', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tatw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_s_2_01()
    begin
        Matrix('none', 's', 2, false, true, 'ta,tasx,tatx,tatw', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tatw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_l_2_11()
    begin
        Matrix('none', 'l', 2, true, true, 'ta,tasx,tatx,tatw', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tatw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_none_s_2_11()
    begin
        Matrix('none', 's', 2, true, true, 'ta,tasx,tatx,tatw', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tatw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_assign_l_2_00()
    begin
        Matrix('assign', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_assign_s_2_00()
    begin
        Matrix('assign', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_assign_w_2_00()
    begin
        Matrix('assign', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_assign_n_2_00()
    begin
        Matrix('assign', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_assign_e_2_00()
    begin
        Matrix('assign', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_assign_f_2_00()
    begin
        Matrix('assign', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_assign_l_4_00()
    begin
        Matrix('assign', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_s_4_00()
    begin
        Matrix('assign', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_l_97600_00()
    begin
        Matrix('assign', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_s_97600_00()
    begin
        Matrix('assign', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_l_2_10()
    begin
        Matrix('assign', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_s_2_10()
    begin
        Matrix('assign', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_l_2_01()
    begin
        Matrix('assign', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_s_2_01()
    begin
        Matrix('assign', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_l_2_11()
    begin
        Matrix('assign', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_assign_s_2_11()
    begin
        Matrix('assign', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_l_2_00()
    begin
        Matrix('copy', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_copy_s_2_00()
    begin
        Matrix('copy', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_copy_w_2_00()
    begin
        Matrix('copy', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_copy_n_2_00()
    begin
        Matrix('copy', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_copy_e_2_00()
    begin
        Matrix('copy', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_copy_f_2_00()
    begin
        Matrix('copy', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_copy_l_4_00()
    begin
        Matrix('copy', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_s_4_00()
    begin
        Matrix('copy', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_l_97600_00()
    begin
        Matrix('copy', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_s_97600_00()
    begin
        Matrix('copy', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_l_2_10()
    begin
        Matrix('copy', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_s_2_10()
    begin
        Matrix('copy', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_l_2_01()
    begin
        Matrix('copy', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_s_2_01()
    begin
        Matrix('copy', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_l_2_11()
    begin
        Matrix('copy', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_copy_s_2_11()
    begin
        Matrix('copy', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_l_2_00()
    begin
        Matrix('transfer', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_transfer_s_2_00()
    begin
        Matrix('transfer', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/FFTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_transfer_w_2_00()
    begin
        Matrix('transfer', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_transfer_n_2_00()
    begin
        Matrix('transfer', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/FFFT:|- tx=TTFF/FFFF:|xyz sx=FFFF/FFFT:xyz|- tw=TTFF/FFFF:|Q sw=FFFF/FFFT:Q|- tz=TTFF/FFFT:|- tm=TTFF/FFFT:|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_transfer_e_2_00()
    begin
        Matrix('transfer', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_transfer_f_2_00()
    begin
        Matrix('transfer', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_transfer_l_4_00()
    begin
        Matrix('transfer', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_s_4_00()
    begin
        Matrix('transfer', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/FFTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_l_97600_00()
    begin
        Matrix('transfer', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_s_97600_00()
    begin
        Matrix('transfer', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/FFTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_l_2_10()
    begin
        Matrix('transfer', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_s_2_10()
    begin
        Matrix('transfer', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/FFTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_l_2_01()
    begin
        Matrix('transfer', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_s_2_01()
    begin
        Matrix('transfer', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/FFTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_l_2_11()
    begin
        Matrix('transfer', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_transfer_s_2_11()
    begin
        Matrix('transfer', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/FFTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_l_2_00()
    begin
        Matrix('variant', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_variant_s_2_00()
    begin
        Matrix('variant', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_variant_w_2_00()
    begin
        Matrix('variant', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_variant_n_2_00()
    begin
        Matrix('variant', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_variant_e_2_00()
    begin
        Matrix('variant', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_variant_f_2_00()
    begin
        Matrix('variant', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_variant_l_4_00()
    begin
        Matrix('variant', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_s_4_00()
    begin
        Matrix('variant', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_l_97600_00()
    begin
        Matrix('variant', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_s_97600_00()
    begin
        Matrix('variant', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_l_2_10()
    begin
        Matrix('variant', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_s_2_10()
    begin
        Matrix('variant', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_l_2_01()
    begin
        Matrix('variant', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_s_2_01()
    begin
        Matrix('variant', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_l_2_11()
    begin
        Matrix('variant', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_variant_s_2_11()
    begin
        Matrix('variant', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_l_2_00()
    begin
        Matrix('result', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_result_s_2_00()
    begin
        Matrix('result', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_result_w_2_00()
    begin
        Matrix('result', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_result_n_2_00()
    begin
        Matrix('result', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_result_e_2_00()
    begin
        Matrix('result', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_result_f_2_00()
    begin
        Matrix('result', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_result_l_4_00()
    begin
        Matrix('result', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_s_4_00()
    begin
        Matrix('result', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_l_97600_00()
    begin
        Matrix('result', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_s_97600_00()
    begin
        Matrix('result', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_l_2_10()
    begin
        Matrix('result', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_s_2_10()
    begin
        Matrix('result', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_l_2_01()
    begin
        Matrix('result', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_s_2_01()
    begin
        Matrix('result', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_l_2_11()
    begin
        Matrix('result', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_result_s_2_11()
    begin
        Matrix('result', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_l_2_00()
    begin
        Matrix('getrecord', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_getrecord_s_2_00()
    begin
        Matrix('getrecord', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_getrecord_w_2_00()
    begin
        Matrix('getrecord', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_getrecord_n_2_00()
    begin
        Matrix('getrecord', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_getrecord_e_2_00()
    begin
        Matrix('getrecord', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_getrecord_f_2_00()
    begin
        Matrix('getrecord', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_getrecord_l_4_00()
    begin
        Matrix('getrecord', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_s_4_00()
    begin
        Matrix('getrecord', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_l_97600_00()
    begin
        Matrix('getrecord', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_s_97600_00()
    begin
        Matrix('getrecord', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_l_2_10()
    begin
        Matrix('getrecord', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_s_2_10()
    begin
        Matrix('getrecord', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_l_2_01()
    begin
        Matrix('getrecord', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_s_2_01()
    begin
        Matrix('getrecord', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_l_2_11()
    begin
        Matrix('getrecord', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_getrecord_s_2_11()
    begin
        Matrix('getrecord', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_param_l_2_00()
    begin
        Matrix('param', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_param_s_2_00()
    begin
        Matrix('param', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_param_w_2_00()
    begin
        Matrix('param', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_param_n_2_00()
    begin
        Matrix('param', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_param_e_2_00()
    begin
        Matrix('param', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_param_f_2_00()
    begin
        Matrix('param', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_param_l_4_00()
    begin
        Matrix('param', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_param_s_4_00()
    begin
        Matrix('param', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_param_l_97600_00()
    begin
        Matrix('param', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_param_s_97600_00()
    begin
        Matrix('param', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_param_l_2_10()
    begin
        Matrix('param', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_param_s_2_10()
    begin
        Matrix('param', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_array_l_2_00()
    begin
        Matrix('array', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_array_s_2_00()
    begin
        Matrix('array', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_array_w_2_00()
    begin
        Matrix('array', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_array_n_2_00()
    begin
        Matrix('array', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_array_e_2_00()
    begin
        Matrix('array', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_array_f_2_00()
    begin
        Matrix('array', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_array_l_4_00()
    begin
        Matrix('array', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_array_s_4_00()
    begin
        Matrix('array', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_array_l_97600_00()
    begin
        Matrix('array', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_array_s_97600_00()
    begin
        Matrix('array', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecord_l_2_00()
    begin
        Matrix('setrecord', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_setrecord_s_2_00()
    begin
        Matrix('setrecord', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_setrecord_w_2_00()
    begin
        Matrix('setrecord', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_setrecord_n_2_00()
    begin
        Matrix('setrecord', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    procedure St_setrecord_e_2_00()
    begin
        Matrix('setrecord', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_setrecord_f_2_00()
    begin
        Matrix('setrecord', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_setrecord_l_4_00()
    begin
        Matrix('setrecord', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecord_s_4_00()
    begin
        Matrix('setrecord', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecord_l_97600_00()
    begin
        Matrix('setrecord', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecord_s_97600_00()
    begin
        Matrix('setrecord', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecord_l_2_10()
    begin
        Matrix('setrecord', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecord_s_2_10()
    begin
        Matrix('setrecord', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecordtemp_l_2_01()
    begin
        Matrix('setrecordtemp', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecordtemp_s_2_01()
    begin
        Matrix('setrecordtemp', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecordtemp_l_2_11()
    begin
        Matrix('setrecordtemp', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_setrecordtemp_s_2_11()
    begin
        Matrix('setrecordtemp', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_l_2_00()
    begin
        Matrix('typed', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_s_2_00()
    begin
        Matrix('typed', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_w_2_00()
    begin
        Matrix('typed', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_n_2_00()
    begin
        Matrix('typed', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvtw=TTFF/FFFF:|Q ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_e_2_00()
    begin
        Matrix('typed', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_f_2_00()
    begin
        Matrix('typed', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_l_4_00()
    begin
        Matrix('typed', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_s_4_00()
    begin
        Matrix('typed', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_l_97600_00()
    begin
        Matrix('typed', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_s_97600_00()
    begin
        Matrix('typed', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_l_2_10()
    begin
        Matrix('typed', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure St_typed_s_2_10()
    begin
        Matrix('typed', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure St_typed_l_2_01()
    begin
        Matrix('typed', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure St_typed_s_2_01()
    begin
        Matrix('typed', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure St_typed_l_2_11()
    begin
        Matrix('typed', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure St_typed_s_2_11()
    begin
        Matrix('typed', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettable_l_2_00()
    begin
        Matrix('gettable', 'l', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_gettable_s_2_00()
    begin
        Matrix('gettable', 's', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc sz=FFFT/TTTF:-|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_gettable_w_2_00()
    begin
        Matrix('gettable', 'w', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W sw=FFFF/FFFF:Q|W sz=FFFT/FFFF:-|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvsx=FFFF/FFFF:xyz|W ');
    end;

    [Test]
    procedure St_gettable_n_2_00()
    begin
        Matrix('gettable', 'n', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=TTFF/TTFF:|- tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz|- tm=TTFF/TTFF:|- sw=FFFF/TTFF:Q|- sz=FFFT/TTFF:-|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettable_e_2_00()
    begin
        Matrix('gettable', 'e', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettable_f_2_00()
    begin
        Matrix('gettable', 'f', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettable_l_4_00()
    begin
        Matrix('gettable', 'l', 4, false, false, ',tx,sx,tm,sw,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettable_s_4_00()
    begin
        Matrix('gettable', 's', 4, false, false, ',tx,sx,tm,sw,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettable_l_97600_00()
    begin
        Matrix('gettable', 'l', 97600, false, false, ',tx,sx,tm,sw,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettable_s_97600_00()
    begin
        Matrix('gettable', 's', 97600, false, false, ',tx,sx,tm,sw,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettable_l_2_11()
    begin
        Matrix('gettable', 'l', 2, true, true, ',tx,sx,tm,sw,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettable_s_2_11()
    begin
        Matrix('gettable', 's', 2, true, true, ',tx,sx,tm,sw,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevar_l_2_00()
    begin
        Matrix('gettablevar', 'l', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_gettablevar_s_2_00()
    begin
        Matrix('gettablevar', 's', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc sz=FFFT/TTTF:-|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_gettablevar_w_2_00()
    begin
        Matrix('gettablevar', 'w', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W sw=FFFF/FFFF:Q|W sz=FFFT/FFFF:-|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvsx=FFFF/FFFF:xyz|W ');
    end;

    [Test]
    procedure St_gettablevar_n_2_00()
    begin
        Matrix('gettablevar', 'n', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=TTFF/TTFF:|- tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz|- tm=TTFF/TTFF:|- sw=FFFF/TTFF:Q|- sz=FFFT/TTFF:-|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettablevar_e_2_00()
    begin
        Matrix('gettablevar', 'e', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettablevar_f_2_00()
    begin
        Matrix('gettablevar', 'f', 2, false, false, ',tx,sx,tm,sw,sz,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettablevar_l_4_00()
    begin
        Matrix('gettablevar', 'l', 4, false, false, ',tx,sx,tm,sw,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevar_s_4_00()
    begin
        Matrix('gettablevar', 's', 4, false, false, ',tx,sx,tm,sw,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevar_l_97600_00()
    begin
        Matrix('gettablevar', 'l', 97600, false, false, ',tx,sx,tm,sw,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sw=FFFF/FFTF:Qbc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevar_s_97600_00()
    begin
        Matrix('gettablevar', 's', 97600, false, false, ',tx,sx,tm,sw,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sw=FFFF/TTTF:Qbc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevar_l_2_11()
    begin
        Matrix('gettablevar', 'l', 2, true, true, ',tx,sx,tm,sw,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFT:abc|- sx=FFFF/FFTF:xyz|abc tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sw=FFFF/FFTF:Qbc|abc tatx=FFTF/FFFT:abc|- ');
    end;

    [Test]
    procedure St_gettablevar_s_2_11()
    begin
        Matrix('gettablevar', 's', 2, true, true, ',tx,sx,tm,sw,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFT:abc|- sx=FFFF/TTTF:xyz|abc tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sw=FFFF/TTTF:Qbc|abc tatx=TTTF/FFFT:abc|- ');
    end;

    [Test]
    procedure St_refnone_l_2_00()
    begin
        Matrix('refnone', 'l', 2, false, false, 'ta,tv,tasx,tatx,tatw', 'ta=FFTF/FFTF:abc|abc tv=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tatw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_refnone_s_2_00()
    begin
        Matrix('refnone', 's', 2, false, false, 'ta,tv,tasx,tatx,tatw', 'ta=TTTF/FFTF:abc|abc tv=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tatw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_refnone_w_2_00()
    begin
        Matrix('refnone', 'w', 2, false, false, 'ta,tv,tasx,tatx,tatw', 'ta=FFFF/FFFF:W|W tv=FFFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tatw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_refnone_n_2_00()
    begin
        Matrix('refnone', 'n', 2, false, false, 'ta,tv,tasx,tatx,tatw', 'ta=TTFF/FFFT:-|- tv=TTFF/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:-|xyz tatw=TTFF/FFFF:-|Q ');
    end;

    [Test]
    procedure St_refnone_e_2_00()
    begin
        Matrix('refnone', 'e', 2, false, false, 'ta,tv,tasx,tatx,tatw', 'ta=FFFT/FFFT:-|- tv=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tatw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_refnone_f_2_00()
    begin
        Matrix('refnone', 'f', 2, false, false, 'ta,tv,tasx,tatx,tatw', 'ta=FFFT/FFFT:-|- tv=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tatw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_refnone_l_4_00()
    begin
        Matrix('refnone', 'l', 4, false, false, 'ta,tasx,tatx', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refnone_s_4_00()
    begin
        Matrix('refnone', 's', 4, false, false, 'ta,tasx,tatx', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refnone_l_97600_00()
    begin
        Matrix('refnone', 'l', 97600, false, false, 'ta,tasx,tatx', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refnone_s_97600_00()
    begin
        Matrix('refnone', 's', 97600, false, false, 'ta,tasx,tatx', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_l_2_00()
    begin
        Matrix('settable', 'l', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc sm=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_settable_s_2_00()
    begin
        Matrix('settable', 's', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc sm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_settable_w_2_00()
    begin
        Matrix('settable', 'w', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W sm=TTFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_settable_n_2_00()
    begin
        Matrix('settable', 'n', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=TTFF/TTFF:-| tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:-|Q tz=TTFF/FFFT:-|- tm=TTFF/TTFF:-| sm=TTFF/TTFF:-| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:-|xyz tvtw=TTFF/FFFF:-|Q ');
    end;

    [Test]
    procedure St_settable_e_2_00()
    begin
        Matrix('settable', 'e', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_settable_f_2_00()
    begin
        Matrix('settable', 'f', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_settable_l_4_00()
    begin
        Matrix('settable', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_s_4_00()
    begin
        Matrix('settable', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_l_97600_00()
    begin
        Matrix('settable', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_s_97600_00()
    begin
        Matrix('settable', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_l_2_10()
    begin
        Matrix('settable', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_s_2_10()
    begin
        Matrix('settable', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_l_2_01()
    begin
        Matrix('settable', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_s_2_01()
    begin
        Matrix('settable', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_l_2_11()
    begin
        Matrix('settable', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settable_s_2_11()
    begin
        Matrix('settable', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_l_2_00()
    begin
        Matrix('settablefalse', 'l', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc sm=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvtw=FFTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_settablefalse_s_2_00()
    begin
        Matrix('settablefalse', 's', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc sm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvtw=TTTF/FFFF:abc|Qbc ');
    end;

    [Test]
    procedure St_settablefalse_w_2_00()
    begin
        Matrix('settablefalse', 'w', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W sm=TTFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvtw=FFFF/FFFF:W|Q ');
    end;

    [Test]
    procedure St_settablefalse_n_2_00()
    begin
        Matrix('settablefalse', 'n', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=TTFF/TTFF:-| tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:-|Q tz=TTFF/FFFT:-|- tm=TTFF/TTFF:-| sm=TTFF/TTFF:-| tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:-|xyz tvtw=TTFF/FFFF:-|Q ');
    end;

    [Test]
    procedure St_settablefalse_e_2_00()
    begin
        Matrix('settablefalse', 'e', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_settablefalse_f_2_00()
    begin
        Matrix('settablefalse', 'f', 2, false, false, ',tx,sx,tw,tz,tm,sm,tasx,tatx,tvtw', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvtw=FFFT/FFFF:-|Q ');
    end;

    [Test]
    procedure St_settablefalse_l_4_00()
    begin
        Matrix('settablefalse', 'l', 4, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_s_4_00()
    begin
        Matrix('settablefalse', 's', 4, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_l_97600_00()
    begin
        Matrix('settablefalse', 'l', 97600, false, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_s_97600_00()
    begin
        Matrix('settablefalse', 's', 97600, false, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_l_2_10()
    begin
        Matrix('settablefalse', 'l', 2, true, false, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_s_2_10()
    begin
        Matrix('settablefalse', 's', 2, true, false, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_l_2_01()
    begin
        Matrix('settablefalse', 'l', 2, false, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_s_2_01()
    begin
        Matrix('settablefalse', 's', 2, false, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_l_2_11()
    begin
        Matrix('settablefalse', 'l', 2, true, true, ',tx,sx,tw,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_settablefalse_s_2_11()
    begin
        Matrix('settablefalse', 's', 2, true, true, ',tx,sx,tw,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refrefnone_l_2_00()
    begin
        Matrix('refrefnone', 'l', 2, false, false, 'ta,tv,tasx,tatx', 'ta=FFTF/FFTF:abc|abc tv=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refrefnone_s_2_00()
    begin
        Matrix('refrefnone', 's', 2, false, false, 'ta,tv,tasx,tatx', 'ta=TTTF/FFTF:abc|abc tv=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refrefnone_w_2_00()
    begin
        Matrix('refrefnone', 'w', 2, false, false, 'ta,tv,tasx,tatx', 'ta=FFFF/FFFF:W|W tv=FFFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure St_refrefnone_n_2_00()
    begin
        Matrix('refrefnone', 'n', 2, false, false, 'ta,tv,tasx,tatx', 'ta=TTFF/FFFT:-|- tv=TTFF/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:-|xyz ');
    end;

    [Test]
    procedure St_refrefnone_e_2_00()
    begin
        Matrix('refrefnone', 'e', 2, false, false, 'ta,tv,tasx,tatx', 'ta=FFFT/FFFT:-|- tv=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure St_refrefnone_f_2_00()
    begin
        Matrix('refrefnone', 'f', 2, false, false, 'ta,tv,tasx,tatx', 'ta=FFFT/FFFT:-|- tv=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure St_refrefnone_l_4_00()
    begin
        Matrix('refrefnone', 'l', 4, false, false, 'ta,tasx,tatx', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refrefnone_s_4_00()
    begin
        Matrix('refrefnone', 's', 4, false, false, 'ta,tasx,tatx', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refrefnone_l_97600_00()
    begin
        Matrix('refrefnone', 'l', 97600, false, false, 'ta,tasx,tatx', 'ta=FFTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refrefnone_s_97600_00()
    begin
        Matrix('refrefnone', 's', 97600, false, false, 'ta,tasx,tatx', 'ta=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_duplicate_l_2_00()
    begin
        Matrix('duplicate', 'l', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sm=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_duplicate_s_2_00()
    begin
        Matrix('duplicate', 's', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_duplicate_w_2_00()
    begin
        Matrix('duplicate', 'w', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W sm=TTFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvsx=FFFF/FFFF:xyz|W ');
    end;

    [Test]
    procedure St_duplicate_n_2_00()
    begin
        Matrix('duplicate', 'n', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=TTFF/TTFF:-|- tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz|- tm=TTFF/TTFF:-|- sm=TTFF/TTFF:-|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_duplicate_e_2_00()
    begin
        Matrix('duplicate', 'e', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_duplicate_f_2_00()
    begin
        Matrix('duplicate', 'f', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_duplicate_l_4_00()
    begin
        Matrix('duplicate', 'l', 4, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_duplicate_s_4_00()
    begin
        Matrix('duplicate', 's', 4, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_duplicate_l_97600_00()
    begin
        Matrix('duplicate', 'l', 97600, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_duplicate_s_97600_00()
    begin
        Matrix('duplicate', 's', 97600, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_duplicate_l_2_11()
    begin
        Matrix('duplicate', 'l', 2, true, true, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_duplicate_s_2_11()
    begin
        Matrix('duplicate', 's', 2, true, true, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_refassign_l_2_00()
    begin
        Matrix('refassign', 'l', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc sm=TTTF/TTTF:abc|abc tasx=FFFF/FFFF:xyz|xyz tatx=FFFF/FFFF:xyz|xyz tvsx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_s_2_00()
    begin
        Matrix('refassign', 's', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc sm=TTTF/TTTF:abc|abc tasx=FFFF/FFFF:xyz|xyz tatx=FFFF/FFFF:xyz|xyz tvsx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_w_2_00()
    begin
        Matrix('refassign', 'w', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:W|W sm=TTFF/TTFF:W|W tasx=FFFF/FFFF:xyz|xyz tatx=FFFF/FFFF:xyz|xyz tvsx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_n_2_00()
    begin
        Matrix('refassign', 'n', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=TTFF/TTFF:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:-|- sm=TTFF/TTFF:-|- tasx=FFFF/FFFF:xyz|xyz tatx=FFFF/FFFF:xyz|xyz tvsx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_e_2_00()
    begin
        Matrix('refassign', 'e', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFF:xyz|xyz tatx=FFFF/FFFF:xyz|xyz tvsx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_f_2_00()
    begin
        Matrix('refassign', 'f', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFF:xyz|xyz tatx=FFFF/FFFF:xyz|xyz tvsx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_l_4_00()
    begin
        Matrix('refassign', 'l', 4, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_s_4_00()
    begin
        Matrix('refassign', 's', 4, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_l_97600_00()
    begin
        Matrix('refassign', 'l', 97600, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_s_97600_00()
    begin
        Matrix('refassign', 's', 97600, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_l_2_11()
    begin
        Matrix('refassign', 'l', 2, true, true, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_refassign_s_2_11()
    begin
        Matrix('refassign', 's', 2, true, true, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure St_gettablevarref_l_2_00()
    begin
        Matrix('gettablevarref', 'l', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc sm=TTTF/FFTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=FFTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_gettablevarref_s_2_00()
    begin
        Matrix('gettablevarref', 's', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc sm=TTTF/TTTF:abc|abc tasx=FFFF/FFTF:xyz|abc tatx=TTTF/FFFF:abc|xyz tvsx=FFFF/FFTF:xyz|abc ');
    end;

    [Test]
    procedure St_gettablevarref_w_2_00()
    begin
        Matrix('gettablevarref', 'w', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W sm=TTFF/FFFF:W|W tasx=FFFF/FFFF:xyz|W tatx=FFFF/FFFF:W|xyz tvsx=FFFF/FFFF:xyz|W ');
    end;

    [Test]
    procedure St_gettablevarref_n_2_00()
    begin
        Matrix('gettablevarref', 'n', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=TTFF/TTFF:-|- tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz|- tm=TTFF/TTFF:-|- sm=TTFF/TTFF:-|- tasx=FFFF/FFFT:xyz|- tatx=TTFF/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettablevarref_e_2_00()
    begin
        Matrix('gettablevarref', 'e', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettablevarref_f_2_00()
    begin
        Matrix('gettablevarref', 'f', 2, false, false, ',tx,sx,tm,sm,tasx,tatx,tvsx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tasx=FFFF/FFFT:xyz|- tatx=FFFT/FFFF:-|xyz tvsx=FFFF/FFFT:xyz|- ');
    end;

    [Test]
    procedure St_gettablevarref_l_4_00()
    begin
        Matrix('gettablevarref', 'l', 4, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevarref_s_4_00()
    begin
        Matrix('gettablevarref', 's', 4, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevarref_l_97600_00()
    begin
        Matrix('gettablevarref', 'l', 97600, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevarref_s_97600_00()
    begin
        Matrix('gettablevarref', 's', 97600, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevarref_l_2_11()
    begin
        Matrix('gettablevarref', 'l', 2, true, true, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure St_gettablevarref_s_2_11()
    begin
        Matrix('gettablevarref', 's', 2, true, true, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

}
