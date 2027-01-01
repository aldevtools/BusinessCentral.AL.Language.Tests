// Fixture of OuterFilterSkipLink.al: seeds the four tables and reads each query into text.
// A row is <parent>:<child Id>:<third Id>, with a fourth :<fourth Id>. 0 means no row, an empty parent means no parent.
codeunit 52081 "LT SK Data"
{
    var
        TextSet: Boolean;

    // The rows of the queries of one type, for each of the four sets of third rows. Set 0: all rows.
    // Set 1: no row whose K is the type default. Set 2: only rows whose K is the type default.
    // Set 3: no row whose M is the type default.
    procedure Rows(Type: Integer): Text
    var
        State: Integer;
        R: Text;
    begin
        for State := 0 to 3 do begin
            Seed(State, Type = 3);
            R += 'S' + Format(State) + '[' + One(Type) + ']';
        end;
        exit(R);
    end;

    // Full outer join below a child. Set 0: all rows. Set 1: no default third row. Set 2: only the default third row.
    procedure FullRows(Type: Integer): Text
    var
        State: Integer;
        R: Text;
    begin
        for State := 0 to 2 do begin
            SeedFull(State);
            case Type of
                1:
                    R += 'S' + Format(State) + '[F[' + Q33() + '] N[' + Q35() + ']]';
                2:
                    R += 'S' + Format(State) + '[F[' + Q34() + '] N[' + Q36() + ']]';
            end;
        end;
        exit(R);
    end;

    procedure CsvSkipDateTime(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "LT SK S DateTime";
        OutStr: OutStream;
    begin
        Seed(0, false);
        TempBlob.CreateOutStream(OutStr);
        Q.SaveAsCsv(OutStr);
        exit(Lines(TempBlob));
    end;

    procedure CsvMixedText(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "LT SK M Text";
        OutStr: OutStream;
    begin
        Seed(0, true);
        TempBlob.CreateOutStream(OutStr);
        Q.SaveAsCsv(OutStr);
        exit(Lines(TempBlob));
    end;

    procedure CsvFullDateTime(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "LT SK F DateTime";
        OutStr: OutStream;
    begin
        SeedFull(0);
        TempBlob.CreateOutStream(OutStr);
        Q.SaveAsCsv(OutStr);
        exit(Lines(TempBlob));
    end;

    local procedure Lines(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        R: Text;
    begin
        TempBlob.CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            R += Line + '/';
        end;
        exit(R);
    end;

    local procedure One(Type: Integer): Text
    begin
        case Type of
            1:
                exit('S[' + Q01() + '] M[' + Q02() + ']');
            2:
                exit('S[' + Q03() + '] M[' + Q04() + ']');
            3:
                exit('S[' + Q05() + '] M[' + Q06() + ']');
            4:
                exit('S[' + Q07() + '] M[' + Q08() + ']');
            5:
                exit('S[' + Q09() + '] M[' + Q10() + ']');
            6:
                exit('S[' + Q11() + '] M[' + Q12() + ']');
            7:
                exit('S[' + Q13() + '] M[' + Q14() + ']');
            8:
                exit('S[' + Q15() + '] M[' + Q16() + '] C[' + Q29() + ']');
            9:
                exit('S[' + Q17() + '] M[' + Q18() + '] C[' + Q30() + ']');
            10:
                exit('S[' + Q19() + '] M[' + Q20() + '] C[' + Q31() + ']');
            11:
                exit('S[' + Q21() + '] M[' + Q22() + ']');
            12:
                exit('S[' + Q23() + '] M[' + Q24() + ']');
            13:
                exit('S[' + Q25() + '] M[' + Q26() + ']');
            14:
                exit('S[' + Q27() + '] M[' + Q28() + '] C[' + Q32() + ']');
        end;
    end;

    // Parents A (value 1), B (value 2, no third row), Y (value 1, has child 5 with value 1), Z (type defaults).
    // Third rows (K, M): 1 (1, default), 2 (1, 1), 3 (default, default), 4 (default, 1).
    // Text set: parents S ('a '), U ('A') and W (' ') too, and third rows 5 to 8.
    local procedure Seed(State: Integer; Texts: Boolean)
    var
        Parent: Record "LT SK Parent";
        Child: Record "LT SK Child";
        Third: Record "LT SK Third";
        Fourth: Record "LT SK Fourth";
    begin
        TextSet := Texts;
        Parent.DeleteAll();
        Child.DeleteAll();
        Third.DeleteAll();
        Fourth.DeleteAll();
        AddParent('A', 1);
        AddParent('B', 2);
        AddParent('Y', 1);
        AddParent('Z', 0);
        AddChild(5, 'Y', '', 1);
        if Texts then begin
            AddTextParent('S', 'a ');
            AddTextParent('U', 'A');
            AddTextParent('W', ' ');
        end;
        AddThird(State, 1, 1, 0);
        AddThird(State, 2, 1, 1);
        AddThird(State, 3, 0, 0);
        AddThird(State, 4, 0, 1);
        if Texts then begin
            AddTextThird(State, 5, 'a ', '');
            AddTextThird(State, 6, 'A', '');
            AddTextThird(State, 7, ' ', '');
            AddTextThird(State, 8, 'a', ' ');
        end;
    end;

    // Parent A has no child, B has child 1 (F blank), C has child 2 (F = X); both children hold value 1.
    // Third rows: 1 (value 1), 2 (type defaults), 3 (value 2). Fourth rows 1 and 2 point at third rows 1 and 2.
    local procedure SeedFull(State: Integer)
    var
        Parent: Record "LT SK Parent";
        Child: Record "LT SK Child";
        Third: Record "LT SK Third";
        Fourth: Record "LT SK Fourth";
    begin
        TextSet := false;
        Parent.DeleteAll();
        Child.DeleteAll();
        Third.DeleteAll();
        Fourth.DeleteAll();
        AddParent('A', 1);
        AddParent('B', 1);
        AddParent('C', 1);
        AddChild(1, 'B', '', 1);
        AddChild(2, 'C', 'X', 1);
        if State <> 2 then
            AddThird(0, 1, 1, 1);
        if State <> 1 then
            AddThird(0, 2, 0, 0);
        if State <> 2 then
            AddThird(0, 3, 2, 2);
        Fourth.Id := 1;
        Fourth.TId := 1;
        Fourth.Insert();
        Fourth.Id := 2;
        Fourth.TId := 2;
        Fourth.Insert();
    end;

    local procedure RecId(V: Integer): RecordId
    var
        Fourth: Record "LT SK Fourth";
        Blank: RecordId;
    begin
        if V = 0 then
            exit(Blank);
        Fourth.Id := V;
        exit(Fourth.RecordId);
    end;

    local procedure AddParent(No: Code[20]; V: Integer)
    var
        P: Record "LT SK Parent";
    begin
        P.No := No;
        if V <> 0 then begin
            P.K1 := V;
            P.K2 := Format(V);
            if V = 1 then P.K3 := 'a' else P.K3 := 'b';
            P.K4 := V = 1;
            P.K5 := V;
            P.K6 := Enum::"LT SK Kind".FromInteger(V);
            P.K7 := DMY2Date(V, 1, 2026);
            P.K8 := CreateDateTime(DMY2Date(V, 1, 2026), 120000T);
            P.K9 := 000000T + V * 3600000;
            P.K10 := V * 3600000;
            P.K11 := V + 0.5;
            if V = 1 then P.K12 := '{11111111-1111-1111-1111-111111111111}' else P.K12 := '{22222222-2222-2222-2222-222222222222}';
            P.K13 := V;
            P.K14 := RecId(V);
        end;
        P.Insert();
    end;

    local procedure AddTextParent(No: Code[20]; Value: Text[10])
    var
        P: Record "LT SK Parent";
    begin
        AddParent(No, 0);
        P.Get(No);
        P.K3 := Value;
        P.Modify();
    end;

    // A child that holds the parent values of V
    local procedure AddChild(Id: Integer; ParentNo: Code[20]; F: Code[10]; V: Integer)
    var
        P: Record "LT SK Parent";
        C: Record "LT SK Child";
    begin
        AddParent('TMP', V);
        P.Get('TMP');
        C.Id := Id;
        C.ParentNo := ParentNo;
        C.F := F;
        C.K1 := P.K1;
        C.K2 := P.K2;
        C.K3 := P.K3;
        C.K4 := P.K4;
        C.K5 := P.K5;
        C.K6 := P.K6;
        C.K7 := P.K7;
        C.K8 := P.K8;
        C.K9 := P.K9;
        C.K10 := P.K10;
        C.K11 := P.K11;
        C.K12 := P.K12;
        C.K13 := P.K13;
        C.K14 := P.K14;
        C.Insert();
        P.Delete();
    end;

    // K holds the parent values of KV, M those of MV
    local procedure AddThird(State: Integer; Id: Integer; KV: Integer; MV: Integer)
    var
        P: Record "LT SK Parent";
        T: Record "LT SK Third";
    begin
        if not Kept(State, KV = 0, MV = 0) then
            exit;
        T.Id := Id;
        AddParent('TMP', KV);
        P.Get('TMP');
        T.K1 := P.K1;
        T.K2 := P.K2;
        T.K3 := P.K3;
        T.K4 := P.K4;
        T.K5 := P.K5;
        T.K6 := P.K6;
        T.K7 := P.K7;
        T.K8 := P.K8;
        T.K9 := P.K9;
        T.K10 := P.K10;
        T.K11 := P.K11;
        T.K12 := P.K12;
        T.K13 := P.K13;
        T.K14 := P.K14;
        P.Delete();
        AddParent('TMP', MV);
        P.Get('TMP');
        T.M1 := P.K1;
        T.M2 := P.K2;
        T.M3 := P.K3;
        T.M4 := P.K4;
        T.M5 := P.K5;
        T.M6 := P.K6;
        T.M7 := P.K7;
        T.M8 := P.K8;
        T.M9 := P.K9;
        T.M10 := P.K10;
        T.M11 := P.K11;
        T.M12 := P.K12;
        T.M13 := P.K13;
        T.M14 := P.K14;
        P.Delete();
        T.Insert();
    end;

    local procedure AddTextThird(State: Integer; Id: Integer; K: Text[10]; M: Text[10])
    var
        T: Record "LT SK Third";
    begin
        if not Kept(State, K.Trim() = '', M.Trim() = '') then
            exit;
        T.Id := Id;
        T.K3 := K;
        T.M3 := M;
        T.Insert();
        T.Get(Id);
        if (StrLen(T.K3) <> StrLen(K)) or (StrLen(T.M3) <> StrLen(M)) then
            Error('Third row %1 lost a blank', Id);
    end;

    local procedure Kept(State: Integer; KDefault: Boolean; MDefault: Boolean): Boolean
    begin
        case State of
            1:
                exit(not KDefault);
            2:
                exit(KDefault);
            3:
                exit(not MDefault);
        end;
        exit(true);
    end;

    local procedure Add(var R: Text; P: Code[20]; Cid: Integer; Tid: Integer)
    begin
        if R <> '' then
            R += ' ';
        R += P + ':' + Format(Cid) + ':' + Format(Tid);
    end;

    local procedure Q01() R: Text var Q: Query "LT SK S Int"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q02() R: Text var Q: Query "LT SK M Int"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q03() R: Text var Q: Query "LT SK S Code"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q04() R: Text var Q: Query "LT SK M Code"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q05() R: Text var Q: Query "LT SK S Text"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q06() R: Text var Q: Query "LT SK M Text"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q07() R: Text var Q: Query "LT SK S Bool"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q08() R: Text var Q: Query "LT SK M Bool"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q09() R: Text var Q: Query "LT SK S Option"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q10() R: Text var Q: Query "LT SK M Option"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q11() R: Text var Q: Query "LT SK S Enum"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q12() R: Text var Q: Query "LT SK M Enum"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q13() R: Text var Q: Query "LT SK S Date"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q14() R: Text var Q: Query "LT SK M Date"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q15() R: Text var Q: Query "LT SK S DateTime"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q16() R: Text var Q: Query "LT SK M DateTime"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q17() R: Text var Q: Query "LT SK S Time"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q18() R: Text var Q: Query "LT SK M Time"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q19() R: Text var Q: Query "LT SK S Duration"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q20() R: Text var Q: Query "LT SK M Duration"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q21() R: Text var Q: Query "LT SK S Decimal"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q22() R: Text var Q: Query "LT SK M Decimal"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q23() R: Text var Q: Query "LT SK S Guid"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q24() R: Text var Q: Query "LT SK M Guid"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q25() R: Text var Q: Query "LT SK S BigInt"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q26() R: Text var Q: Query "LT SK M BigInt"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q27() R: Text var Q: Query "LT SK S RecId"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q28() R: Text var Q: Query "LT SK M RecId"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q29() R: Text var Q: Query "LT SK C DateTime"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q30() R: Text var Q: Query "LT SK C Time"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q31() R: Text var Q: Query "LT SK C Duration"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q32() R: Text var Q: Query "LT SK C RecId"; begin Q.Open(); while Q.Read() do Add(R, Q.P, Q.Cid, Q.Tid); end;
    local procedure Q33() R: Text var Q: Query "LT SK F DateTime"; begin Q.Open(); while Q.Read() do begin Add(R, Q.P, Q.Cid, Q.Tid); R += ':' + Format(Q.Fid); end; end;
    local procedure Q34() R: Text var Q: Query "LT SK F Code"; begin Q.Open(); while Q.Read() do begin Add(R, Q.P, Q.Cid, Q.Tid); R += ':' + Format(Q.Fid); end; end;
    local procedure Q35() R: Text var Q: Query "LT SK N DateTime"; begin Q.Open(); while Q.Read() do begin Add(R, Q.P, Q.Cid, Q.Tid); R += ':' + Format(Q.Fid); end; end;
    local procedure Q36() R: Text var Q: Query "LT SK N Code"; begin Q.Open(); while Q.Read() do begin Add(R, Q.P, Q.Cid, Q.Tid); R += ':' + Format(Q.Fid); end; end;
}
