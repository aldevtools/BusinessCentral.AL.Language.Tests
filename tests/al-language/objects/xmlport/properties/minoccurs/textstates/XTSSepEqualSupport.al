// Support objects of the "XTSSepEqual" tests (XmlPort text export). Tables: XTSTables.al.

codeunit 61929 "XTSE Run"
{
    trigger OnRun()
    var
        S: Codeunit "XTSE State";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Inst: Codeunit "XTSE Inst";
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

codeunit 61930 "XTSE State"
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
        exit(StrPos('SBQU', CopyStr(Mode, 4, 1)));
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
        if not Codeunit.Run(Codeunit::"XTSE Run") then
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
codeunit 61931 "XTSE Inst"
{
    procedure Run(Port: Integer; View: Integer; var OutS: OutStream)
    var
        H: Record "XTS Head";
        P79000: XmlPort "XTSE S4ONEVF_UZUZ";
        P79001: XmlPort "XTSE S4ONEVT_UZUZ";
        P79002: XmlPort "XTSE S4SLVF_UZUZ";
        P79003: XmlPort "XTSE S4SLVT_UZUZ";
        P79004: XmlPort "XTSE S4NLVF_UZUZ";
        P79005: XmlPort "XTSE S4NLVT_UZUZ";
        P79006: XmlPort "XTSE S8ONEVF_UZUZ";
        P79007: XmlPort "XTSE S8ONEVT_UZUZ";
        P79008: XmlPort "XTSE S8SNVF_UZUZ";
        P79009: XmlPort "XTSE S8NLVF_UZUZ";
        P79010: XmlPort "XTSE S9ONEVF_UZUZ";
        P79011: XmlPort "XTSE S9ONEVT_UZUZ";
        P79012: XmlPort "XTSE S9SNVF_UZUZ";
        P79013: XmlPort "XTSE S9NLVF_UZUZ";
    begin
        if View <> 0 then
            H.SetRange(Id, View);
        case Port of
            61655: begin if View <> 0 then P79000.SetTableView(H); P79000.SetDestination(OutS); P79000.Export(); end;
            61656: begin if View <> 0 then P79001.SetTableView(H); P79001.SetDestination(OutS); P79001.Export(); end;
            61657: begin if View <> 0 then P79002.SetTableView(H); P79002.SetDestination(OutS); P79002.Export(); end;
            61658: begin if View <> 0 then P79003.SetTableView(H); P79003.SetDestination(OutS); P79003.Export(); end;
            61659: begin if View <> 0 then P79004.SetTableView(H); P79004.SetDestination(OutS); P79004.Export(); end;
            61660: begin if View <> 0 then P79005.SetTableView(H); P79005.SetDestination(OutS); P79005.Export(); end;
            61661: begin if View <> 0 then P79006.SetTableView(H); P79006.SetDestination(OutS); P79006.Export(); end;
            61662: begin if View <> 0 then P79007.SetTableView(H); P79007.SetDestination(OutS); P79007.Export(); end;
            61663: begin if View <> 0 then P79008.SetTableView(H); P79008.SetDestination(OutS); P79008.Export(); end;
            61664: begin if View <> 0 then P79009.SetTableView(H); P79009.SetDestination(OutS); P79009.Export(); end;
            61665: begin if View <> 0 then P79010.SetTableView(H); P79010.SetDestination(OutS); P79010.Export(); end;
            61666: begin if View <> 0 then P79011.SetTableView(H); P79011.SetDestination(OutS); P79011.Export(); end;
            61667: begin if View <> 0 then P79012.SetTableView(H); P79012.SetDestination(OutS); P79012.Export(); end;
            61668: begin if View <> 0 then P79013.SetTableView(H); P79013.SetDestination(OutS); P79013.Export(); end;
        end;
    end;
}
