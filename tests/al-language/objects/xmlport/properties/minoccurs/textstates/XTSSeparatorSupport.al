// Support objects of the "XTSSeparator" tests (XmlPort text export). Tables: XTSTables.al.

codeunit 61918 "XTSS Run"
{
    trigger OnRun()
    var
        S: Codeunit "XTSS State";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Inst: Codeunit "XTSS Inst";
        Data: Text;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Inst.Run(S.GetPort(), S.GetView(), OutS);
        if TempBlob.HasValue() then begin
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
            InS.Read(Data);
        end;
        S.SetData(Data + '~L' + Format(TempBlob.Length()));
    end;
}

codeunit 61919 "XTSS State"
{
    SingleInstance = true;

    var
        Port: Integer;
        Mode: Text;
        Log: Text;
        Data: Text;
        HNo: Integer;
        CNo: Integer;

    procedure GetPort(): Integer
    begin
        exit(Port);
    end;

    procedure GetView(): Integer
    begin
        case Mode of
            'V1':
                exit(10);
            'V2':
                exit(20);
        end;
    end;

    procedure Col(T: Text; Id: Integer; K: Integer): Integer
    begin
        if CopyStr(Mode, 1, 2) <> 'X' + T then
            exit(0);
        if Id mod 100 <> 10 then
            exit(0);
        if not (CopyStr(Mode, 3, 1) in ['A', CopyStr(Format(K), 1, 1)]) then
            exit(0);
        Log += 'x' + Format(K) + ' ';
        exit(StrPos('SBQ', CopyStr(Mode, 4, 1)));
    end;

    procedure SetData(D: Text)
    begin
        Data := D;
    end;

    procedure RunCell(P: Integer; M: Text; D: Text): Text
    var
        CrLf: Text[2];
    begin
        Port := P;
        Mode := M;
        Log := '';
        Data := '';
        HNo := 0;
        CNo := 0;
        Seed(D);
        Commit();
        CrLf[1] := 13;
        CrLf[2] := 10;
        if not Codeunit.Run(Codeunit::"XTSS Run") then
            Data := 'ERR ' + CopyStr(GetLastErrorText(), 1, 90);
        exit(M + '.' + D + '=' + Data.Replace(CrLf, '|').Replace('#', '@') + '~' + Log);
    end;

    local procedure Seed(D: Text)
    var
        H: Record "XTS Head";
        C: Record "XTS Line";
        I: Integer;
        K: Integer;
        N: Integer;
    begin
        H.DeleteAll();
        C.DeleteAll();
        case D of
            '-':
                exit;
            '-o':
                AddLine(110, 10);
            '-z':
                begin
                    AddLine(110, 0);
                    AddLine(120, 0);
                end;
            else
                for I := 1 to StrLen(D) do begin
                    H.Init();
                    H.Id := I * 10;
                    H.Name := CopyStr('ABC', I, 1);
                    H.Insert();
                    Evaluate(N, CopyStr(D, I, 1));
                    for K := 1 to N do
                        AddLine(I * 100 + K * 10, I * 10);
                end;
        end;
    end;

    local procedure AddLine(Id: Integer; Parent: Integer)
    var
        C: Record "XTS Line";
    begin
        C.Id := Id;
        C.ParentId := Parent;
        C.Note := 'n' + Format((Id mod 100) div 10);
        C.Insert();
    end;

    procedure PreH(): Boolean
    begin
        Log += 'p';
        exit(Mode = 'HP');
    end;

    procedure PreC(): Boolean
    begin
        Log += 'q';
        CNo := 0;
        exit(Mode = 'CP');
    end;

    procedure Post(var H: Record "XTS Head"; var C: Record "XTS Line")
    begin
        Log += 'P' + Format(H.Id) + H.Name + '/' + Format(C.Id) + C.Note;
    end;

    procedure GetH(var H: Record "XTS Head"; var C: Record "XTS Line"): Integer
    var
        O: Record "XTS Head";
    begin
        HNo += 1;
        Log += 'h' + Format(H.Id) + '/' + Format(C.Id) + ' ';
        if CopyStr(Mode, 1, 1) <> 'H' then
            exit(0);
        if Mode = 'HSA' then
            exit(1);
        if Mode = 'HSL' then begin
            O.SetFilter(Id, '>%1', H.Id);
            if O.IsEmpty() then
                exit(1);
        end;
        if (Mode = 'HB2') and (HNo = 2) then
            exit(2);
        if (Mode = 'HQ2') and (HNo = 2) then
            exit(3);
        if HNo > 1 then
            exit(0);
        case Mode of
            'HS1':
                exit(1);
            'HB1':
                exit(2);
            'HQ1':
                exit(3);
            'HD2':
                if O.Get(H.Id + 10) then
                    O.Delete();
            'HM2':
                if O.Get(H.Id + 10) then begin
                    O.Name := 'M';
                    O.Modify();
                end;
            'HI':
                begin
                    O.Id := H.Id + 5;
                    O.Name := 'I';
                    O.Insert();
                end;
            'HDC':
                begin
                    O.Get(H.Id);
                    O.Delete();
                end;
            'HNX':
                exit(4);
            'HFL':
                exit(5);
        end;
        exit(0);
    end;

    procedure GetC(var H: Record "XTS Head"; var C: Record "XTS Line"): Integer
    var
        O: Record "XTS Line";
        OH: Record "XTS Head";
    begin
        CNo += 1;
        Log += 'c' + Format(C.Id) + '/' + Format(H.Id) + ' ';
        if CopyStr(Mode, 1, 1) <> 'C' then
            exit(0);
        if Mode = 'CSA' then
            exit(1);
        if Mode = 'CSL' then begin
            O.SetFilter(Id, '>%1', C.Id);
            O.SetRange(ParentId, C.ParentId);
            if O.IsEmpty() then
                exit(1);
        end;
        if (Mode = 'CB2') and (CNo = 2) then
            exit(2);
        if (Mode = 'CQ2') and (CNo = 2) then
            exit(3);
        if CNo > 1 then
            exit(0);
        case Mode of
            'CS1':
                exit(1);
            'CB1':
                exit(2);
            'CQ1':
                exit(3);
            'CD2':
                if O.Get(C.Id + 10) then
                    O.Delete();
            'CM2':
                if O.Get(C.Id + 10) then begin
                    O.Note := 'M';
                    O.Modify();
                end;
            'CI':
                begin
                    O.Id := C.Id + 5;
                    O.ParentId := C.ParentId;
                    O.Note := 'I';
                    O.Insert();
                end;
            'CDC':
                begin
                    O.Get(C.Id);
                    O.Delete();
                end;
            'CNX':
                exit(4);
            'CFL':
                exit(5);
            'CH2':
                if OH.Get(C.ParentId + 10) then
                    OH.Delete();
        end;
        exit(0);
    end;
}
codeunit 61920 "XTSS Inst"
{
    procedure Run(Port: Integer; View: Integer; var OutS: OutStream)
    var
        H: Record "XTS Head";
        P79000: XmlPort "XTSS S0SLVT_O1U1";
        P79001: XmlPort "XTSS S1SLVT_O1U1";
        P79002: XmlPort "XTSS S2SLVT_O1U1";
        P79003: XmlPort "XTSS S3SLVT_O1U1";
        P79004: XmlPort "XTSS S4SLVT_O1U1";
        P79005: XmlPort "XTSS S5SLVT_O1U1";
        P79006: XmlPort "XTSS S6SLVT_O1U1";
        P79007: XmlPort "XTSS S7SLVT_O1U1";
        P79008: XmlPort "XTSS S0SLVF_O1U1";
        P79009: XmlPort "XTSS S1SLVF_O1U1";
        P79010: XmlPort "XTSS S2SLVF_O1U1";
        P79011: XmlPort "XTSS S3SLVF_O1U1";
        P79012: XmlPort "XTSS S4SLVF_O1U1";
        P79013: XmlPort "XTSS S5SLVF_O1U1";
        P79014: XmlPort "XTSS S6SLVF_O1U1";
        P79015: XmlPort "XTSS S7SLVF_O1U1";
        P79016: XmlPort "XTSS S0SLFF_O1U1";
        P79017: XmlPort "XTSS S1SLFF_O1U1";
        P79018: XmlPort "XTSS S2SLFF_O1U1";
        P79019: XmlPort "XTSS S3SLFF_O1U1";
        P79020: XmlPort "XTSS S4SLFF_O1U1";
        P79021: XmlPort "XTSS S5SLFF_O1U1";
        P79022: XmlPort "XTSS S6SLFF_O1U1";
        P79023: XmlPort "XTSS S7SLFF_O1U1";
        P79024: XmlPort "XTSS S0NLVF_O1U1";
        P79025: XmlPort "XTSS S1NLVF_O1U1";
        P79026: XmlPort "XTSS S2NLVF_O1U1";
        P79027: XmlPort "XTSS S3NLVF_O1U1";
        P79028: XmlPort "XTSS S4NLVF_O1U1";
        P79029: XmlPort "XTSS S5NLVF_O1U1";
        P79030: XmlPort "XTSS S6NLVF_O1U1";
        P79031: XmlPort "XTSS S7NLVF_O1U1";
        P79032: XmlPort "XTSS S2ONEVF_UZUZ";
        P79033: XmlPort "XTSS S2ONEVT_UZUZ";
        P79034: XmlPort "XTSS S2ONEFF_UZUZ";
        P79035: XmlPort "XTSS S2SLVF_UZUZ";
        P79036: XmlPort "XTSS S2SLVT_UZUZ";
        P79037: XmlPort "XTSS S2SLFF_UZUZ";
        P79038: XmlPort "XTSS S2NLVF_UZUZ";
        P79039: XmlPort "XTSS S2NLVT_UZUZ";
    begin
        if View <> 0 then
            H.SetRange(Id, View);
        case Port of
            61611: begin if View <> 0 then P79000.SetTableView(H); P79000.SetDestination(OutS); P79000.Export(); end;
            61612: begin if View <> 0 then P79001.SetTableView(H); P79001.SetDestination(OutS); P79001.Export(); end;
            61613: begin if View <> 0 then P79002.SetTableView(H); P79002.SetDestination(OutS); P79002.Export(); end;
            61614: begin if View <> 0 then P79003.SetTableView(H); P79003.SetDestination(OutS); P79003.Export(); end;
            61615: begin if View <> 0 then P79004.SetTableView(H); P79004.SetDestination(OutS); P79004.Export(); end;
            61616: begin if View <> 0 then P79005.SetTableView(H); P79005.SetDestination(OutS); P79005.Export(); end;
            61617: begin if View <> 0 then P79006.SetTableView(H); P79006.SetDestination(OutS); P79006.Export(); end;
            61618: begin if View <> 0 then P79007.SetTableView(H); P79007.SetDestination(OutS); P79007.Export(); end;
            61619: begin if View <> 0 then P79008.SetTableView(H); P79008.SetDestination(OutS); P79008.Export(); end;
            61620: begin if View <> 0 then P79009.SetTableView(H); P79009.SetDestination(OutS); P79009.Export(); end;
            61621: begin if View <> 0 then P79010.SetTableView(H); P79010.SetDestination(OutS); P79010.Export(); end;
            61622: begin if View <> 0 then P79011.SetTableView(H); P79011.SetDestination(OutS); P79011.Export(); end;
            61623: begin if View <> 0 then P79012.SetTableView(H); P79012.SetDestination(OutS); P79012.Export(); end;
            61624: begin if View <> 0 then P79013.SetTableView(H); P79013.SetDestination(OutS); P79013.Export(); end;
            61625: begin if View <> 0 then P79014.SetTableView(H); P79014.SetDestination(OutS); P79014.Export(); end;
            61626: begin if View <> 0 then P79015.SetTableView(H); P79015.SetDestination(OutS); P79015.Export(); end;
            61627: begin if View <> 0 then P79016.SetTableView(H); P79016.SetDestination(OutS); P79016.Export(); end;
            61628: begin if View <> 0 then P79017.SetTableView(H); P79017.SetDestination(OutS); P79017.Export(); end;
            61629: begin if View <> 0 then P79018.SetTableView(H); P79018.SetDestination(OutS); P79018.Export(); end;
            61630: begin if View <> 0 then P79019.SetTableView(H); P79019.SetDestination(OutS); P79019.Export(); end;
            61631: begin if View <> 0 then P79020.SetTableView(H); P79020.SetDestination(OutS); P79020.Export(); end;
            61632: begin if View <> 0 then P79021.SetTableView(H); P79021.SetDestination(OutS); P79021.Export(); end;
            61633: begin if View <> 0 then P79022.SetTableView(H); P79022.SetDestination(OutS); P79022.Export(); end;
            61634: begin if View <> 0 then P79023.SetTableView(H); P79023.SetDestination(OutS); P79023.Export(); end;
            61635: begin if View <> 0 then P79024.SetTableView(H); P79024.SetDestination(OutS); P79024.Export(); end;
            61636: begin if View <> 0 then P79025.SetTableView(H); P79025.SetDestination(OutS); P79025.Export(); end;
            61637: begin if View <> 0 then P79026.SetTableView(H); P79026.SetDestination(OutS); P79026.Export(); end;
            61638: begin if View <> 0 then P79027.SetTableView(H); P79027.SetDestination(OutS); P79027.Export(); end;
            61639: begin if View <> 0 then P79028.SetTableView(H); P79028.SetDestination(OutS); P79028.Export(); end;
            61640: begin if View <> 0 then P79029.SetTableView(H); P79029.SetDestination(OutS); P79029.Export(); end;
            61641: begin if View <> 0 then P79030.SetTableView(H); P79030.SetDestination(OutS); P79030.Export(); end;
            61642: begin if View <> 0 then P79031.SetTableView(H); P79031.SetDestination(OutS); P79031.Export(); end;
            61643: begin if View <> 0 then P79032.SetTableView(H); P79032.SetDestination(OutS); P79032.Export(); end;
            61644: begin if View <> 0 then P79033.SetTableView(H); P79033.SetDestination(OutS); P79033.Export(); end;
            61645: begin if View <> 0 then P79034.SetTableView(H); P79034.SetDestination(OutS); P79034.Export(); end;
            61646: begin if View <> 0 then P79035.SetTableView(H); P79035.SetDestination(OutS); P79035.Export(); end;
            61647: begin if View <> 0 then P79036.SetTableView(H); P79036.SetDestination(OutS); P79036.Export(); end;
            61648: begin if View <> 0 then P79037.SetTableView(H); P79037.SetDestination(OutS); P79037.Export(); end;
            61649: begin if View <> 0 then P79038.SetTableView(H); P79038.SetDestination(OutS); P79038.Export(); end;
            61650: begin if View <> 0 then P79039.SetTableView(H); P79039.SetDestination(OutS); P79039.Export(); end;
        end;
    end;
}
