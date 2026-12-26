// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
// local object: the cells need their own Blob fields, pages and procedures; no shared fixture has them.
// Probe: the same states through page, event, codeunit and RecordRef moves (cells as in Y49BlobStateHandOvers.al).

codeunit 97625 "LT Y49 Blob Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT Y49 Blob State Lib";
        Opener: Codeunit "LT Y49 Blob State Open";
        Events: Codeunit "LT Y49 Blob State Events";
        Given: Record "LT Y49 Blob State Row";
        GivenT: Record "LT Y49 Blob State Row" temporary;
        HRoute: Text;
        HState: Text;
        HSeq: Text;
        HGot: Text;
        HF: Integer;
        HTemp: Boolean;
        HTempT: Boolean;

    local procedure ByTemp(P: Record "LT Y49 Blob State Row" temporary; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text): Text
    begin
        Lib.RunRR(Seq, F, S, P);
        exit(Lib.PairRR(F, S, P));
    end;

    local procedure ByArr(P: array[2] of Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text): Text
    begin
        Lib.RunRR(Seq, F, S, P[1]);
        exit(Lib.PairRR(F, S, P[1]));
    end;

    local procedure ByRef(P: RecordRef; var S: RecordRef; F: Integer; Seq: Text; var Base: Record "LT Y49 Blob State Row"): Text
    begin
        Lib.RunFF(Seq, F, S, P, Base);
        exit(Lib.PairFF(F, S, P));
    end;

    local procedure GiveRef(var S: RecordRef): RecordRef
    begin
        exit(S);
    end;

    local procedure DoRR(Route: Text; St: Text; F: Integer; Seq: Text; var S: Record "LT Y49 Blob State Row"; var C: Record "LT Y49 Blob State Row"): Text
    var
        Arr: array[2] of Record "LT Y49 Blob State Row";
        Arr2: array[2] of Record "LT Y49 Blob State Row";
        W: Record "LT Y49 Blob State Row";
        Box: Codeunit "LT Y49 Blob State Box";
        P: Page "LT Y49 Blob State Card";
        Letters: Text;
        Res: Text;
        Step: Integer;
    begin
        Opener.OpenRec(S, St, F);
        if C.IsTemporary() then
            Lib.FillTemp(C, Opener.SeedText(St));
        case Route of
            'copyshare', 'copyshareerr':
                C.Copy(S, true);
            'eventval':
                begin
                    Events.OnGive(S, S, F, Seq, Res);
                    exit(Res);
                end;
            'eventtemp':
                begin
                    Events.OnGiveTemp(S, S, F, Seq, Res);
                    exit(Res);
                end;
            'eventtwo':
                begin
                    Events.OnGiveTwo(S, S, F, Seq, Step, Res);
                    exit(Res);
                end;
            'tableevent':
                begin
                    Box.Start(F, Seq);
                    S.Modify();
                    Res := Box.Stop();
                    Letters := Lib.Got(S, F);
                    exit(Letters + ':' + Lib.Content(S, F) + '|' + Res);
                end;
            'paramtemp':
                exit(ByTemp(S, S, F, Seq));
            'pageparam':
                exit(P.ByVal(S, S, F, Seq));
            'arrparam':
                begin
                    Arr[1] := S;
                    exit(ByArr(Arr, Arr[1], F, Seq));
                end;
            'arrassign':
                begin
                    Arr[1] := S;
                    Arr2[1] := Arr[1];
                    Lib.RunRR(Seq, F, Arr[1], Arr2[1]);
                    exit(Lib.PairRR(F, Arr[1], Arr2[1]));
                end;
            'settableview':
                begin
                    P.SetRecord(S);
                    W.SetRange(Id, 1, 3);
                    P.SetTableView(W);
                    exit(P.RunSeq(Seq, F, S));
                end;
            'pagevarget':
                begin
                    P.SetRecord(S);
                    P.RunModal();
                    P.GetRecord(C);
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

    local procedure DoFR(Route: Text; St: Text; F: Integer; TS: Boolean; Seq: Text; var C: Record "LT Y49 Blob State Row"): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        S: RecordRef;
        V: Variant;
    begin
        Opener.OpenRef(S, St, F, TS, Base);
        if C.IsTemporary() then
            Lib.FillTemp(C, Opener.SeedText(St));
        case Route of
            'settableshare', 'settableshareerr':
                S.SetTable(C, true);
            'settablevarrec':
                begin
                    V := C;
                    S.SetTable(V);
                    C := V;
                end;
        end;
        Lib.RunFR(Seq, F, S, C, Base);
        exit(Lib.PairFR(F, S, C));
    end;

    local procedure RefRef(Route: Text; St: Text; F: Integer; TS: Boolean; Seq: Text): Text
    var
        Base: Record "LT Y49 Blob State Row" temporary;
        S: RecordRef;
        T: RecordRef;
        V: Variant;
        Res: Text;
    begin
        Opener.OpenRef(S, St, F, TS, Base);
        case Route of
            'settablevarref':
                begin
                    T.Open(Database::"LT Y49 Blob State Row");
                    V := T;
                    S.SetTable(V);
                end;
            'paramref':
                exit(ByRef(S, S, F, Seq, Base));
            'resultref':
                T := GiveRef(S);
            'varref':
                begin
                    V := S;
                    T := V;
                end;
            'eventref':
                begin
                    Events.OnGiveRef(S, S, F, Seq, Base, Res);
                    exit(Res);
                end;
        end;
        Lib.RunFF(Seq, F, S, T, Base);
        exit(Lib.PairFF(F, S, T));
    end;

    local procedure Paged(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    var
        P: Integer;
    begin
        if TS then
            Opener.OpenRec(GivenT, St, F)
        else
            Opener.OpenRec(Given, St, F);
        HRoute := Route;
        HState := St;
        HSeq := Seq;
        HF := F;
        HTemp := TS;
        HTempT := TT;
        HGot := 'not run';
        P := Page::"LT Y49 Blob State Card";
        if TT then
            P := Page::"LT Y49 Blob State Temp Card";
        case Route of
            'pagerun':
                if TS then
                    Page.Run(P, GivenT)
                else
                    Page.Run(P, Given);
            'pagemodal':
                if TS then begin
                    if Page.RunModal(P, GivenT) = Action::OK then;
                    HGot += '>' + Lib.Got(GivenT, F) + ':' + Lib.Content(GivenT, F);
                end else begin
                    if Page.RunModal(P, Given) = Action::OK then;
                    HGot += '>' + Lib.Got(Given, F) + ':' + Lib.Content(Given, F);
                end;
            'typedget':
                Page.Run(Page::"LT Y49 Blob State Card");
            else
                Page.Run(Page::"LT Y49 Blob State Host");
        end;
        exit(HGot);
    end;

    [PageHandler]
    procedure StateCard(var P: Page "LT Y49 Blob State Card")
    var
        C: Record "LT Y49 Blob State Row";
        CTmp: Record "LT Y49 Blob State Row" temporary;
    begin
        if HRoute = 'typedget' then begin
            if HTemp then
                P.SetRecord(GivenT)
            else
                P.SetRecord(Given);
            if HTempT then
                P.GetRecord(CTmp)
            else
                P.GetRecord(C);
            if HTemp and HTempT then
                HGot := Both(GivenT, CTmp);
            if HTemp and not HTempT then
                HGot := Both(GivenT, C);
            if not HTemp and HTempT then
                HGot := Both(Given, CTmp);
            if not HTemp and not HTempT then
                HGot := Both(Given, C);
            exit;
        end;
        if HTemp then
            HGot := P.RunSeq(HSeq, HF, GivenT)
        else
            HGot := P.RunSeq(HSeq, HF, Given);
    end;

    local procedure Both(var S: Record "LT Y49 Blob State Row"; var T: Record "LT Y49 Blob State Row"): Text
    begin
        Lib.RunRR(HSeq, HF, S, T);
        exit(Lib.PairRR(HF, S, T));
    end;

    [PageHandler]
    procedure StateTempCard(var P: Page "LT Y49 Blob State Temp Card")
    begin
        if HTemp then
            HGot := P.RunSeq(HSeq, HF, GivenT)
        else
            HGot := P.RunSeq(HSeq, HF, Given);
    end;

    [ModalPageHandler]
    procedure StateModal(var P: Page "LT Y49 Blob State Card"; var Answer: Action)
    begin
        Answer := Action::OK;
        if HRoute <> 'pagemodal' then
            exit;
        if HTemp then
            HGot := P.RunSeq(HSeq, HF, GivenT)
        else
            HGot := P.RunSeq(HSeq, HF, Given);
    end;

    [ModalPageHandler]
    procedure StateTempModal(var P: Page "LT Y49 Blob State Temp Card"; var Answer: Action)
    begin
        Answer := Action::OK;
        if HTemp then
            HGot := P.RunSeq(HSeq, HF, GivenT)
        else
            HGot := P.RunSeq(HSeq, HF, Given);
    end;

    [PageHandler]
    procedure HostCard(var P: Page "LT Y49 Blob State Host")
    var
        C: Record "LT Y49 Blob State Row";
        CTmp: Record "LT Y49 Blob State Row" temporary;
    begin
        if HRoute = 'partget' then begin
            if HTempT then
                HGot := P.PartGet(HState, HSeq, HF, CTmp)
            else
                HGot := P.PartGet(HState, HSeq, HF, C);
            exit;
        end;
        if HTemp then
            HGot := P.PartSet(HSeq, HF, GivenT)
        else
            HGot := P.PartSet(HSeq, HF, Given);
    end;

    local procedure Raw(Route: Text; St: Text; F: Integer; TS: Boolean; TT: Boolean; Seq: Text): Text
    var
        C: Record "LT Y49 Blob State Row";
        CTmp: Record "LT Y49 Blob State Row" temporary;
    begin
        HRoute := Route;
        case Route of
            'pagerun', 'pagemodal', 'typedget', 'partget', 'partset':
                exit(Paged(Route, St, F, TS, TT, Seq));
            'settableshare', 'settableshareerr', 'settablevarrec':
                if TT then
                    exit(DoFR(Route, St, F, TS, Seq, CTmp))
                else
                    exit(DoFR(Route, St, F, TS, Seq, C));
            'settablevarref', 'paramref', 'resultref', 'varref', 'eventref':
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
    procedure Mo_copyshare_l_2_11()
    begin
        Matrix('copyshare', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_copyshare_s_2_11()
    begin
        Matrix('copyshare', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_copyshare_w_2_11()
    begin
        Matrix('copyshare', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_copyshare_n_2_11()
    begin
        Matrix('copyshare', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_copyshare_e_2_11()
    begin
        Matrix('copyshare', 'e', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_copyshare_f_2_11()
    begin
        Matrix('copyshare', 'f', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_copyshareerr_l_2_00()
    begin
        Matrix('copyshareerr', 'l', 2, false, false, 'ta', 'ta=ERRThe_COPY_function_can_only_be_used_with_ ');
    end;

    [Test]
    procedure Mo_copyshareerr_l_2_10()
    begin
        Matrix('copyshareerr', 'l', 2, true, false, 'ta', 'ta=ERRThe_COPY_function_can_only_be_used_with_ ');
    end;

    [Test]
    procedure Mo_copyshareerr_l_2_01()
    begin
        Matrix('copyshareerr', 'l', 2, false, true, 'ta', 'ta=ERRThe_COPY_function_can_only_be_used_with_ ');
    end;

    [Test]
    procedure Mo_settableshare_l_2_11()
    begin
        Matrix('settableshare', 'l', 2, true, true, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settableshare_s_2_11()
    begin
        Matrix('settableshare', 's', 2, true, true, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settableshare_w_2_11()
    begin
        Matrix('settableshare', 'w', 2, true, true, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_settableshare_n_2_11()
    begin
        Matrix('settableshare', 'n', 2, true, true, ',tx,sx,tm,tatx', '=TTFF/TTFF:-| tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz| tm=TTFF/TTFF:-| tatx=TTFF/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settableshare_e_2_11()
    begin
        Matrix('settableshare', 'e', 2, true, true, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settableshare_f_2_11()
    begin
        Matrix('settableshare', 'f', 2, true, true, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settableshareerr_l_2_00()
    begin
        Matrix('settableshareerr', 'l', 2, false, false, 'ta', 'ta=ERRThe_COPY_function_can_only_be_used_with_ ');
    end;

    [Test]
    procedure Mo_settableshareerr_l_2_10()
    begin
        Matrix('settableshareerr', 'l', 2, true, false, 'ta', 'ta=ERRThe_COPY_function_can_only_be_used_with_ ');
    end;

    [Test]
    procedure Mo_settableshareerr_l_2_01()
    begin
        Matrix('settableshareerr', 'l', 2, false, true, 'ta', 'ta=ERRThe_COPY_function_can_only_be_used_with_ ');
    end;

    [Test]
    procedure Mo_settablevarrec_l_2_00()
    begin
        Matrix('settablevarrec', 'l', 2, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settablevarrec_s_2_00()
    begin
        Matrix('settablevarrec', 's', 2, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settablevarrec_w_2_00()
    begin
        Matrix('settablevarrec', 'w', 2, false, false, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_settablevarrec_n_2_00()
    begin
        Matrix('settablevarrec', 'n', 2, false, false, ',tx,sx,tm,tatx', '=TTFF/TTFF:-| tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz| tm=TTFF/TTFF:-| tatx=TTFF/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settablevarrec_e_2_00()
    begin
        Matrix('settablevarrec', 'e', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settablevarrec_f_2_00()
    begin
        Matrix('settablevarrec', 'f', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settablevarref_l_2_00()
    begin
        Matrix('settablevarref', 'l', 2, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settablevarref_s_2_00()
    begin
        Matrix('settablevarref', 's', 2, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settablevarref_w_2_00()
    begin
        Matrix('settablevarref', 'w', 2, false, false, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_settablevarref_n_2_00()
    begin
        Matrix('settablevarref', 'n', 2, false, false, ',tx,sx,tm,tatx', '=TTFF/TTFF:-|- tx=TTFF/FFFF:-|xyz sx=FFFF/TTFF:xyz|- tm=TTFF/TTFF:-|- tatx=TTFF/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settablevarref_e_2_00()
    begin
        Matrix('settablevarref', 'e', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settablevarref_f_2_00()
    begin
        Matrix('settablevarref', 'f', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_paramref_l_2_00()
    begin
        Matrix('paramref', 'l', 2, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_s_2_00()
    begin
        Matrix('paramref', 's', 2, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_w_2_00()
    begin
        Matrix('paramref', 'w', 2, false, false, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:W|W tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_n_2_00()
    begin
        Matrix('paramref', 'n', 2, false, false, ',tx,sx,tm,tatx', '=TTFF/TTFF:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_e_2_00()
    begin
        Matrix('paramref', 'e', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_f_2_00()
    begin
        Matrix('paramref', 'f', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_l_2_11()
    begin
        Matrix('paramref', 'l', 2, true, true, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_s_2_11()
    begin
        Matrix('paramref', 's', 2, true, true, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_w_2_11()
    begin
        Matrix('paramref', 'w', 2, true, true, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:W|W tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_paramref_n_2_11()
    begin
        Matrix('paramref', 'n', 2, true, true, ',tx,sx,tm,tatx', '=TTFF/TTFF:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_resultref_l_2_00()
    begin
        Matrix('resultref', 'l', 2, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_resultref_s_2_00()
    begin
        Matrix('resultref', 's', 2, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_resultref_w_2_00()
    begin
        Matrix('resultref', 'w', 2, false, false, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:W|W tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_resultref_n_2_00()
    begin
        Matrix('resultref', 'n', 2, false, false, ',tx,sx,tm,tatx', '=TTFF/TTFF:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_resultref_e_2_00()
    begin
        Matrix('resultref', 'e', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_resultref_f_2_00()
    begin
        Matrix('resultref', 'f', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_varref_l_2_00()
    begin
        Matrix('varref', 'l', 2, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_varref_s_2_00()
    begin
        Matrix('varref', 's', 2, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_varref_w_2_00()
    begin
        Matrix('varref', 'w', 2, false, false, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:W|W tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_varref_n_2_00()
    begin
        Matrix('varref', 'n', 2, false, false, ',tx,sx,tm,tatx', '=TTFF/TTFF:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_varref_e_2_00()
    begin
        Matrix('varref', 'e', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_varref_f_2_00()
    begin
        Matrix('varref', 'f', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventref_l_2_00()
    begin
        Matrix('eventref', 'l', 2, false, false, ',tx,sx,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventref_s_2_00()
    begin
        Matrix('eventref', 's', 2, false, false, ',tx,sx,tm,tatx', '=TTTF/TTTF:abc|abc tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTTF/TTTF:abc|abc tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventref_w_2_00()
    begin
        Matrix('eventref', 'w', 2, false, false, ',tx,sx,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:W|W tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventref_n_2_00()
    begin
        Matrix('eventref', 'n', 2, false, false, ',tx,sx,tm,tatx', '=TTFF/TTFF:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=TTFF/TTFF:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventref_e_2_00()
    begin
        Matrix('eventref', 'e', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventref_f_2_00()
    begin
        Matrix('eventref', 'f', 2, false, false, ',tx,sx,tm,tatx', '=FFFT/FFFT:-|- tx=FFFF/FFFF:xyz|xyz sx=FFFF/FFFF:xyz|xyz tm=FFFT/FFFT:-|- tatx=FFFF/FFFF:xyz|xyz ');
    end;

    [Test]
    procedure Mo_eventval_l_2_00()
    begin
        Matrix('eventval', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_eventval_s_2_00()
    begin
        Matrix('eventval', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_eventval_w_2_00()
    begin
        Matrix('eventval', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_eventval_n_2_00()
    begin
        Matrix('eventval', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_eventval_e_2_00()
    begin
        Matrix('eventval', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_eventval_f_2_00()
    begin
        Matrix('eventval', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_eventval_l_2_10()
    begin
        Matrix('eventval', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_eventval_s_2_10()
    begin
        Matrix('eventval', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_eventval_w_2_10()
    begin
        Matrix('eventval', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_eventval_n_2_10()
    begin
        Matrix('eventval', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_eventtemp_l_2_01()
    begin
        Matrix('eventtemp', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_s_2_01()
    begin
        Matrix('eventtemp', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_w_2_01()
    begin
        Matrix('eventtemp', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_n_2_01()
    begin
        Matrix('eventtemp', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_e_2_01()
    begin
        Matrix('eventtemp', 'e', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_f_2_01()
    begin
        Matrix('eventtemp', 'f', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_l_2_11()
    begin
        Matrix('eventtemp', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_s_2_11()
    begin
        Matrix('eventtemp', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_w_2_11()
    begin
        Matrix('eventtemp', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_n_2_11()
    begin
        Matrix('eventtemp', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_e_2_11()
    begin
        Matrix('eventtemp', 'e', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtemp_f_2_11()
    begin
        Matrix('eventtemp', 'f', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_eventtwo_l_2_00()
    begin
        Matrix('eventtwo', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc sx=FFFF/FFFF:xyz|xyz tw=FFTF/FFTF:abc|abc sw=FFFF/FFFF:Qbc|Qbc tz=FFTF/FFTF:abc|abc tm=FFTF/FFTF:abc|abc tatx=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Mo_eventtwo_s_2_00()
    begin
        Matrix('eventtwo', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/TTTF:abc|abc sx=FFFF/FFFF:xyz|xyz tw=TTTF/TTTF:abc|abc sw=FFFF/FFFF:Qbc|Qbc tz=TTTF/TTTF:abc|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/TTTF:abc|abc ');
    end;

    [Test]
    procedure Mo_eventtwo_w_2_00()
    begin
        Matrix('eventtwo', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|xyz tw=FFFF/FFFF:W|W sw=FFFF/FFFF:Q|Q tz=FFFF/FFFF:W|W tm=FFFF/FFFF:W|W tatx=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Mo_eventtwo_n_2_00()
    begin
        Matrix('eventtwo', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/TTFF:| sx=FFFF/FFFF:xyz|xyz tw=TTFF/TTFF:| sw=FFFF/FFFF:Q|Q tz=TTFF/TTFF:| tm=TTFF/TTFF:| tatx=TTFF/TTFF:| ');
    end;

    [Test]
    procedure Mo_eventtwo_e_2_00()
    begin
        Matrix('eventtwo', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- sx=FFFF/FFFF:xyz|xyz tw=FFFT/FFFT:-|- sw=FFFF/FFFF:Q|Q tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Mo_eventtwo_f_2_00()
    begin
        Matrix('eventtwo', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFT:-|- sx=FFFF/FFFF:xyz|xyz tw=FFFT/FFFT:-|- sw=FFFF/FFFF:Q|Q tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFT:-|- ');
    end;

    [Test]
    procedure Mo_eventtwo_l_2_10()
    begin
        Matrix('eventtwo', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFTF:abc|abc sx=FFFF/FFFF:xyz|xyz tw=FFTF/FFTF:abc|abc sw=FFFF/FFFF:Qbc|Qbc tz=FFTF/FFTF:abc|abc tm=FFTF/FFTF:abc|abc tatx=FFTF/FFTF:abc|abc ');
    end;

    [Test]
    procedure Mo_eventtwo_s_2_10()
    begin
        Matrix('eventtwo', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/TTTF:abc|abc sx=FFFF/FFFF:xyz|xyz tw=TTTF/TTTF:abc|abc sw=FFFF/FFFF:Qbc|Qbc tz=TTTF/TTTF:abc|abc tm=TTTF/TTTF:abc|abc tatx=TTTF/TTTF:abc|abc ');
    end;

    [Test]
    procedure Mo_eventtwo_w_2_10()
    begin
        Matrix('eventtwo', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|W sx=FFFF/FFFF:xyz|xyz tw=FFFF/FFFF:W|W sw=FFFF/FFFF:Q|Q tz=FFFF/FFFF:W|W tm=FFFF/FFFF:W|W tatx=FFFF/FFFF:W|W ');
    end;

    [Test]
    procedure Mo_eventtwo_n_2_10()
    begin
        Matrix('eventtwo', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/TTFF:| sx=FFFF/FFFF:xyz|xyz tw=TTFF/TTFF:| sw=FFFF/FFFF:Q|Q tz=TTFF/TTFF:| tm=TTFF/TTFF:| tatx=TTFF/TTFF:| ');
    end;

    [Test]
    procedure Mo_tableevent_l_2_00()
    begin
        Matrix('tableevent', 'l', 2, false, false, ',tw,tz,tc', '=TTTF:abc|TTTF:abc tw=TTTF:abc|FFFF:Qbc tz=TTTF:abc|FFFT:- tc=TTTF:abc|FFTF:abc ');
    end;

    [Test]
    procedure Mo_tableevent_s_2_00()
    begin
        Matrix('tableevent', 's', 2, false, false, ',tw,tz,tc', '=TTTF:abc|TTTF:abc tw=TTTF:abc|FFFF:Qbc tz=TTTF:abc|FFFT:- tc=TTTF:abc|FFTF:abc ');
    end;

    [Test]
    procedure Mo_tableevent_w_2_00()
    begin
        Matrix('tableevent', 'w', 2, false, false, ',tw,tz,tc', '=TTFF:W|TTFF:W tw=TTFF:W|FFFF:Q tz=TTFF:W|FFFT:- tc=TTFF:W|FFFF:W ');
    end;

    [Test]
    procedure Mo_tableevent_n_2_00()
    begin
        Matrix('tableevent', 'n', 2, false, false, ',tw,tz,tc', '=TTFF:|TTFF: tw=TTFF:|FFFF:Q tz=TTFF:|FFFT:- tc=TTFF:|FFTF:abc ');
    end;

    [Test]
    procedure Mo_tableevent_e_2_00()
    begin
        Matrix('tableevent', 'e', 2, false, false, ',tw,tz,tc', '=FFFT:-|FFFT:- tw=FFFT:-|FFFF:Q tz=FFFT:-|FFFT:- tc=FFFT:-|FFFT:- ');
    end;

    [Test]
    procedure Mo_tableevent_f_2_00()
    begin
        Matrix('tableevent', 'f', 2, false, false, ',tw,tz,tc', '=FFFT:-|FFFT:- tw=FFFT:-|FFFF:Q tz=FFFT:-|FFFT:- tc=FFFT:-|FFFT:- ');
    end;

    [Test]
    procedure Mo_tableevent_l_2_11()
    begin
        Matrix('tableevent', 'l', 2, true, true, ',tw,tz,tc', '=TTTF:abc|TTTF:abc tw=TTTF:abc|FFFF:Qbc tz=TTTF:abc|FFFT:- tc=TTTF:abc|FFTF:abc ');
    end;

    [Test]
    procedure Mo_tableevent_s_2_11()
    begin
        Matrix('tableevent', 's', 2, true, true, ',tw,tz,tc', '=TTTF:abc|TTTF:abc tw=TTTF:abc|FFFF:Qbc tz=TTTF:abc|FFFT:- tc=TTTF:abc|FFTF:abc ');
    end;

    [Test]
    procedure Mo_tableevent_w_2_11()
    begin
        Matrix('tableevent', 'w', 2, true, true, ',tw,tz,tc', '=TTFF:W|TTFF:W tw=TTFF:W|FFFF:Q tz=TTFF:W|FFFT:- tc=TTFF:W|FFTF:abc ');
    end;

    [Test]
    procedure Mo_tableevent_n_2_11()
    begin
        Matrix('tableevent', 'n', 2, true, true, ',tw,tz,tc', '=TTFF:|TTFF: tw=TTFF:|FFFF:Q tz=TTFF:|FFFT:- tc=TTFF:|FFTF:abc ');
    end;

    [Test]
    procedure Mo_paramtemp_l_2_01()
    begin
        Matrix('paramtemp', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_s_2_01()
    begin
        Matrix('paramtemp', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_w_2_01()
    begin
        Matrix('paramtemp', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_n_2_01()
    begin
        Matrix('paramtemp', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_e_2_01()
    begin
        Matrix('paramtemp', 'e', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_f_2_01()
    begin
        Matrix('paramtemp', 'f', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_l_2_11()
    begin
        Matrix('paramtemp', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_s_2_11()
    begin
        Matrix('paramtemp', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_w_2_11()
    begin
        Matrix('paramtemp', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_n_2_11()
    begin
        Matrix('paramtemp', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_e_2_11()
    begin
        Matrix('paramtemp', 'e', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_paramtemp_f_2_11()
    begin
        Matrix('paramtemp', 'f', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_pageparam_l_2_00()
    begin
        Matrix('pageparam', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_s_2_00()
    begin
        Matrix('pageparam', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_w_2_00()
    begin
        Matrix('pageparam', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_n_2_00()
    begin
        Matrix('pageparam', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_e_2_00()
    begin
        Matrix('pageparam', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_f_2_00()
    begin
        Matrix('pageparam', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_l_2_10()
    begin
        Matrix('pageparam', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_s_2_10()
    begin
        Matrix('pageparam', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_w_2_10()
    begin
        Matrix('pageparam', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_pageparam_n_2_10()
    begin
        Matrix('pageparam', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_arrparam_l_2_00()
    begin
        Matrix('arrparam', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_arrparam_s_2_00()
    begin
        Matrix('arrparam', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_arrparam_w_2_00()
    begin
        Matrix('arrparam', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_arrparam_n_2_00()
    begin
        Matrix('arrparam', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_arrparam_e_2_00()
    begin
        Matrix('arrparam', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_arrparam_f_2_00()
    begin
        Matrix('arrparam', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_arrassign_l_2_00()
    begin
        Matrix('arrassign', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_arrassign_s_2_00()
    begin
        Matrix('arrassign', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_arrassign_w_2_00()
    begin
        Matrix('arrassign', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_arrassign_n_2_00()
    begin
        Matrix('arrassign', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_arrassign_e_2_00()
    begin
        Matrix('arrassign', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_arrassign_f_2_00()
    begin
        Matrix('arrassign', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_l_2_00()
    begin
        Matrix('pagerun', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_s_2_00()
    begin
        Matrix('pagerun', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_w_2_00()
    begin
        Matrix('pagerun', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_n_2_00()
    begin
        Matrix('pagerun', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_e_2_00()
    begin
        Matrix('pagerun', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_f_2_00()
    begin
        Matrix('pagerun', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_l_2_10()
    begin
        Matrix('pagerun', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_s_2_10()
    begin
        Matrix('pagerun', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_w_2_10()
    begin
        Matrix('pagerun', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_pagerun_n_2_10()
    begin
        Matrix('pagerun', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_l_2_01()
    begin
        Matrix('pagerun', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_s_2_01()
    begin
        Matrix('pagerun', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_w_2_01()
    begin
        Matrix('pagerun', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_n_2_01()
    begin
        Matrix('pagerun', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_l_2_11()
    begin
        Matrix('pagerun', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_s_2_11()
    begin
        Matrix('pagerun', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_w_2_11()
    begin
        Matrix('pagerun', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempCard')]
    procedure Mo_pagerun_n_2_11()
    begin
        Matrix('pagerun', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_l_2_00()
    begin
        Matrix('pagemodal', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc>FFTF:abc tx=FFTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/FFTF:xyz|abc>FFTF:abc tw=FFTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/FFTF:Qbc|abc>FFTF:abc tz=FFTF/FFFT:abc|->FFFT:- tm=FFTF/TTTF:abc|abc>TTTF:abc tatx=FFTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_s_2_00()
    begin
        Matrix('pagemodal', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc>TTTF:abc tx=TTTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/TTTF:xyz|abc>TTTF:abc tw=TTTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/TTTF:Qbc|abc>TTTF:abc tz=TTTF/FFFT:abc|->FFFT:- tm=TTTF/TTTF:abc|abc>TTTF:abc tatx=TTTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_w_2_00()
    begin
        Matrix('pagemodal', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W>FFFF:W tx=FFFF/FFFF:W|xyz>FFFF:xyz sx=FFFF/FFFF:xyz|W>FFFF:W tw=FFFF/FFFF:W|Q>FFFF:Q sw=FFFF/FFFF:Q|W>FFFF:W tz=FFFF/FFFT:W|->FFFT:- tm=FFFF/TTFF:W|W>TTFF:W tatx=FFFF/FFFF:W|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_n_2_00()
    begin
        Matrix('pagemodal', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:|>TTFF: tx=TTFF/FFFF:|xyz>FFFF:xyz sx=FFFF/TTFF:xyz|>TTFF: tw=TTFF/FFFF:|Q>FFFF:Q sw=FFFF/TTFF:Q|>TTFF: tz=TTFF/FFFT:|->FFFT:- tm=TTFF/TTFF:|>TTFF: tatx=TTFF/FFFF:|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_e_2_00()
    begin
        Matrix('pagemodal', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|->FFFT:- tx=FFFT/FFFF:-|xyz>FFFF:xyz sx=FFFF/FFFT:xyz|->FFFT:- tw=FFFT/FFFF:-|Q>FFFF:Q sw=FFFF/FFFT:Q|->FFFT:- tz=FFFT/FFFT:-|->FFFT:- tm=FFFT/FFFT:-|->FFFT:- tatx=FFFT/FFFF:-|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_f_2_00()
    begin
        Matrix('pagemodal', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|->FFFT:- tx=FFFT/FFFF:-|xyz>FFFF:xyz sx=FFFF/FFFT:xyz|->FFFT:- tw=FFFT/FFFF:-|Q>FFFF:Q sw=FFFF/FFFT:Q|->FFFT:- tz=FFFT/FFFT:-|->FFFT:- tm=FFFT/FFFT:-|->FFFT:- tatx=FFFT/FFFF:-|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_l_2_10()
    begin
        Matrix('pagemodal', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc>FFTF:abc tx=FFTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/FFTF:xyz|abc>FFTF:abc tw=FFTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/FFTF:Qbc|abc>FFTF:abc tz=FFTF/FFFT:abc|->FFFT:- tm=FFTF/TTTF:abc|abc>TTTF:abc tatx=FFTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_s_2_10()
    begin
        Matrix('pagemodal', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc>TTTF:abc tx=TTTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/TTTF:xyz|abc>TTTF:abc tw=TTTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/TTTF:Qbc|abc>TTTF:abc tz=TTTF/FFFT:abc|->FFFT:- tm=TTTF/TTTF:abc|abc>TTTF:abc tatx=TTTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_w_2_10()
    begin
        Matrix('pagemodal', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W>FFFF:W tx=FFFF/FFFF:W|xyz>FFFF:xyz sx=FFFF/FFFF:xyz|W>FFFF:W tw=FFFF/FFFF:W|Q>FFFF:Q sw=FFFF/FFFF:Q|W>FFFF:W tz=FFFF/FFFT:W|->FFFT:- tm=FFFF/TTFF:W|W>TTFF:W tatx=FFFF/FFFF:W|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagemodal_n_2_10()
    begin
        Matrix('pagemodal', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:|>TTFF: tx=TTFF/FFFF:|xyz>FFFF:xyz sx=FFFF/TTFF:xyz|>TTFF: tw=TTFF/FFFF:|Q>FFFF:Q sw=FFFF/TTFF:Q|>TTFF: tz=TTFF/FFFT:|->FFFT:- tm=TTFF/TTFF:|>TTFF: tatx=TTFF/FFFF:|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_l_2_01()
    begin
        Matrix('pagemodal', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc>FFTF:abc tx=FFTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/FFTF:xyz|abc>FFTF:abc tw=FFTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/FFTF:Qbc|abc>FFTF:abc tz=FFTF/FFFT:abc|->FFFT:- tm=FFTF/TTTF:abc|abc>TTTF:abc tatx=FFTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_s_2_01()
    begin
        Matrix('pagemodal', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc>TTTF:abc tx=TTTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/TTTF:xyz|abc>TTTF:abc tw=TTTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/TTTF:Qbc|abc>TTTF:abc tz=TTTF/FFFT:abc|->FFFT:- tm=TTTF/TTTF:abc|abc>TTTF:abc tatx=TTTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_w_2_01()
    begin
        Matrix('pagemodal', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W>FFFF:W tx=FFFF/FFFF:W|xyz>FFFF:xyz sx=FFFF/FFFF:xyz|W>FFFF:W tw=FFFF/FFFF:W|Q>FFFF:Q sw=FFFF/FFFF:Q|W>FFFF:W tz=FFFF/FFFT:W|->FFFT:- tm=FFFF/TTFF:W|W>TTFF:W tatx=FFFF/FFFF:W|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_n_2_01()
    begin
        Matrix('pagemodal', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:|>TTFF: tx=TTFF/FFFF:|xyz>FFFF:xyz sx=FFFF/TTFF:xyz|>TTFF: tw=TTFF/FFFF:|Q>FFFF:Q sw=FFFF/TTFF:Q|>TTFF: tz=TTFF/FFFT:|->FFFT:- tm=TTFF/TTFF:|>TTFF: tatx=TTFF/FFFF:|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_l_2_11()
    begin
        Matrix('pagemodal', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc>FFTF:abc tx=FFTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/FFTF:xyz|abc>FFTF:abc tw=FFTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/FFTF:Qbc|abc>FFTF:abc tz=FFTF/FFFT:abc|->FFFT:- tm=FFTF/TTTF:abc|abc>TTTF:abc tatx=FFTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_s_2_11()
    begin
        Matrix('pagemodal', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc>TTTF:abc tx=TTTF/FFFF:abc|xyz>FFFF:xyz sx=FFFF/TTTF:xyz|abc>TTTF:abc tw=TTTF/FFFF:abc|Qbc>FFFF:Qbc sw=FFFF/TTTF:Qbc|abc>TTTF:abc tz=TTTF/FFFT:abc|->FFFT:- tm=TTTF/TTTF:abc|abc>TTTF:abc tatx=TTTF/FFFF:abc|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_w_2_11()
    begin
        Matrix('pagemodal', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W>FFFF:W tx=FFFF/FFFF:W|xyz>FFFF:xyz sx=FFFF/FFFF:xyz|W>FFFF:W tw=FFFF/FFFF:W|Q>FFFF:Q sw=FFFF/FFFF:Q|W>FFFF:W tz=FFFF/FFFT:W|->FFFT:- tm=FFFF/TTFF:W|W>TTFF:W tatx=FFFF/FFFF:W|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateTempModal')]
    procedure Mo_pagemodal_n_2_11()
    begin
        Matrix('pagemodal', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:|>TTFF: tx=TTFF/FFFF:|xyz>FFFF:xyz sx=FFFF/TTFF:xyz|>TTFF: tw=TTFF/FFFF:|Q>FFFF:Q sw=FFFF/TTFF:Q|>TTFF: tz=TTFF/FFFT:|->FFFT:- tm=TTFF/TTFF:|>TTFF: tatx=TTFF/FFFF:|xyz>FFFF:xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_l_2_00()
    begin
        Matrix('pagevarget', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_s_2_00()
    begin
        Matrix('pagevarget', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_w_2_00()
    begin
        Matrix('pagevarget', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_n_2_00()
    begin
        Matrix('pagevarget', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_e_2_00()
    begin
        Matrix('pagevarget', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_f_2_00()
    begin
        Matrix('pagevarget', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_l_2_10()
    begin
        Matrix('pagevarget', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_s_2_10()
    begin
        Matrix('pagevarget', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_w_2_10()
    begin
        Matrix('pagevarget', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_n_2_10()
    begin
        Matrix('pagevarget', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_l_2_01()
    begin
        Matrix('pagevarget', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_s_2_01()
    begin
        Matrix('pagevarget', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_w_2_01()
    begin
        Matrix('pagevarget', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_n_2_01()
    begin
        Matrix('pagevarget', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_l_2_11()
    begin
        Matrix('pagevarget', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_s_2_11()
    begin
        Matrix('pagevarget', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_w_2_11()
    begin
        Matrix('pagevarget', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateModal')]
    procedure Mo_pagevarget_n_2_11()
    begin
        Matrix('pagevarget', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_l_2_00()
    begin
        Matrix('typedget', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_s_2_00()
    begin
        Matrix('typedget', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_w_2_00()
    begin
        Matrix('typedget', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_n_2_00()
    begin
        Matrix('typedget', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_e_2_00()
    begin
        Matrix('typedget', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_f_2_00()
    begin
        Matrix('typedget', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_l_2_10()
    begin
        Matrix('typedget', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_s_2_10()
    begin
        Matrix('typedget', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_w_2_10()
    begin
        Matrix('typedget', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_n_2_10()
    begin
        Matrix('typedget', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_l_2_01()
    begin
        Matrix('typedget', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_s_2_01()
    begin
        Matrix('typedget', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_w_2_01()
    begin
        Matrix('typedget', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_n_2_01()
    begin
        Matrix('typedget', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_l_2_11()
    begin
        Matrix('typedget', 'l', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_s_2_11()
    begin
        Matrix('typedget', 's', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_w_2_11()
    begin
        Matrix('typedget', 'w', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('StateCard')]
    procedure Mo_typedget_n_2_11()
    begin
        Matrix('typedget', 'n', 2, true, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    procedure Mo_settableview_l_2_00()
    begin
        Matrix('settableview', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settableview_s_2_00()
    begin
        Matrix('settableview', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settableview_w_2_00()
    begin
        Matrix('settableview', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_settableview_n_2_00()
    begin
        Matrix('settableview', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    procedure Mo_settableview_e_2_00()
    begin
        Matrix('settableview', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settableview_f_2_00()
    begin
        Matrix('settableview', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    procedure Mo_settableview_l_2_10()
    begin
        Matrix('settableview', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settableview_s_2_10()
    begin
        Matrix('settableview', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    procedure Mo_settableview_w_2_10()
    begin
        Matrix('settableview', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    procedure Mo_settableview_n_2_10()
    begin
        Matrix('settableview', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_l_2_00()
    begin
        Matrix('partget', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_s_2_00()
    begin
        Matrix('partget', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_w_2_00()
    begin
        Matrix('partget', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_n_2_00()
    begin
        Matrix('partget', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_e_2_00()
    begin
        Matrix('partget', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_f_2_00()
    begin
        Matrix('partget', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_l_2_01()
    begin
        Matrix('partget', 'l', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_s_2_01()
    begin
        Matrix('partget', 's', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_w_2_01()
    begin
        Matrix('partget', 'w', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partget_n_2_01()
    begin
        Matrix('partget', 'n', 2, false, true, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=ERRThe_LT_Y49_Blob_State_Row_does_not_exist tatx=ERRThe_LT_Y49_Blob_State_Row_does_not_exist ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_l_2_00()
    begin
        Matrix('partset', 'l', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_s_2_00()
    begin
        Matrix('partset', 's', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_w_2_00()
    begin
        Matrix('partset', 'w', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_n_2_00()
    begin
        Matrix('partset', 'n', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_e_2_00()
    begin
        Matrix('partset', 'e', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_f_2_00()
    begin
        Matrix('partset', 'f', 2, false, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFT/FFFT:-|- tx=FFFT/FFFF:-|xyz sx=FFFF/FFFT:xyz|- tw=FFFT/FFFF:-|Q sw=FFFF/FFFT:Q|- tz=FFFT/FFFT:-|- tm=FFFT/FFFT:-|- tatx=FFFT/FFFF:-|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_l_2_10()
    begin
        Matrix('partset', 'l', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFTF/FFTF:abc|abc tx=FFTF/FFFF:abc|xyz sx=FFFF/FFTF:xyz|abc tw=FFTF/FFFF:abc|Qbc sw=FFFF/FFTF:Qbc|abc tz=FFTF/FFFT:abc|- tm=FFTF/TTTF:abc|abc tatx=FFTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_s_2_10()
    begin
        Matrix('partset', 's', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTTF/TTTF:abc|abc tx=TTTF/FFFF:abc|xyz sx=FFFF/TTTF:xyz|abc tw=TTTF/FFFF:abc|Qbc sw=FFFF/TTTF:Qbc|abc tz=TTTF/FFFT:abc|- tm=TTTF/TTTF:abc|abc tatx=TTTF/FFFF:abc|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_w_2_10()
    begin
        Matrix('partset', 'w', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=FFFF/FFFF:W|W tx=FFFF/FFFF:W|xyz sx=FFFF/FFFF:xyz|W tw=FFFF/FFFF:W|Q sw=FFFF/FFFF:Q|W tz=FFFF/FFFT:W|- tm=FFFF/TTFF:W|W tatx=FFFF/FFFF:W|xyz ');
    end;

    [Test]
    [HandlerFunctions('HostCard')]
    procedure Mo_partset_n_2_10()
    begin
        Matrix('partset', 'n', 2, true, false, ',tx,sx,tw,sw,tz,tm,tatx', '=TTFF/TTFF:| tx=TTFF/FFFF:|xyz sx=FFFF/TTFF:xyz| tw=TTFF/FFFF:|Q sw=FFFF/TTFF:Q| tz=TTFF/FFFT:|- tm=TTFF/TTFF:| tatx=TTFF/FFFF:|xyz ');
    end;

}
