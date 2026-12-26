// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
// local object: the cells need their own Blob fields, pages and procedures; no shared fixture has them.
// Probe: the hand-overs of Y49BlobStateHandOvers.al through a by-value parameter, a Variant, a return value and an array.

codeunit 97627 "LT Y49 Blob Variants"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT Y49 Blob State Lib";
        GV: Variant;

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

    // V holds a Blob value read from S (a field) or R (FieldRef.Value). Then one side acts, and U takes the value of V.
    local procedure TakeV(var Me: Record "LT Y49 Blob State Row"; var V: Variant; F: Integer)
    begin
        case F of
            2:
                Me.Bin := V;
            4:
                Me.BinU := V;
            else
                Me.BinE := V;
        end;
    end;

    // Seq: '' or 's' + action of the giver, or 't' + action of a record T that took the value of V first.
    local procedure Rest(F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"; var V: Variant): Text
    var
        T: Record "LT Y49 Blob State Row";
        U: Record "LT Y49 Blob State Row";
    begin
        U.Get(1);
        if Seq <> '' then
            if Seq[1] = 's' then
                Lib.Act(S, F, CopyStr(Seq, 2, 1))
            else begin
                T.Get(1);
                TakeV(T, V, F);
                Lib.Act(T, F, CopyStr(Seq, 2, 1));
            end;
        TakeV(U, V, F);
        exit(Lib.PairRR(F, S, U));
    end;

    local procedure RestRef(F: Integer; Seq: Text; var R: RecordRef; var V: Variant; var Base: Record "LT Y49 Blob State Row"): Text
    var
        T: Record "LT Y49 Blob State Row";
        U: Record "LT Y49 Blob State Row";
    begin
        U.Get(1);
        if Seq <> '' then
            if Seq[1] = 's' then
                Lib.ActRef(R, F, CopyStr(Seq, 2, 1), Base)
            else begin
                T.Get(1);
                TakeV(T, V, F);
                Lib.Act(T, F, CopyStr(Seq, 2, 1));
            end;
        TakeV(U, V, F);
        exit(Lib.PairFR(F, R, U));
    end;

    local procedure ByValue(V: Variant; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"): Text
    begin
        exit(Rest(F, Seq, S, V));
    end;

    local procedure ByValueRef(V: Variant; F: Integer; Seq: Text; var R: RecordRef; var Base: Record "LT Y49 Blob State Row"): Text
    begin
        exit(RestRef(F, Seq, R, V, Base));
    end;

    local procedure Dovl(St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"): Text
    var
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRec(S, St, F);
        case F of
            2:
                V := S.Bin;
            4:
                V := S.BinU;
            else
                V := S.BinE;
        end;
        exit(Rest(F, Seq, S, V));
    end;

    local procedure Dovg(St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"): Text
    var
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRec(S, St, F);
        case F of
            2:
                GV := S.Bin;
            4:
                GV := S.BinU;
            else
                GV := S.BinE;
        end;
        exit(Rest(F, Seq, S, GV));
    end;

    local procedure Dova(St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"): Text
    var
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRec(S, St, F);
        case F of
            2:
                Arr[1] := S.Bin;
            4:
                Arr[1] := S.BinU;
            else
                Arr[1] := S.BinE;
        end;
        exit(Rest(F, Seq, S, Arr[1]));
    end;

    local procedure Dovp(St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"): Text
    var
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRec(S, St, F);
        case F of
            2:
                exit(ByValue(S.Bin, F, Seq, S));
            4:
                exit(ByValue(S.BinU, F, Seq, S));
            else
                exit(ByValue(S.BinE, F, Seq, S));
        end;
    end;

    local procedure Dorl(St: Text; F: Integer; Seq: Text; Temp: Boolean): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        R: RecordRef;
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRef(R, St, F, Temp, Base);
        V := R.Field(F).Value;
        exit(RestRef(F, Seq, R, V, Base));
    end;

    local procedure Dorg(St: Text; F: Integer; Seq: Text; Temp: Boolean): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        R: RecordRef;
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRef(R, St, F, Temp, Base);
        GV := R.Field(F).Value;
        exit(RestRef(F, Seq, R, GV, Base));
    end;

    local procedure Dora(St: Text; F: Integer; Seq: Text; Temp: Boolean): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        R: RecordRef;
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRef(R, St, F, Temp, Base);
        Arr[1] := R.Field(F).Value;
        exit(RestRef(F, Seq, R, Arr[1], Base));
    end;

    local procedure Dorp(St: Text; F: Integer; Seq: Text; Temp: Boolean): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        R: RecordRef;
        V: Variant;
        Arr: array[2] of Variant;
    begin
        OpenRef(R, St, F, Temp, Base);
        exit(ByValueRef(R.Field(F).Value, F, Seq, R, Base));
    end;

    local procedure Cellvl(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dovl(St, F, Seq, STmp) + ' '
            else
                Res += Seq + '=' + Dovl(St, F, Seq, S) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellvg(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dovg(St, F, Seq, STmp) + ' '
            else
                Res += Seq + '=' + Dovg(St, F, Seq, S) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellva(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dova(St, F, Seq, STmp) + ' '
            else
                Res += Seq + '=' + Dova(St, F, Seq, S) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellvp(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dovp(St, F, Seq, STmp) + ' '
            else
                Res += Seq + '=' + Dovp(St, F, Seq, S) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellrl(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dorl(St, F, Seq, true) + ' '
            else
                Res += Seq + '=' + Dorl(St, F, Seq, false) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellrg(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dorg(St, F, Seq, true) + ' '
            else
                Res += Seq + '=' + Dorg(St, F, Seq, false) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellra(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dora(St, F, Seq, true) + ' '
            else
                Res += Seq + '=' + Dora(St, F, Seq, false) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    local procedure Cellrp(St: Text; F: Integer; Temp: Boolean; Seqs: Text; Expected: Text)
    var
        S: Record "LT Y49 Blob State Row";
        STmp: Record "LT Y49 Blob State Row" temporary;
        Res: Text;
        Seq: Text;
    begin
        foreach Seq in Seqs.Split(',') do
            if Temp then
                Res += Seq + '=' + Dorp(St, F, Seq, true) + ' '
            else
                Res += Seq + '=' + Dorp(St, F, Seq, false) + ' ';
        if Res <> Expected then
            Error('got %1', Res);
    end;

    [Test]
    procedure Va_vl_l_2_00()
    begin
        Cellvl('l', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_s_2_00()
    begin
        Cellvl('s', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_w_2_00()
    begin
        Cellvl('w', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sz=FFFT/FFFF:-|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vl_n_2_00()
    begin
        Cellvl('n', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTFF/FFFT:|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=TTFF/FFFT:|- tx=TTFF/FFFT:|- tw=TTFF/FFFT:|- ');
    end;

    [Test]
    procedure Va_vl_e_2_00()
    begin
        Cellvl('e', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_vl_f_2_00()
    begin
        Cellvl('f', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_vl_l_4_00()
    begin
        Cellvl('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_s_4_00()
    begin
        Cellvl('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_w_4_00()
    begin
        Cellvl('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vl_l_97600_00()
    begin
        Cellvl('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_s_97600_00()
    begin
        Cellvl('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_w_97600_00()
    begin
        Cellvl('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vl_l_2_10()
    begin
        Cellvl('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_s_2_10()
    begin
        Cellvl('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vl_w_2_10()
    begin
        Cellvl('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vg_l_2_00()
    begin
        Cellvg('l', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_s_2_00()
    begin
        Cellvg('s', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_w_2_00()
    begin
        Cellvg('w', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sz=FFFT/FFFF:-|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vg_n_2_00()
    begin
        Cellvg('n', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTFF/FFFT:|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=TTFF/FFFT:|- tx=TTFF/FFFT:|- tw=TTFF/FFFT:|- ');
    end;

    [Test]
    procedure Va_vg_e_2_00()
    begin
        Cellvg('e', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_vg_f_2_00()
    begin
        Cellvg('f', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_vg_l_4_00()
    begin
        Cellvg('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_s_4_00()
    begin
        Cellvg('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_w_4_00()
    begin
        Cellvg('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vg_l_97600_00()
    begin
        Cellvg('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_s_97600_00()
    begin
        Cellvg('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_w_97600_00()
    begin
        Cellvg('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vg_l_2_10()
    begin
        Cellvg('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_s_2_10()
    begin
        Cellvg('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vg_w_2_10()
    begin
        Cellvg('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_va_l_2_00()
    begin
        Cellva('l', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_s_2_00()
    begin
        Cellva('s', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_w_2_00()
    begin
        Cellva('w', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sz=FFFT/FFFF:-|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_va_n_2_00()
    begin
        Cellva('n', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTFF/FFFT:|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=TTFF/FFFT:|- tx=TTFF/FFFT:|- tw=TTFF/FFFT:|- ');
    end;

    [Test]
    procedure Va_va_e_2_00()
    begin
        Cellva('e', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_va_f_2_00()
    begin
        Cellva('f', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_va_l_4_00()
    begin
        Cellva('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_s_4_00()
    begin
        Cellva('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_w_4_00()
    begin
        Cellva('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_va_l_97600_00()
    begin
        Cellva('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_s_97600_00()
    begin
        Cellva('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_w_97600_00()
    begin
        Cellva('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_va_l_2_10()
    begin
        Cellva('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_s_2_10()
    begin
        Cellva('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_va_w_2_10()
    begin
        Cellva('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vp_l_2_00()
    begin
        Cellvp('l', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_s_2_00()
    begin
        Cellvp('s', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc sz=FFFT/FFTF:-|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_w_2_00()
    begin
        Cellvp('w', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sz=FFFT/FFFF:-|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vp_n_2_00()
    begin
        Cellvp('n', 2, false, ',sx,sw,sz,sm,tx,tw', '=TTFF/FFFT:|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=TTFF/FFFT:|- tx=TTFF/FFFT:|- tw=TTFF/FFFT:|- ');
    end;

    [Test]
    procedure Va_vp_e_2_00()
    begin
        Cellvp('e', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_vp_f_2_00()
    begin
        Cellvp('f', 2, false, ',sx,sw,sz,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sz=FFFT/FFFT:-|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_vp_l_4_00()
    begin
        Cellvp('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_s_4_00()
    begin
        Cellvp('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_w_4_00()
    begin
        Cellvp('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vp_l_97600_00()
    begin
        Cellvp('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_s_97600_00()
    begin
        Cellvp('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_w_97600_00()
    begin
        Cellvp('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_vp_l_2_10()
    begin
        Cellvp('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_s_2_10()
    begin
        Cellvp('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Qbc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_vp_w_2_10()
    begin
        Cellvp('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rl_l_2_00()
    begin
        Cellrl('l', 2, false, ',sx,sw,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_s_2_00()
    begin
        Cellrl('s', 2, false, ',sx,sw,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_w_2_00()
    begin
        Cellrl('w', 2, false, ',sx,sw,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rl_n_2_00()
    begin
        Cellrl('n', 2, false, ',sx,sw,sm,tx,tw', '=TTFF/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=TTFF/FFFT:-|- tx=TTFF/FFFT:-|- tw=TTFF/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rl_e_2_00()
    begin
        Cellrl('e', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rl_f_2_00()
    begin
        Cellrl('f', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rl_l_4_00()
    begin
        Cellrl('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_s_4_00()
    begin
        Cellrl('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_w_4_00()
    begin
        Cellrl('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rl_l_97600_00()
    begin
        Cellrl('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_s_97600_00()
    begin
        Cellrl('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_w_97600_00()
    begin
        Cellrl('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rl_l_2_10()
    begin
        Cellrl('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_s_2_10()
    begin
        Cellrl('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rl_w_2_10()
    begin
        Cellrl('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rg_l_2_00()
    begin
        Cellrg('l', 2, false, ',sx,sw,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_s_2_00()
    begin
        Cellrg('s', 2, false, ',sx,sw,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_w_2_00()
    begin
        Cellrg('w', 2, false, ',sx,sw,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rg_n_2_00()
    begin
        Cellrg('n', 2, false, ',sx,sw,sm,tx,tw', '=TTFF/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=TTFF/FFFT:-|- tx=TTFF/FFFT:-|- tw=TTFF/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rg_e_2_00()
    begin
        Cellrg('e', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rg_f_2_00()
    begin
        Cellrg('f', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rg_l_4_00()
    begin
        Cellrg('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_s_4_00()
    begin
        Cellrg('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_w_4_00()
    begin
        Cellrg('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rg_l_97600_00()
    begin
        Cellrg('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_s_97600_00()
    begin
        Cellrg('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_w_97600_00()
    begin
        Cellrg('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rg_l_2_10()
    begin
        Cellrg('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_s_2_10()
    begin
        Cellrg('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rg_w_2_10()
    begin
        Cellrg('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_ra_l_2_00()
    begin
        Cellra('l', 2, false, ',sx,sw,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_s_2_00()
    begin
        Cellra('s', 2, false, ',sx,sw,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_w_2_00()
    begin
        Cellra('w', 2, false, ',sx,sw,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_ra_n_2_00()
    begin
        Cellra('n', 2, false, ',sx,sw,sm,tx,tw', '=TTFF/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=TTFF/FFFT:-|- tx=TTFF/FFFT:-|- tw=TTFF/FFFT:-|- ');
    end;

    [Test]
    procedure Va_ra_e_2_00()
    begin
        Cellra('e', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_ra_f_2_00()
    begin
        Cellra('f', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_ra_l_4_00()
    begin
        Cellra('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_s_4_00()
    begin
        Cellra('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_w_4_00()
    begin
        Cellra('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_ra_l_97600_00()
    begin
        Cellra('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_s_97600_00()
    begin
        Cellra('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_w_97600_00()
    begin
        Cellra('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_ra_l_2_10()
    begin
        Cellra('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_s_2_10()
    begin
        Cellra('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_ra_w_2_10()
    begin
        Cellra('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rp_l_2_00()
    begin
        Cellrp('l', 2, false, ',sx,sw,sm,tx,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_s_2_00()
    begin
        Cellrp('s', 2, false, ',sx,sw,sm,tx,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc sm=TTTF/FFTF:abc|abc tx=TTTF/FFTF:abc|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_w_2_00()
    begin
        Cellrp('w', 2, false, ',sx,sw,sm,tx,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W sm=TTFF/FFFF:W|W tx=FFFF/FFFF:W|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rp_n_2_00()
    begin
        Cellrp('n', 2, false, ',sx,sw,sm,tx,tw', '=TTFF/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=TTFF/FFFT:-|- tx=TTFF/FFFT:-|- tw=TTFF/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rp_e_2_00()
    begin
        Cellrp('e', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rp_f_2_00()
    begin
        Cellrp('f', 2, false, ',sx,sw,sm,tx,tw', '=FFFT/FFFT:-|- sx=FFFF/FFFT:xyz|- sw=FFFF/FFFT:Q|- sm=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- tw=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Va_rp_l_4_00()
    begin
        Cellrp('l', 4, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_s_4_00()
    begin
        Cellrp('s', 4, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_w_4_00()
    begin
        Cellrp('w', 4, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rp_l_97600_00()
    begin
        Cellrp('l', 97600, false, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_s_97600_00()
    begin
        Cellrp('s', 97600, false, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_w_97600_00()
    begin
        Cellrp('w', 97600, false, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Va_rp_l_2_10()
    begin
        Cellrp('l', 2, true, ',sx,sw,tw', '=FFTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_s_2_10()
    begin
        Cellrp('s', 2, true, ',sx,sw,tw', '=TTTF/FFTF:abc|abc sx=FFFF/FFTF:xyz|abc sw=FFFF/FFTF:Q|abc tw=TTTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Va_rp_w_2_10()
    begin
        Cellrp('w', 2, true, ',sx,sw,tw', '=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|W sw=FFFF/FFFF:Q|W tw=FFFF/FFFF:W|W ');
    end;
}
