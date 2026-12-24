// al-runner issue 6924: which xRec a table procedure reads when operations nest on one record variable.
// Log: <tag> <reader>=xKey,xName,xInfo/RecKey. NEW = Rec before the outer operation, SET<d> = Rec at the nested
// call of depth d+1, NOW/AFT/HOP = Rec at the read. Readers: T trigger, P Rec.LogXRec(), C codeunit, E event,
// U Codeunit.Run, S table event subscriber, D SingleInstance, N static and M manual subscriber.
table 89017 "LT XMX Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Info; Integer) { }
        field(4; Go; Integer)
        {
            trigger OnValidate()
                var
                    D: Integer;
                    O: Text;
                    Saved: Record "LT XMX Row";
                begin
                    case S.Mode() of
                        'nest':
                            begin
                                D := S.Enter();
                                Saved := Rec;
                                if D < S.Count() then begin
                                    if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end;
                                    S.At('pre' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                                    O := S.Op(D + 1);
                                    case O of
                                        'V': if S.ByCu() then H.Val(Rec, D) else Rec.Validate(Go, D);
                                        'I': begin "No." := 'N' + Format(D); if S.ByCu() then H.Ins(Rec) else Rec.Insert(true); end;
                                        'M': begin Rec.Get('M' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true); end;
                                        'D': begin Rec.Get('D' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true); end;
                                        'N': begin Rec.Get('R' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.Ren(Rec, 'Q' + Format(D)) else Rec.Rename('Q' + Format(D)); end;
                                        'O': if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true);
                                        'Z': if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true);
                                        'X': if S.ByCu() then H.Ren(Rec, 'X' + Format(D)) else Rec.Rename('X' + Format(D));
                                    end;
                                    if D = 1 then begin Name := 'AFT1'; Info := 61; end; if D = 2 then begin Name := 'AFT2'; Info := 62; end; if D = 3 then begin Name := 'AFT3'; Info := 63; end; if D = 4 then begin Name := 'AFT4'; Info := 64; end; if D = 5 then begin Name := 'AFT5'; Info := 65; end;
                                    S.At('ret' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                                    if (O = 'I') or (O = 'M') or (O = 'D') or (O = 'N') then
                                        Rec := Saved;
                                end else begin
                                    if D = 1 then begin Name := 'NOW1'; Info := 51; end; if D = 2 then begin Name := 'NOW2'; Info := 52; end; if D = 3 then begin Name := 'NOW3'; Info := 53; end; if D = 4 then begin Name := 'NOW4'; Info := 54; end; if D = 5 then begin Name := 'NOW5'; Info := 55; end;
                                    S.At('in' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                                end;
                            end;
            
                            'ext':
                                begin
                                    Name := 'INEXT'; Info := 36;
                                    S.At('in'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                                end;
                            'hop':
                                begin
                                    Name := 'HOP'; Info := 14;
                                    S.At('hop');
                                    case S.Place() of
                                        'TP': Rec.TP1();
                                        'TPTP': Rec.TP2();
                                        'EVT', 'NS', 'MAN', 'TWO': OnEv(Rec);
                                        'EVP': Rec.RaiseEv();
                                    end;
                                end;
                    end;
                end;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Info) { }
    }

    var
        S: Codeunit "LT XMX State";
        H: Codeunit "LT XMX Helper";

    trigger OnInsert()
    var
        D: Integer;
        O: Text;
        Saved: Record "LT XMX Row";
    begin
        case S.Mode() of
            'nest':
                begin
                    D := S.Enter();
                    Saved := Rec;
                    if D < S.Count() then begin
                        if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end;
                        S.At('pre' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        O := S.Op(D + 1);
                        case O of
                            'V': if S.ByCu() then H.Val(Rec, D) else Rec.Validate(Go, D);
                            'I': begin "No." := 'N' + Format(D); if S.ByCu() then H.Ins(Rec) else Rec.Insert(true); end;
                            'M': begin Rec.Get('M' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true); end;
                            'D': begin Rec.Get('D' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true); end;
                            'N': begin Rec.Get('R' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.Ren(Rec, 'Q' + Format(D)) else Rec.Rename('Q' + Format(D)); end;
                            'O': if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true);
                            'Z': if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true);
                            'X': if S.ByCu() then H.Ren(Rec, 'X' + Format(D)) else Rec.Rename('X' + Format(D));
                        end;
                        if D = 1 then begin Name := 'AFT1'; Info := 61; end; if D = 2 then begin Name := 'AFT2'; Info := 62; end; if D = 3 then begin Name := 'AFT3'; Info := 63; end; if D = 4 then begin Name := 'AFT4'; Info := 64; end; if D = 5 then begin Name := 'AFT5'; Info := 65; end;
                        S.At('ret' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        if (O = 'I') or (O = 'M') or (O = 'D') or (O = 'N') then
                            Rec := Saved;
                    end else begin
                        if D = 1 then begin Name := 'NOW1'; Info := 51; end; if D = 2 then begin Name := 'NOW2'; Info := 52; end; if D = 3 then begin Name := 'NOW3'; Info := 53; end; if D = 4 then begin Name := 'NOW4'; Info := 54; end; if D = 5 then begin Name := 'NOW5'; Info := 55; end;
                        S.At('in' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
                end;
'all':
                if S.Place() = 'OI' then begin
                    Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                end;
            'ext':
                if S.Place() = 'OI' then begin
                    Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                end;
        end;
    end;

    trigger OnModify()
    var
        D: Integer;
        O: Text;
        Saved: Record "LT XMX Row";
    begin
        case S.Mode() of
            'nest':
                begin
                    D := S.Enter();
                    Saved := Rec;
                    if D < S.Count() then begin
                        if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end;
                        S.At('pre' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        O := S.Op(D + 1);
                        case O of
                            'V': if S.ByCu() then H.Val(Rec, D) else Rec.Validate(Go, D);
                            'I': begin "No." := 'N' + Format(D); if S.ByCu() then H.Ins(Rec) else Rec.Insert(true); end;
                            'M': begin Rec.Get('M' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true); end;
                            'D': begin Rec.Get('D' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true); end;
                            'N': begin Rec.Get('R' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.Ren(Rec, 'Q' + Format(D)) else Rec.Rename('Q' + Format(D)); end;
                            'O': if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true);
                            'Z': if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true);
                            'X': if S.ByCu() then H.Ren(Rec, 'X' + Format(D)) else Rec.Rename('X' + Format(D));
                        end;
                        if D = 1 then begin Name := 'AFT1'; Info := 61; end; if D = 2 then begin Name := 'AFT2'; Info := 62; end; if D = 3 then begin Name := 'AFT3'; Info := 63; end; if D = 4 then begin Name := 'AFT4'; Info := 64; end; if D = 5 then begin Name := 'AFT5'; Info := 65; end;
                        S.At('ret' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        if (O = 'I') or (O = 'M') or (O = 'D') or (O = 'N') then
                            Rec := Saved;
                    end else begin
                        if D = 1 then begin Name := 'NOW1'; Info := 51; end; if D = 2 then begin Name := 'NOW2'; Info := 52; end; if D = 3 then begin Name := 'NOW3'; Info := 53; end; if D = 4 then begin Name := 'NOW4'; Info := 54; end; if D = 5 then begin Name := 'NOW5'; Info := 55; end;
                        S.At('in' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
                end;
'all':
                if S.Place() = 'OM' then begin
                    Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                end;
            'ext':
                if S.Place() = 'OM' then begin
                    Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                end;
        end;
    end;

    trigger OnDelete()
    var
        D: Integer;
        O: Text;
        Saved: Record "LT XMX Row";
    begin
        case S.Mode() of
            'nest':
                begin
                    D := S.Enter();
                    Saved := Rec;
                    if D < S.Count() then begin
                        if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end;
                        S.At('pre' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        O := S.Op(D + 1);
                        case O of
                            'V': if S.ByCu() then H.Val(Rec, D) else Rec.Validate(Go, D);
                            'I': begin "No." := 'N' + Format(D); if S.ByCu() then H.Ins(Rec) else Rec.Insert(true); end;
                            'M': begin Rec.Get('M' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true); end;
                            'D': begin Rec.Get('D' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true); end;
                            'N': begin Rec.Get('R' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.Ren(Rec, 'Q' + Format(D)) else Rec.Rename('Q' + Format(D)); end;
                            'O': if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true);
                            'Z': if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true);
                            'X': if S.ByCu() then H.Ren(Rec, 'X' + Format(D)) else Rec.Rename('X' + Format(D));
                        end;
                        if D = 1 then begin Name := 'AFT1'; Info := 61; end; if D = 2 then begin Name := 'AFT2'; Info := 62; end; if D = 3 then begin Name := 'AFT3'; Info := 63; end; if D = 4 then begin Name := 'AFT4'; Info := 64; end; if D = 5 then begin Name := 'AFT5'; Info := 65; end;
                        S.At('ret' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        if (O = 'I') or (O = 'M') or (O = 'D') or (O = 'N') then
                            Rec := Saved;
                    end else begin
                        if D = 1 then begin Name := 'NOW1'; Info := 51; end; if D = 2 then begin Name := 'NOW2'; Info := 52; end; if D = 3 then begin Name := 'NOW3'; Info := 53; end; if D = 4 then begin Name := 'NOW4'; Info := 54; end; if D = 5 then begin Name := 'NOW5'; Info := 55; end;
                        S.At('in' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
                end;
'all':
                if S.Place() = 'OD' then begin
                    Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                end;
            'ext':
                if S.Place() = 'OD' then begin
                    Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                end;
        end;
    end;

    trigger OnRename()
    var
        D: Integer;
        O: Text;
        Saved: Record "LT XMX Row";
    begin
        case S.Mode() of
            'nest':
                begin
                    D := S.Enter();
                    Saved := Rec;
                    if D < S.Count() then begin
                        if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end;
                        S.At('pre' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        O := S.Op(D + 1);
                        case O of
                            'V': if S.ByCu() then H.Val(Rec, D) else Rec.Validate(Go, D);
                            'I': begin "No." := 'N' + Format(D); if S.ByCu() then H.Ins(Rec) else Rec.Insert(true); end;
                            'M': begin Rec.Get('M' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true); end;
                            'D': begin Rec.Get('D' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true); end;
                            'N': begin Rec.Get('R' + Format(D)); if D = 1 then begin Name := 'SET1'; Info := 41; end; if D = 2 then begin Name := 'SET2'; Info := 42; end; if D = 3 then begin Name := 'SET3'; Info := 43; end; if D = 4 then begin Name := 'SET4'; Info := 44; end; if D = 5 then begin Name := 'SET5'; Info := 45; end; if S.ByCu() then H.Ren(Rec, 'Q' + Format(D)) else Rec.Rename('Q' + Format(D)); end;
                            'O': if S.ByCu() then H.DoMod(Rec) else Rec.Modify(true);
                            'Z': if S.ByCu() then H.DoDel(Rec) else Rec.Delete(true);
                            'X': if S.ByCu() then H.Ren(Rec, 'X' + Format(D)) else Rec.Rename('X' + Format(D));
                        end;
                        if D = 1 then begin Name := 'AFT1'; Info := 61; end; if D = 2 then begin Name := 'AFT2'; Info := 62; end; if D = 3 then begin Name := 'AFT3'; Info := 63; end; if D = 4 then begin Name := 'AFT4'; Info := 64; end; if D = 5 then begin Name := 'AFT5'; Info := 65; end;
                        S.At('ret' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                        if (O = 'I') or (O = 'M') or (O = 'D') or (O = 'N') then
                            Rec := Saved;
                    end else begin
                        if D = 1 then begin Name := 'NOW1'; Info := 51; end; if D = 2 then begin Name := 'NOW2'; Info := 52; end; if D = 3 then begin Name := 'NOW3'; Info := 53; end; if D = 4 then begin Name := 'NOW4'; Info := 54; end; if D = 5 then begin Name := 'NOW5'; Info := 55; end;
                        S.At('in' + Format(D)); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
                end;
'all':
                if S.Place() = 'OR' then begin
                    Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                end;
            'ext':
                if S.Place() = 'OR' then begin
                    Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                end;
        end;
    end;

    procedure LogXRec(Who: Text)
    begin
        S.Add(Who, xRec."No.", xRec.Name, xRec.Info, Rec."No.");
    end;

    procedure DoValidate()
    begin
        Validate(Go, 1);
    end;

    procedure TP1()
    begin
        H.Read(Rec);
    end;

    procedure TP2()
    begin
        H.Hop(Rec);
    end;

    procedure RaiseEv()
    begin
        OnEv(Rec);
    end;

    [IntegrationEvent(false, false)]
    procedure OnEv(var Row: Record "LT XMX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnRowDelete(var Row: Record "LT XMX Row")
    begin
    end;
}

tableextension 89018 "LT XMX Row Ext" extends "LT XMX Row"
{
    var
        S: Codeunit "LT XMX State";
        H: Codeunit "LT XMX Helper";

    trigger OnBeforeInsert()
    begin
        if S.Place() = 'BI' then
            case S.Mode() of
                'all':
                    begin
                        Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                    end;
                'ext':
                    begin
                        Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
            end;
    end;

    trigger OnAfterInsert()
    begin
        if S.Place() = 'AI' then
            case S.Mode() of
                'all':
                    begin
                        Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                    end;
                'ext':
                    begin
                        Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
            end;
    end;

    trigger OnBeforeDelete()
    begin
        if S.Place() = 'BD' then
            case S.Mode() of
                'all':
                    begin
                        Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                    end;
                'ext':
                    begin
                        Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
            end;
    end;

    trigger OnAfterDelete()
    begin
        if S.Place() = 'AD' then
            case S.Mode() of
                'all':
                    begin
                        Name := 'HOP'; Info := 14;
                    S.At('r' + "No."); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    case S.Reader() of
                        'EV': OnRowDelete(Rec);
                        'RUN': Codeunit.Run(Codeunit::"LT XMX Runner", Rec);
                    end;
                    end;
                'ext':
                    begin
                        Name := 'CHG'; Info := 33;
                S.At('pre'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                if S.ByCu() then Rec.DoValidate() else Rec.Validate(Go, 1);
                Name := 'EAFT'; Info := 35;
                S.At('ret'); S.Add('T', xRec."No.", xRec.Name, xRec.Info, "No."); Rec.LogXRec('P'); H.Read(Rec);
                    end;
            end;
    end;
}

codeunit 89019 "LT XMX State"
{
    SingleInstance = true;

    var
        L: Text;
        M: Text;
        Plan: Text;
        Cu: Boolean;
        Pl: Text;
        Rd: Text;
        Depth: Integer;

    procedure Setup(NewMode: Text; NewPlan: Text; NewByCu: Boolean; NewPlace: Text; NewReader: Text)
    begin
        M := NewMode; Plan := NewPlan; Cu := NewByCu; Pl := NewPlace; Rd := NewReader; L := ''; Depth := 0;
    end;

    procedure Mode(): Text
    begin
        exit(M);
    end;

    procedure ByCu(): Boolean
    begin
        exit(Cu);
    end;

    procedure Place(): Text
    begin
        exit(Pl);
    end;

    procedure Reader(): Text
    begin
        exit(Rd);
    end;

    procedure Count(): Integer
    begin
        exit(StrLen(Plan));
    end;

    procedure Op(N: Integer): Text
    begin
        exit(CopyStr(Plan, N, 1));
    end;

    procedure Enter(): Integer
    begin
        Depth += 1;
        if Depth > StrLen(Plan) then
            Error('plan exhausted');
        exit(Depth);
    end;

    procedure At(Tag: Text)
    begin
        L += '| ' + Tag + ' ';
    end;

    procedure Add(Who: Text; XNo: Code[20]; XName: Text; XInfo: Integer; RecNo: Code[20])
    begin
        L += Who + '=' + XNo + ',' + XName + ',' + Format(XInfo) + '/' + RecNo + ' ';
    end;

    procedure Take(): Text
    begin
        exit(L);
    end;
}

codeunit 89020 "LT XMX Helper"
{
    procedure Read(var R: Record "LT XMX Row")
    begin
        R.LogXRec('C');
    end;

    procedure Hop(var R: Record "LT XMX Row")
    begin
        R.TP1();
    end;

    procedure Val(var R: Record "LT XMX Row"; D: Integer)
    begin
        R.Validate(Go, D);
    end;

    procedure Ins(var R: Record "LT XMX Row")
    begin
        R.Insert(true);
    end;

    procedure DoMod(var R: Record "LT XMX Row")
    begin
        R.Modify(true);
    end;

    procedure DoDel(var R: Record "LT XMX Row")
    begin
        R.Delete(true);
    end;

    procedure Ren(var R: Record "LT XMX Row"; NewNo: Code[20])
    begin
        R.Rename(NewNo);
    end;
}

codeunit 89021 "LT XMX Runner"
{
    TableNo = "LT XMX Row";

    trigger OnRun()
    begin
        Rec.LogXRec('U');
    end;
}

codeunit 89022 "LT XMX SI Sub"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"LT XMX Row", 'OnEv', '', false, false)]
    local procedure OnEvSI(var Row: Record "LT XMX Row")
    var
        S: Codeunit "LT XMX State";
    begin
        if (S.Mode() = 'hop') and ((S.Place() = 'EVT') or (S.Place() = 'EVP') or (S.Place() = 'TWO')) then
            Row.LogXRec('D');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XMX Row", 'OnRowDelete', '', false, false)]
    local procedure OnRow(var Row: Record "LT XMX Row")
    begin
        Row.LogXRec('E');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XMX Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteEventTB(var Rec: Record "LT XMX Row"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XMX State";
        H: Codeunit "LT XMX Helper";
    begin
        if (S.Mode() <> 'all') or (S.Reader() <> 'TB') then
            exit;
        Rec.Name := 'HOP';
        Rec.Info := 14;
        S.At('r' + Rec."No.");
        Rec.LogXRec('S');
        H.Read(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XMX Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEventTA(var Rec: Record "LT XMX Row"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XMX State";
        H: Codeunit "LT XMX Helper";
    begin
        if (S.Mode() <> 'all') or (S.Reader() <> 'TA') then
            exit;
        Rec.Name := 'HOP';
        Rec.Info := 14;
        S.At('r' + Rec."No.");
        Rec.LogXRec('S');
        H.Read(Rec);
    end;
}

codeunit 89023 "LT XMX NS Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XMX Row", 'OnEv', '', false, false)]
    local procedure OnEvNS(var Row: Record "LT XMX Row")
    var
        S: Codeunit "LT XMX State";
    begin
        if (S.Mode() = 'hop') and ((S.Place() = 'NS') or (S.Place() = 'TWO')) then
            Row.LogXRec('N');
    end;
}

codeunit 89024 "LT XMX Man Sub"
{
    SingleInstance = true;
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT XMX Row", 'OnEv', '', false, false)]
    local procedure OnEvMan(var Row: Record "LT XMX Row")
    var
        S: Codeunit "LT XMX State";
    begin
        if (S.Mode() = 'hop') and ((S.Place() = 'MAN')) then
            Row.LogXRec('M');
    end;
}
