codeunit 85615 "FFC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "FFC Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Line: Record "FFC Line";
    begin
        Line.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure Set_WT____(var P: TestPage "FFC H WT----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT____(var P: TestPage "FFC H WT----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT____(var P: TestPage "FFC H WT----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT____(P, 'G' + Format(Start), false));
                    Ok := Set_WT____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT____(var P: TestPage "FFC H WT----")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT----";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT----");
                end;
        end;
        Scn_WT____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT____(var P: TestPage "FFC H WT----")
    begin
        Scn_WT____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT____()
    begin
        Page.RunModal(Page::"FFC H WT----");
    end;

    local procedure RunM_WT____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTf___(var P: TestPage "FFC H WTf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTf___(var P: TestPage "FFC H WTf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTf___(var P: TestPage "FFC H WTf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTf___(P, 'G' + Format(Start), false));
                    Ok := Set_WTf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTf___(var P: TestPage "FFC H WTf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTf---";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTf---");
                end;
        end;
        Scn_WTf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTf___(var P: TestPage "FFC H WTf---")
    begin
        Scn_WTf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTf___()
    begin
        Page.RunModal(Page::"FFC H WTf---");
    end;

    local procedure RunM_WTf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfnac(var P: TestPage "FFC H WTfnac"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfnac(var P: TestPage "FFC H WTfnac"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfnac(var P: TestPage "FFC H WTfnac"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfnac(P, 'G' + Format(Start), false));
                    Ok := Set_WTfnac(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfnac(var P: TestPage "FFC H WTfnac")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfnac(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfnac";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfnac(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfnac"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfnac");
                end;
        end;
        Scn_WTfnac(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfnac(var P: TestPage "FFC H WTfnac")
    begin
        Scn_WTfnac(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfnac()
    begin
        Page.RunModal(Page::"FFC H WTfnac");
    end;

    local procedure RunM_WTfnac(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfnac();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WD____(var P: TestPage "FFC H WD----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WD____(var P: TestPage "FFC H WD----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WD____(var P: TestPage "FFC H WD----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WD____(P, 'G' + Format(Start), false));
                    Ok := Set_WD____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WD____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WD____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WD____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WD____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WD____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WD____(var P: TestPage "FFC H WD----")
    begin
        P.OpenNew();
    end;

    local procedure Run_WD____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WD----";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WD____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WD----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WD----");
                end;
        end;
        Scn_WD____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WD____(var P: TestPage "FFC H WD----")
    begin
        Scn_WD____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WD____()
    begin
        Page.RunModal(Page::"FFC H WD----");
    end;

    local procedure RunM_WD____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WD____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDf___(var P: TestPage "FFC H WDf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDf___(var P: TestPage "FFC H WDf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDf___(var P: TestPage "FFC H WDf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDf___(P, 'G' + Format(Start), false));
                    Ok := Set_WDf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDf___(var P: TestPage "FFC H WDf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDf---";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDf---");
                end;
        end;
        Scn_WDf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDf___(var P: TestPage "FFC H WDf---")
    begin
        Scn_WDf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDf___()
    begin
        Page.RunModal(Page::"FFC H WDf---");
    end;

    local procedure RunM_WDf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfnac(var P: TestPage "FFC H WDfnac"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfnac(var P: TestPage "FFC H WDfnac"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfnac(var P: TestPage "FFC H WDfnac"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfnac(P, 'G' + Format(Start), false));
                    Ok := Set_WDfnac(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfnac(var P: TestPage "FFC H WDfnac")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfnac(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfnac";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfnac(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfnac"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfnac");
                end;
        end;
        Scn_WDfnac(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfnac(var P: TestPage "FFC H WDfnac")
    begin
        Scn_WDfnac(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfnac()
    begin
        Page.RunModal(Page::"FFC H WDfnac");
    end;

    local procedure RunM_WDfnac(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfnac();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LT____(var P: TestPage "FFC H LT----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LT____(var P: TestPage "FFC H LT----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LT____(var P: TestPage "FFC H LT----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LT____(P, 'G' + Format(Start), false));
                    Ok := Set_LT____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LT____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LT____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LT____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LT____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LT____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LT____(var P: TestPage "FFC H LT----")
    begin
        P.OpenNew();
    end;

    local procedure Run_LT____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LT----";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LT____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LT----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LT----");
                end;
        end;
        Scn_LT____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LT____(var P: TestPage "FFC H LT----")
    begin
        Scn_LT____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LT____()
    begin
        Page.RunModal(Page::"FFC H LT----");
    end;

    local procedure RunM_LT____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LT____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LTf___(var P: TestPage "FFC H LTf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LTf___(var P: TestPage "FFC H LTf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LTf___(var P: TestPage "FFC H LTf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LTf___(P, 'G' + Format(Start), false));
                    Ok := Set_LTf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LTf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LTf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LTf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LTf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LTf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LTf___(var P: TestPage "FFC H LTf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_LTf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LTf---";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LTf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LTf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LTf---");
                end;
        end;
        Scn_LTf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LTf___(var P: TestPage "FFC H LTf---")
    begin
        Scn_LTf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LTf___()
    begin
        Page.RunModal(Page::"FFC H LTf---");
    end;

    local procedure RunM_LTf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LTf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LD____(var P: TestPage "FFC H LD----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LD____(var P: TestPage "FFC H LD----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LD____(var P: TestPage "FFC H LD----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LD____(P, 'G' + Format(Start), false));
                    Ok := Set_LD____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LD____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LD____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LD____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LD____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LD____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LD____(var P: TestPage "FFC H LD----")
    begin
        P.OpenNew();
    end;

    local procedure Run_LD____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LD----";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LD____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LD----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LD----");
                end;
        end;
        Scn_LD____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LD____(var P: TestPage "FFC H LD----")
    begin
        Scn_LD____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LD____()
    begin
        Page.RunModal(Page::"FFC H LD----");
    end;

    local procedure RunM_LD____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LD____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LDf___(var P: TestPage "FFC H LDf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LDf___(var P: TestPage "FFC H LDf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LDf___(var P: TestPage "FFC H LDf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LDf___(P, 'G' + Format(Start), false));
                    Ok := Set_LDf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LDf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LDf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LDf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LDf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LDf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LDf___(var P: TestPage "FFC H LDf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_LDf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LDf---";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LDf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LDf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LDf---");
                end;
        end;
        Scn_LDf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LDf___(var P: TestPage "FFC H LDf---")
    begin
        Scn_LDf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LDf___()
    begin
        Page.RunModal(Page::"FFC H LDf---");
    end;

    local procedure RunM_LDf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LDf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfn__(var P: TestPage "FFC H WTfn--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfn__(var P: TestPage "FFC H WTfn--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfn__(var P: TestPage "FFC H WTfn--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfn__(P, 'G' + Format(Start), false));
                    Ok := Set_WTfn__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfn__(var P: TestPage "FFC H WTfn--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfn__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfn--";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfn__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfn--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfn--");
                end;
        end;
        Scn_WTfn__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfn__(var P: TestPage "FFC H WTfn--")
    begin
        Scn_WTfn__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfn__()
    begin
        Page.RunModal(Page::"FFC H WTfn--");
    end;

    local procedure RunM_WTfn__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfn__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfna_(var P: TestPage "FFC H WTfna-"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfna_(var P: TestPage "FFC H WTfna-"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfna_(var P: TestPage "FFC H WTfna-"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfna_(P, 'G' + Format(Start), false));
                    Ok := Set_WTfna_(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfna_(var P: TestPage "FFC H WTfna-")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfna_(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfna-";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfna_(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfna-"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfna-");
                end;
        end;
        Scn_WTfna_(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfna_(var P: TestPage "FFC H WTfna-")
    begin
        Scn_WTfna_(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfna_()
    begin
        Page.RunModal(Page::"FFC H WTfna-");
    end;

    local procedure RunM_WTfna_(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfna_();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfn_c(var P: TestPage "FFC H WTfn-c"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfn_c(var P: TestPage "FFC H WTfn-c"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfn_c(var P: TestPage "FFC H WTfn-c"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfn_c(P, 'G' + Format(Start), false));
                    Ok := Set_WTfn_c(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfn_c(var P: TestPage "FFC H WTfn-c")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfn_c(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfn-c";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfn_c(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfn-c"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfn-c");
                end;
        end;
        Scn_WTfn_c(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfn_c(var P: TestPage "FFC H WTfn-c")
    begin
        Scn_WTfn_c(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfn_c()
    begin
        Page.RunModal(Page::"FFC H WTfn-c");
    end;

    local procedure RunM_WTfn_c(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfn_c();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfn__(var P: TestPage "FFC H WDfn--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfn__(var P: TestPage "FFC H WDfn--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfn__(var P: TestPage "FFC H WDfn--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfn__(P, 'G' + Format(Start), false));
                    Ok := Set_WDfn__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfn__(var P: TestPage "FFC H WDfn--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfn__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfn--";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfn__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfn--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfn--");
                end;
        end;
        Scn_WDfn__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfn__(var P: TestPage "FFC H WDfn--")
    begin
        Scn_WDfn__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfn__()
    begin
        Page.RunModal(Page::"FFC H WDfn--");
    end;

    local procedure RunM_WDfn__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfn__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfna_(var P: TestPage "FFC H WDfna-"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfna_(var P: TestPage "FFC H WDfna-"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfna_(var P: TestPage "FFC H WDfna-"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfna_(P, 'G' + Format(Start), false));
                    Ok := Set_WDfna_(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfna_(var P: TestPage "FFC H WDfna-")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfna_(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfna-";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfna_(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfna-"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfna-");
                end;
        end;
        Scn_WDfna_(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfna_(var P: TestPage "FFC H WDfna-")
    begin
        Scn_WDfna_(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfna_()
    begin
        Page.RunModal(Page::"FFC H WDfna-");
    end;

    local procedure RunM_WDfna_(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfna_();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfn_c(var P: TestPage "FFC H WDfn-c"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfn_c(var P: TestPage "FFC H WDfn-c"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfn_c(var P: TestPage "FFC H WDfn-c"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfn_c(P, 'G' + Format(Start), false));
                    Ok := Set_WDfn_c(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfn_c(var P: TestPage "FFC H WDfn-c")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfn_c(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfn-c";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfn_c(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfn-c"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfn-c");
                end;
        end;
        Scn_WDfn_c(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfn_c(var P: TestPage "FFC H WDfn-c")
    begin
        Scn_WDfn_c(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfn_c()
    begin
        Page.RunModal(Page::"FFC H WDfn-c");
    end;

    local procedure RunM_WDfn_c(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfn_c();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WD_n__(var P: TestPage "FFC H WD-n--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WD_n__(var P: TestPage "FFC H WD-n--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WD_n__(var P: TestPage "FFC H WD-n--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WD_n__(P, 'G' + Format(Start), false));
                    Ok := Set_WD_n__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WD_n__(var P: TestPage "FFC H WD-n--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WD_n__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WD-n--";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WD_n__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WD-n--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WD-n--");
                end;
        end;
        Scn_WD_n__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WD_n__(var P: TestPage "FFC H WD-n--")
    begin
        Scn_WD_n__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WD_n__()
    begin
        Page.RunModal(Page::"FFC H WD-n--");
    end;

    local procedure RunM_WD_n__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WD_n__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WT_n__(var P: TestPage "FFC H WT-n--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT_n__(var P: TestPage "FFC H WT-n--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT_n__(var P: TestPage "FFC H WT-n--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT_n__(P, 'G' + Format(Start), false));
                    Ok := Set_WT_n__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT_n__(var P: TestPage "FFC H WT-n--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT_n__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT-n--";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT_n__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT-n--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT-n--");
                end;
        end;
        Scn_WT_n__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT_n__(var P: TestPage "FFC H WT-n--")
    begin
        Scn_WT_n__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT_n__()
    begin
        Page.RunModal(Page::"FFC H WT-n--");
    end;

    local procedure RunM_WT_n__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT_n__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfnacu(var P: TestPage "FFC H WTfnacu"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfnacu(var P: TestPage "FFC H WTfnacu"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfnacu(var P: TestPage "FFC H WTfnacu"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfnacu(P, 'G' + Format(Start), false));
                    Ok := Set_WTfnacu(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfnacu(var P: TestPage "FFC H WTfnacu")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfnacu(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfnacu";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfnacu(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfnacu"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfnacu");
                end;
        end;
        Scn_WTfnacu(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfnacu(var P: TestPage "FFC H WTfnacu")
    begin
        Scn_WTfnacu(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfnacu()
    begin
        Page.RunModal(Page::"FFC H WTfnacu");
    end;

    local procedure RunM_WTfnacu(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfnacu();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WT__acu(var P: TestPage "FFC H WT--acu"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT__acu(var P: TestPage "FFC H WT--acu"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT__acu(var P: TestPage "FFC H WT--acu"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT__acu(P, 'G' + Format(Start), false));
                    Ok := Set_WT__acu(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT__acu(var P: TestPage "FFC H WT--acu")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT__acu(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT--acu";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT__acu(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT--acu"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT--acu");
                end;
        end;
        Scn_WT__acu(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT__acu(var P: TestPage "FFC H WT--acu")
    begin
        Scn_WT__acu(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT__acu()
    begin
        Page.RunModal(Page::"FFC H WT--acu");
    end;

    local procedure RunM_WT__acu(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT__acu();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WT___cu(var P: TestPage "FFC H WT---cu"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT___cu(var P: TestPage "FFC H WT---cu"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT___cu(var P: TestPage "FFC H WT---cu"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT___cu(P, 'G' + Format(Start), false));
                    Ok := Set_WT___cu(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT___cu(var P: TestPage "FFC H WT---cu")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT___cu(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT---cu";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT___cu(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT---cu"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT---cu");
                end;
        end;
        Scn_WT___cu(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT___cu(var P: TestPage "FFC H WT---cu")
    begin
        Scn_WT___cu(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT___cu()
    begin
        Page.RunModal(Page::"FFC H WT---cu");
    end;

    local procedure RunM_WT___cu(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT___cu();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [Test]
    procedure Text_WT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WTf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WTfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WDf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_WDfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_LT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_LTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_LTf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_LD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_LDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Text_LDf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfn___View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfna__Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfna__View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfn_c_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfn_c_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WTfnac_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfn___View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfna__Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfna__View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfn_c_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfn_c_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Land_WDfnac_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT____('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WT____('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WT____('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WT____('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WT_____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT____('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WT____('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WT____('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WT____('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT____('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WT____('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WT____('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WT____('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT____('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WT____('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WT____('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WT____('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WT_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WT____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WT_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WT____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WT____')]
    procedure Route_WT_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WT____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WT____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WT____('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WT____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WT____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WT____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WT____('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WT____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTf___('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTf___('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTf___('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTf___('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTf____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTf___('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTf___('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTf___('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTf___('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WTf___')]
    procedure Route_WTf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WTf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WTf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WTf___('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WTf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WTf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WTf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WTf___('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WTf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfn__('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfn__('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfn__('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfn__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfn___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfn__('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfn__('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfn__('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfn__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfn___New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfn__('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfn___Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfn__('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WTfn__')]
    procedure Route_WTfn___Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WTfn__('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WTfn__('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WTfn__('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WTfn__('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WTfn__('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WTfn__('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WTfn__('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WTfn__('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfnac('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfnac('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfnac('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfnac('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfnac_View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfnac('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfnac('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfnac('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfnac('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfnac_New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfnac('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WTfnac_Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfnac('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WTfnac')]
    procedure Route_WTfnac_Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WTfnac('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WTfnac('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WTfnac('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WTfnac('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WTfnac('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WTfnac('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WTfnac('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WTfnac('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD____('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WD____('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WD____('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WD____('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WD_____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD____('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WD____('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WD____('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WD____('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD____('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WD____('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WD____('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WD____('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD____('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WD____('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WD____('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WD____('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WD_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WD____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WD_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WD____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WD____')]
    procedure Route_WD_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WD____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WD____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WD____('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WD____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WD____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WD____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WD____('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WD____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDf___('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDf___('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDf___('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDf___('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDf____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDf___('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDf___('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDf___('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDf___('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WDf___')]
    procedure Route_WDf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WDf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WDf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WDf___('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WDf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WDf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WDf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WDf___('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WDf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfn__('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfn__('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfn__('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfn__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfn___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfn__('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfn__('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfn__('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfn__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfn___New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfn__('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfn___Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfn__('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WDfn__')]
    procedure Route_WDfn___Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WDfn__('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WDfn__('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WDfn__('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WDfn__('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WDfn__('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WDfn__('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WDfn__('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WDfn__('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfnac('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfnac('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfnac('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfnac('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfnac_View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfnac('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfnac('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfnac('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfnac('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfnac_New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfnac('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_WDfnac_Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfnac('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_WDfnac')]
    procedure Route_WDfnac_Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WDfnac('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WDfnac('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WDfnac('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WDfnac('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WDfnac('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WDfnac('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WDfnac('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WDfnac('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LT_____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LT_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LT_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_LT____')]
    procedure Route_LT_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LT____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LT____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LT____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LT____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LT____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LT____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LTf____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LTf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LTf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_LTf___')]
    procedure Route_LTf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LTf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LTf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LTf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LTf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LTf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LTf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LD_____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LD_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LD_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_LD____')]
    procedure Route_LD_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LD____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LD____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LD____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LD____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LD____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LD____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LDf____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LDf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Route_LDf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_LDf___')]
    procedure Route_LDf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LDf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LDf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LDf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LDf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LDf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LDf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NextOnly_WD_n___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD_n__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD_n__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WD_n__('Edit', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WD_n__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD_n__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD_n__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NextOnly_WD_n___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD_n__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD_n__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WD_n__('View', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WD_n__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD_n__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD_n__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NextOnly_WT_n___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT_n__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT_n__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WT_n__('Edit', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WT_n__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT_n__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT_n__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NextOnly_WT_n___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT_n__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT_n__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WT_n__('View', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WT_n__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT_n__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT_n__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Update_WTfnacu()
    begin
        Log.Reset();
        Log.SetRows(6);
        Log.SetUpd(0, 0);
        Run_WTfnacu('Edit', 'upd', 'm0b0.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 1);
        Run_WTfnacu('Edit', 'upd', 'm1b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 3);
        Run_WTfnacu('Edit', 'upd', 'm1b3.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 1);
        Run_WTfnacu('Edit', 'upd', 'm2b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 3);
        Run_WTfnacu('Edit', 'upd', 'm2b3.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Update_WT__acu()
    begin
        Log.Reset();
        Log.SetRows(6);
        Log.SetUpd(0, 0);
        Run_WT__acu('Edit', 'upd', 'm0b0.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 1);
        Run_WT__acu('Edit', 'upd', 'm1b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 3);
        Run_WT__acu('Edit', 'upd', 'm1b3.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 1);
        Run_WT__acu('Edit', 'upd', 'm2b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 3);
        Run_WT__acu('Edit', 'upd', 'm2b3.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Update_WT___cu()
    begin
        Log.Reset();
        Log.SetRows(6);
        Log.SetUpd(0, 0);
        Run_WT___cu('Edit', 'upd', 'm0b0.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 1);
        Run_WT___cu('Edit', 'upd', 'm1b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 3);
        Run_WT___cu('Edit', 'upd', 'm1b3.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 1);
        Run_WT___cu('Edit', 'upd', 'm2b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 3);
        Run_WT___cu('Edit', 'upd', 'm2b3.', '', 0);
        Log.Flush(Observer);
        Observer.Finish();
    end;

}
